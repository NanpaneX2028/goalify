// ─────────────────────────────────────────────────────────────
// modules/user/user_controller.js — Contrôleur de synchro utilisateur
// ─────────────────────────────────────────────────────────────
const userService = require('./user_service');

const handleSyncUser = async (req, res) => {
  const userId = req.userId;
  const { streakDays, bestStreakDays, xpPoints, level } = req.body;

  const updatedUser = await userService.syncUserProfile({
    userId,
    streakDays,
    bestStreakDays,
    xpPoints,
    level,
  });

  res.json({ user: updatedUser });
};

module.exports = { handleSyncUser };
