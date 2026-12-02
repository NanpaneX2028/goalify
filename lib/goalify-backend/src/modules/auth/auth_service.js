// ─────────────────────────────────────────────────────────────
// modules/auth/auth_service.js — Service Auth (Résilient & Ultra-rapide)
// ─────────────────────────────────────────────────────────────
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { query } = require('../../config/database');
const config = require('../../config/env');
const { encrypt, decrypt, hashEmail } = require('../../utils/crypto');
const logger = require('../../utils/logger');

const generateTokens = (userId) => {
  const accessToken = jwt.sign(
    { userId },
    config.jwt.accessSecret,
    { expiresIn: config.jwt.accessExpires }
  );

  const refreshToken = jwt.sign(
    { userId },
    config.jwt.refreshSecret,
    { expiresIn: config.jwt.refreshExpires }
  );

  return { accessToken, refreshToken };
};

const register = async ({ email, password, name }) => {
  if (!email || !password) {
    const error = new Error('Email et mot de passe requis');
    error.statusCode = 400;
    throw error;
  }

  const normalizedEmail = email.toLowerCase().trim();
  let emailHash = null;
  try {
    emailHash = hashEmail(normalizedEmail);
  } catch (e) {
    logger.warn('hashEmail error', { error: e.message });
  }

  const emailEncrypted = encrypt(normalizedEmail);

  // 1. Recherche d'existence
  let existing = { rows: [] };
  try {
    if (emailHash) {
      existing = await query('SELECT id FROM users WHERE email_hash = $1', [emailHash]);
    }
  } catch (dbErr) {
    logger.warn('Recherche par email_hash indisponible, fallback email_encrypted', { error: dbErr.message });
    existing = await query('SELECT id FROM users WHERE email_encrypted = $1', [emailEncrypted]);
  }

  if (existing.rows.length > 0) {
    const error = new Error('Cet email est déjà enregistré');
    error.statusCode = 400;
    throw error;
  }

  const salt = await bcrypt.genSalt(10);
  const passwordHash = await bcrypt.hash(password, salt);

  // 2. Insertion en base avec fallback automatique si email_hash manque
  let result;
  try {
    result = await query(
      `INSERT INTO users (email_hash, email_encrypted, password_hash, name, level, streak_days, best_streak_days, xp_points)
       VALUES ($1, $2, $3, $4, 1, 0, 0, 50)
       RETURNING id, name, level, streak_days, best_streak_days, xp_points, adn_profile_title, adn_profile_description, created_at`,
      [emailHash, emailEncrypted, passwordHash, name || 'Nouvel Élève']
    );
  } catch (insertErr) {
    logger.warn('INSERT avec email_hash indisponible, fallback sans email_hash', { error: insertErr.message });
    result = await query(
      `INSERT INTO users (email_encrypted, password_hash, name, level, streak_days, best_streak_days, xp_points)
       VALUES ($1, $2, $3, 1, 0, 0, 50)
       RETURNING id, name, level, streak_days, best_streak_days, xp_points, adn_profile_title, adn_profile_description, created_at`,
      [emailEncrypted, passwordHash, name || 'Nouvel Élève']
    );
  }

  const user = result.rows[0];
  const tokens = generateTokens(user.id);

  return {
    user: {
      id: user.id,
      name: user.name,
      email: normalizedEmail,
      level: user.level,
      streakDays: user.streak_days,
      bestStreakDays: user.best_streak_days,
      xpPoints: user.xp_points,
      adnProfileTitle: user.adn_profile_title || 'Élève Goalify',
      adnProfileDescription: user.adn_profile_description || 'En quête de discipline et de résultats.',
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
  let emailHash = null;
  try {
    emailHash = hashEmail(normalizedEmail);
  } catch (e) {
    logger.warn('hashEmail error', { error: e.message });
  }

  const emailEncrypted = encrypt(normalizedEmail);
  let matchedUser = null;

  // 1. Recherche instantanée par email_hash si disponible
  try {
    if (emailHash) {
      const result = await query('SELECT * FROM users WHERE email_hash = $1', [emailHash]);
      if (result.rows.length > 0) {
        matchedUser = result.rows[0];
      }
    }
  } catch (dbErr) {
    logger.warn('Recherche par email_hash échouée', { error: dbErr.message });
  }

  // 2. Fallback par email_encrypted
  if (!matchedUser) {
    try {
      const result = await query('SELECT * FROM users WHERE email_encrypted = $1', [emailEncrypted]);
      if (result.rows.length > 0) {
        matchedUser = result.rows[0];
      }
    } catch (encErr) {
      logger.warn('Recherche par email_encrypted échouée', { error: encErr.message });
    }
  }

  // 3. Dernier recours : parcours des utilisateurs
  if (!matchedUser) {
    const allUsers = await query('SELECT * FROM users');
    for (const userRow of allUsers.rows) {
      const decryptedEmail = decrypt(userRow.email_encrypted);
      if (decryptedEmail && decryptedEmail.toLowerCase().trim() === normalizedEmail) {
        matchedUser = userRow;
        break;
      }
    }
  }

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

  const tokens = generateTokens(matchedUser.id);

  return {
    user: {
      id: matchedUser.id,
      name: matchedUser.name,
      email: normalizedEmail,
      level: matchedUser.level,
      streakDays: matchedUser.streak_days,
      bestStreakDays: matchedUser.best_streak_days,
      xpPoints: matchedUser.xp_points,
      adnProfileTitle: matchedUser.adn_profile_title || 'Élève Goalify',
      adnProfileDescription: matchedUser.adn_profile_description || 'En quête de discipline et de résultats.',
    },
    tokens,
  };
};

module.exports = { register, login };
