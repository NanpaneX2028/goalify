// ─────────────────────────────────────────────────────────────
// modules/auth/auth_routes.js — Routes Express Auth
// ─────────────────────────────────────────────────────────────
const express = require('express');
const router = express.Router();
const authController = require('./auth_controller');
const { authLimiter } = require('../../middleware/rate_limit');
const {
  validateBody,
  registerSchema,
  loginSchema,
  refreshSchema,
  logoutSchema,
} = require('../../middleware/validate');

router.post('/register', authLimiter, validateBody(registerSchema), authController.register);
router.post('/login', authLimiter, validateBody(loginSchema), authController.login);
router.post('/refresh', authLimiter, validateBody(refreshSchema), authController.refresh);
router.post('/logout', authLimiter, validateBody(logoutSchema), authController.logout);

module.exports = router;
