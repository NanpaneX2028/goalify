// ─────────────────────────────────────────────────────────────
// modules/goals/goals_routes.js — Routes Express Synchro Objectifs
// ─────────────────────────────────────────────────────────────
const express = require('express');
const router = express.Router();
const { handleSaveGoal, handleGetUserGoals, handleDeleteGoal } = require('./goals_controller');
const { authenticateJwt } = require('../../middleware/auth_middleware');
const { validateBody, validateParams, syncGoalSchema, goalIdParamsSchema } = require('../../middleware/validate');

router.use(authenticateJwt);

router.get('/', handleGetUserGoals);
router.post('/list', handleGetUserGoals);
router.post('/sync', validateBody(syncGoalSchema), handleSaveGoal);
router.delete('/:id', validateParams(goalIdParamsSchema), handleDeleteGoal);

module.exports = router;
