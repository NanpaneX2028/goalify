// ─────────────────────────────────────────────────────────────
// modules/auth/auth_service.js — Service d'authentification (Optimisé)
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

  // Vérifier si l'utilisateur existe déjà
  const allUsers = await query('SELECT id, email_encrypted FROM users');
  for (const userRow of allUsers.rows) {
    const dec = decrypt(userRow.email_encrypted);
    if (dec && dec.toLowerCase().trim() === normalizedEmail) {
      const error = new Error('Cet email est déjà enregistré');
      error.statusCode = 400;
      throw error;
    }
  }

  const salt = await bcrypt.genSalt(10);
  const passwordHash = await bcrypt.hash(password, salt);
  const emailEncrypted = encrypt(normalizedEmail);

  const result = await query(
    `INSERT INTO users (email_encrypted, password_hash, name, level, streak_days, best_streak_days, xp_points)
     VALUES ($1, $2, $3, 1, 1, 1, 50)
     RETURNING id, name, level, streak_days, best_streak_days, xp_points, adn_profile_title, adn_profile_description, created_at`,
    [emailEncrypted, passwordHash, name || 'Nouvel Élève']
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

  const allUsers = await query('SELECT * FROM users');
  let matchedUser = null;

  for (const userRow of allUsers.rows) {
    const decryptedEmail = decrypt(userRow.email_encrypted);
    if (decryptedEmail && decryptedEmail.toLowerCase().trim() === normalizedEmail) {
      matchedUser = userRow;
      break;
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
