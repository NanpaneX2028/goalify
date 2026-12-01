// ─────────────────────────────────────────────────────────────
// modules/auth/auth_controller.js — Contrôleur Auth (avec Logs)
// ─────────────────────────────────────────────────────────────
const authService = require('./auth_service');
const logger = require('../../utils/logger');

const register = async (req, res) => {
  const { email, password, name } = req.body;
  logger.info('[AUTH REQ] Tentative d\'inscription reçue', { email: email?.toLowerCase().trim() });
  const result = await authService.register({ email, password, name });
  logger.info('[AUTH OK] Inscription réussie', { userId: result.user.id });
  res.status(201).json(result);
};

const login = async (req, res) => {
  const { email, password } = req.body;
  logger.info('[AUTH REQ] Tentative de connexion reçue', { email: email?.toLowerCase().trim() });
  const result = await authService.login({ email, password });
  logger.info('[AUTH OK] Connexion réussie', { userId: result.user.id });
  res.json(result);
};

module.exports = { register, login };
