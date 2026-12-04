// ─────────────────────────────────────────────────────────────
// modules/goals/goals_controller.js — Contrôleur Synchro Objectifs
// ─────────────────────────────────────────────────────────────
const goalsService = require('./goals_service');

const handleSaveGoal = async (req, res) => {
  const { userId, goal, steps } = req.body;
  const savedGoal = await goalsService.saveGoalWithSteps({ userId, goal, steps });
  res.status(201).json({ goal: savedGoal });
};

const handleGetUserGoals = async (req, res) => {
  const userId = req.query.userId || req.body.userId;
  const goals = await goalsService.getUserGoalsWithSteps({ userId });
  res.json({ goals });
};

const handleDeleteGoal = async (req, res) => {
  const { userId } = req.body;
  const goalId = req.params.id;
  await goalsService.deleteGoal({ userId, goalId });
  res.json({ deleted: true });
};

module.exports = { handleSaveGoal, handleGetUserGoals, handleDeleteGoal };
