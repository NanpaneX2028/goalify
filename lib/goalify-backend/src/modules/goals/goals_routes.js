// ─────────────────────────────────────────────────────────────
// modules/goals/goals_routes.js — Routes Express Synchro Objectifs
// ─────────────────────────────────────────────────────────────
const express = require('express');
const router = express.Router();
const { handleSaveGoal, handleGetUserGoals, handleDeleteGoal } = require('./goals_controller');

router.get('/', handleGetUserGoals);
router.post('/list', handleGetUserGoals);
router.post('/sync', handleSaveGoal);
router.delete('/:id', handleDeleteGoal);

module.exports = router;
