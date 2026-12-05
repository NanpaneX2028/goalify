// ─────────────────────────────────────────────────────────────
// modules/auth/auth_service.js — Service Auth (Sécurisé & Révocable)
// ─────────────────────────────────────────────────────────────
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { query } = require('../../config/database');
const { getCache, setCache, deleteCache } = require('../../config/redis');
const config = require('../../config/env');
const { encrypt, hashEmail, hashToken } = require('../../utils/crypto');
const logger = require('../../utils/logger');

const REFRESH_TTL_SECONDS = 30 * 24 * 60 * 60; // 30 jours
const refreshRedisKey = (userId, refreshToken) => `refresh:${userId}:${hashToken(refreshToken)}`;

const generateTokens = async (userId) => {
  const accessToken = jwt.sign(
    { userId },
    config.jwt.accessSecret,
    { algorithm: 'HS256', expiresIn: config.jwt.accessExpires }
  );

  const refreshToken = jwt.sign(
    { userId },
    config.jwt.refreshSecret,
    { algorithm: 'HS256', expiresIn: config.jwt.refreshExpires }
  );

  await setCache(refreshRedisKey(userId, refreshToken), { userId }, REFRESH_TTL_SECONDS);

  return { accessToken, refreshToken };
};

const register = async ({ email, password, name }) => {
  if (!email || !password) {
    const error = new Error('Email et mot de passe requis');
    error.statusCode = 400;
    throw error;
  }

  const normalizedEmail = email.toLowerCase().trim();
  const emailHash = hashEmail(normalizedEmail);
  const emailEncrypted = encrypt(normalizedEmail);

  const existing = await query('SELECT id FROM users WHERE email_hash = $1', [emailHash]);
  if (existing.rows.length > 0) {
    const error = new Error('Cet email est déjà enregistré');
    error.statusCode = 400;
    throw error;
  }

  const salt = await bcrypt.genSalt(12);
  const passwordHash = await bcrypt.hash(password, salt);

  const result = await query(
    `INSERT INTO users (email_hash, email_encrypted, password_hash, name, level, streak_days, best_streak_days, xp_points)
     VALUES ($1, $2, $3, $4, 1, 0, 0, 50)
     RETURNING id, name, level, streak_days, best_streak_days, xp_points, is_premium, subscription_plan, created_at`,
    [emailHash, emailEncrypted, passwordHash, name || 'Nouvel Élève']
  );

  const user = result.rows[0];
  const tokens = await generateTokens(user.id);

  return {
    user: {
      id: user.id,
      name: user.name,
      email: normalizedEmail,
      level: user.level,
      streakDays: user.streak_days,
      bestStreakDays: user.best_streak_days,
      xpPoints: user.xp_points,
      isPremium: user.is_premium,
      subscriptionPlan: user.subscription_plan,
      adnProfileTitle: 'Élève Goalify',
      adnProfileDescription: 'En quête de discipline et de résultats.',
    },
    tokens,
  };
};

const login = async ({ email, password }) => {
  if (!email || !password) {
    const error = new Error('Email et mot de passe requis');
    error.statusCode = 400;
    throw error;
  }

  const normalizedEmail = email.toLowerCase().trim();
  const emailHash = hashEmail(normalizedEmail);

  const result = await query('SELECT * FROM users WHERE email_hash = $1', [emailHash]);
  const matchedUser = result.rows[0] || null;

  if (!matchedUser) {
    const error = new Error('Email ou mot de passe incorrect');
    error.statusCode = 401;
    throw error;
  }

  const isMatch = await bcrypt.compare(password, matchedUser.password_hash);
  if (!isMatch) {
    const error = new Error('Email ou mot de passe incorrect');
    error.statusCode = 401;
    throw error;
  }

  const tokens = await generateTokens(matchedUser.id);

  return {
    user: {
      id: matchedUser.id,
      name: matchedUser.name,
      email: normalizedEmail,
      level: matchedUser.level,
      streakDays: matchedUser.streak_days,
      bestStreakDays: matchedUser.best_streak_days,
      xpPoints: matchedUser.xp_points,
      isPremium: matchedUser.is_premium,
      subscriptionPlan: matchedUser.subscription_plan,
      adnProfileTitle: matchedUser.adn_profile_title || 'Élève Goalify',
      adnProfileDescription: matchedUser.adn_profile_description || 'En quête de discipline et de résultats.',
    },
    tokens,
  };
};

const refreshTokens = async (refreshToken) => {
  let decoded;
  try {
    decoded = jwt.verify(refreshToken, config.jwt.refreshSecret, {
      algorithms: ['HS256'],
    });
  } catch (err) {
    const error = new Error('Refresh token invalide ou expiré');
    error.statusCode = 401;
    throw error;
  }

  const userId = decoded?.userId;
  if (!userId || typeof userId !== 'string') {
    const error = new Error('Refresh token invalide');
    error.statusCode = 401;
    throw error;
  }

  const key = refreshRedisKey(userId, refreshToken);
  const stored = await getCache(key);
  if (!stored || stored.userId !== userId) {
    logger.warn('[AUTH REFRESH] Token révoqué ou inconnu', { userId });
    const error = new Error('Session expirée ou révoquée');
    error.statusCode = 401;
    throw error;
  }

  // Rotation du refresh token : on invalide l'ancien immédiatement
  await deleteCache(key);

  const userCheck = await query('SELECT id FROM users WHERE id = $1', [userId]);
  if (userCheck.rows.length === 0) {
    const error = new Error('Utilisateur introuvable');
    error.statusCode = 401;
    throw error;
  }

  const tokens = await generateTokens(userId);
  return { tokens };
};

const logout = async (refreshToken) => {
  if (!refreshToken) return;
  try {
    const decoded = jwt.verify(refreshToken, config.jwt.refreshSecret, {
      algorithms: ['HS256'],
    });
    if (decoded?.userId) {
      await deleteCache(refreshRedisKey(decoded.userId, refreshToken));
      logger.info('[AUTH LOGOUT] Refresh token révoqué', { userId: decoded.userId });
    }
  } catch (_) {
    // Token déjà expiré ou invalide : on ignore silencieusement
  }
};

module.exports = { register, login, refreshTokens, logout };
