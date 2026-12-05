// ─────────────────────────────────────────────────────────────
// middleware/auth_middleware.js — Vérification JWT Access Token
// ─────────────────────────────────────────────────────────────
const jwt = require('jsonwebtoken');
const config = require('../config/env');

const authenticateJwt = (req, res, next) => {
  const authHeader = req.headers.authorization;

  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return res.status(401).json({ error: 'Authentification requise' });
  }

  const token = authHeader.slice(7).trim();
  if (!token) {
    return res.status(401).json({ error: 'Token manquant' });
  }

  try {
    const decoded = jwt.verify(token, config.jwt.accessSecret, {
      algorithms: ['HS256'],
    });

    if (!decoded || typeof decoded.userId !== 'string' || !decoded.userId) {
      return res.status(401).json({ error: 'Token invalide' });
    }

    req.userId = decoded.userId;
    return next();
  } catch (err) {
    return res.status(401).json({ error: 'Token invalide ou expiré' });
  }
};

module.exports = { authenticateJwt };
