// ─────────────────────────────────────────────────────────────
// modules/auth/auth_controller.js — Contrôleur Auth
// ─────────────────────────────────────────────────────────────
const authService = require('./auth_service');

const register = async (req, res) => {
  const { email, password, name } = req.body;
  const result = await authService.register({ email, password, name });
  res.status(201).json(result);
};

const login = async (req, res) => {
  const { email, password } = req.body;
  const result = await authService.login({ email, password });
  res.json(result);
};

module.exports = { register, login };
