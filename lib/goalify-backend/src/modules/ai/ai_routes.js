// ─────────────────────────────────────────────────────────────
// modules/ai/ai_routes.js — Routes Express pour l'IA
// ─────────────────────────────────────────────────────────────
const express = require('express');
const router = express.Router();
const { handleMentorQuestion, handleReformulateSmart } = require('./ai_controller');

// Endpoints sécurisés appelés par Flutter
router.post('/mentor-question', handleMentorQuestion);
router.post('/reformulate-smart', handleReformulateSmart);

module.exports = router;
