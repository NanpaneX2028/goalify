// ─────────────────────────────────────────────────────────────
// modules/auth/auth_service.js — Service d'authentification (Instantané & Sécurisé)
// ─────────────────────────────────────────────────────────────
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { query } = require('../../config/database');
const config = require('../../config/env');
const { encrypt, decrypt, hashEmail } = require('../../utils/crypto');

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
  const emailHash = hashEmail(normalizedEmail);
  const emailEncrypted = encrypt(normalizedEmail);

  // 1. Recherche ultra-rapide (<1ms) par index Hash B-tree
  const existing = await query('SELECT id FROM users WHERE email_hash = $1', [emailHash]);
  if (existing.rows.length > 0) {
    const error = new Error('Cet email est déjà enregistré');
    error.statusCode = 400;
    throw error;
  }

  const salt = await bcrypt.genSalt(10);
  const passwordHash = await bcrypt.hash(password, salt);

  const result = await query(
    `INSERT INTO users (email_hash, email_encrypted, password_hash, name, level, streak_days, best_streak_days, xp_points)
     VALUES ($1, $2, $3, $4, 1, 1, 1, 50)
     RETURNING id, name, level, streak_days, best_streak_days, xp_points, adn_profile_title, adn_profile_description, created_at`,
    [emailHash, emailEncrypted, passwordHash, name || 'Nouvel Élève']
  );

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
  const emailHash = hashEmail(normalizedEmail);

  // 1. Recherche instantanée par index B-tree SQL (<1ms)
  let result = await query('SELECT * FROM users WHERE email_hash = $1', [emailHash]);
  let matchedUser = result.rows[0];

  // Fallback rétrocompatible pour les anciens comptes créés avant la migration email_hash
  if (!matchedUser) {
    const allUsers = await query('SELECT * FROM users WHERE email_hash IS NULL');
    for (const userRow of allUsers.rows) {
      const decryptedEmail = decrypt(userRow.email_encrypted);
      if (decryptedEmail && decryptedEmail.toLowerCase().trim() === normalizedEmail) {
        matchedUser = userRow;
        // Migration à la volée vers email_hash pour les connexions futures
        await query('UPDATE users SET email_hash = $1 WHERE id = $2', [emailHash, userRow.id]);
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
