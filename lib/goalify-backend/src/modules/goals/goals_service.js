// ─────────────────────────────────────────────────────────────
// modules/goals/goals_service.js — Service de synchronisation des Objectifs
// ─────────────────────────────────────────────────────────────
const { query, withTransaction } = require('../../config/database');
const logger = require('../../utils/logger');

const saveGoalWithSteps = async ({ userId, goal, steps }) => {
  if (!userId || !goal) {
    const error = new Error('UserId et Objectif requis');
    error.statusCode = 400;
    throw error;
  }

  return await withTransaction(async (client) => {
    // 1. Sauvegarder/Mettre à jour l'objectif principal
    const goalResult = await client.query(
      `INSERT INTO goals (id, user_id, title, subtitle, status, progress, steps_completed, steps_total, xp_reward, is_main, updated_at)
       VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, NOW())
       ON CONFLICT (id) DO UPDATE SET
         title = EXCLUDED.title,
         subtitle = EXCLUDED.subtitle,
         status = EXCLUDED.status,
         progress = EXCLUDED.progress,
         steps_completed = EXCLUDED.steps_completed,
         steps_total = EXCLUDED.steps_total,
         xp_reward = EXCLUDED.xp_reward,
         is_main = EXCLUDED.is_main,
         updated_at = NOW()
       RETURNING *`,
      [
        goal.id,
        userId,
        goal.title,
        goal.subtitle || '',
        goal.status || 'en_cours',
        goal.progress || 0.20,
        goal.stepsCompleted || 1,
        goal.stepsTotal || (steps ? steps.length : 5),
        goal.xpReward || 150,
        goal.isMain || false,
      ]
    );

    const savedGoal = goalResult.rows[0];

    // 2. Si des étapes de parcours sont fournies, les insérer
    if (steps && Array.isArray(steps) && steps.length > 0) {
      for (let i = 0; i < steps.length; i++) {
        const step = steps[i];
        await client.query(
          `INSERT INTO journey_steps (goal_id, step_number, title, description, label, status, is_left)
           VALUES ($1, $2, $3, $4, $5, $6, $7)`,
          [
            savedGoal.id,
            i + 1,
            step.title,
            step.description || '',
            step.label || null,
            step.status || 'locked',
            step.isLeft || false,
          ]
        );
      }
    }

    logger.info('[GOAL SYNCED TO PG]', { userId, goalId: savedGoal.id });
    return savedGoal;
  });
};

const deleteGoal = async ({ userId, goalId }) => {
  if (!userId || !goalId) return;

  await query('DELETE FROM goals WHERE id = $1 AND user_id = $2', [goalId, userId]);
  logger.info('[GOAL DELETED FROM PG]', { userId, goalId });
};

module.exports = { saveGoalWithSteps, deleteGoal };
