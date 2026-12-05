// ─────────────────────────────────────────────────────────────
// modules/ai/ai_routes.js — Routes Express pour l'IA
// ─────────────────────────────────────────────────────────────
const express = require('express');
const router = express.Router();
const { handleMentorQuestion, handleReformulateSmart } = require('./ai_controller');
const { authenticateJwt } = require('../../middleware/auth_middleware');
const { aiLimiter } = require('../../middleware/rate_limit');
const {
  validateBody,
  mentorQuestionSchema,
  reformulateSmartSchema,
} = require('../../middleware/validate');

router.use(authenticateJwt);
router.use(aiLimiter);

// Endpoints sécurisés appelés par Flutter
router.post('/mentor-question', validateBody(mentorQuestionSchema), handleMentorQuestion);
router.post('/reformulate-smart', validateBody(reformulateSmartSchema), handleReformulateSmart);

module.exports = router;
