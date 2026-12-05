// ─────────────────────────────────────────────────────────────
// modules/user/user_routes.js — Routes Express Synchro Utilisateur
// ─────────────────────────────────────────────────────────────
const express = require('express');
const router = express.Router();
const { handleSyncUser } = require('./user_controller');
const { authenticateJwt } = require('../../middleware/auth_middleware');
const { validateBody, syncUserSchema } = require('../../middleware/validate');

router.use(authenticateJwt);

router.patch('/sync', validateBody(syncUserSchema), handleSyncUser);
router.post('/sync', validateBody(syncUserSchema), handleSyncUser);

module.exports = router;
