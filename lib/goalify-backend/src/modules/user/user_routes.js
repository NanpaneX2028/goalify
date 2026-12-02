// ─────────────────────────────────────────────────────────────
// modules/user/user_routes.js — Routes Express Synchro Utilisateur
// ─────────────────────────────────────────────────────────────
const express = require('express');
const router = express.Router();
const { handleSyncUser } = require('./user_controller');

router.patch('/sync', handleSyncUser);
router.post('/sync', handleSyncUser);

module.exports = router;
