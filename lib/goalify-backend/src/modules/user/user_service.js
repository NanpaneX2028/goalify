// ─────────────────────────────────────────────────────────────
// modules/user/user_service.js — Service de synchronisation Utilisateur
// ─────────────────────────────────────────────────────────────
const { query } = require('../../config/database');

const syncUserProfile = async ({ userId, streakDays, bestStreakDays, xpPoints, level }) => {
  if (!userId) {
    const error = new Error('ID utilisateur requis');
    error.statusCode = 400;
    throw error;
  }

  const result = await query(
    `UPDATE users
     SET streak_days = COALESCE($1, streak_days),
         best_streak_days = GREATEST(COALESCE($2, best_streak_days), COALESCE($1, streak_days)),
         xp_points = COALESCE($3, xp_points),
         level = COALESCE($4, level),
         updated_at = NOW()
     WHERE id = $5
     RETURNING id, name, level, streak_days, best_streak_days, xp_points, adn_profile_title, adn_profile_description`,
    [streakDays, bestStreakDays, xpPoints, level, userId]
  );

  if (result.rows.length === 0) {
    const error = new Error('Utilisateur non trouvé');
    error.statusCode = 404;
    throw error;
  }

  const user = result.rows[0];

  return {
    id: user.id,
    name: user.name,
    level: user.level,
    streakDays: user.streak_days,
    bestStreakDays: user.best_streak_days,
    xpPoints: user.xp_points,
    adnProfileTitle: user.adn_profile_title,
    adnProfileDescription: user.adn_profile_description,
  };
};

module.exports = { syncUserProfile };
