// ─────────────────────────────────────────────────────────────
// modules/auth/auth_controller.js — Contrôleur Auth (sans PII dans les logs)
// ─────────────────────────────────────────────────────────────
const authService = require('./auth_service');
const logger = require('../../utils/logger');

const register = async (req, res) => {
  const { email, password, name } = req.body;
  logger.info('[AUTH REQ] Tentative d\'inscription reçue');
  const result = await authService.register({ email, password, name });
  logger.info('[AUTH OK] Inscription réussie', { userId: result.user.id });
  res.status(201).json(result);
};

const login = async (req, res) => {
  const { email, password } = req.body;
  logger.info('[AUTH REQ] Tentative de connexion reçue');
  const result = await authService.login({ email, password });
  logger.info('[AUTH OK] Connexion réussie', { userId: result.user.id });
  res.json(result);
};

const refresh = async (req, res) => {
  const { refreshToken } = req.body;
  const result = await authService.refreshTokens(refreshToken);
  res.json(result);
};

const logout = async (req, res) => {
  const { refreshToken } = req.body;
  await authService.logout(refreshToken);
  res.json({ loggedOut: true });
};

module.exports = { register, login, refresh, logout };
