// ─────────────────────────────────────────────────────────────
// modules/goals/goals_service.js — Service de synchronisation des Objectifs
// ─────────────────────────────────────────────────────────────
const { query, withTransaction } = require('../../config/database');
const logger = require('../../utils/logger');

const saveGoalWithSteps = async ({ userId, goal, steps }) => {
  if (!userId || !goal || userId === 'mock_user_1') {
    logger.warn('[GOAL SYNC SKIPPED] Unauthenticated or mock user', { userId });
    return null;
  }

  try {
    return await withTransaction(async (client) => {
      // 1. Sauvegarder/Mettre à jour uniquement si l'objectif appartient à l'utilisateur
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
         WHERE goals.user_id = EXCLUDED.user_id
         RETURNING *`,
        [
          goal.id || `goal_${Date.now()}`,
          userId,
          goal.title || 'Nouvel Objectif',
          goal.subtitle || '',
          goal.status || 'en_cours',
          goal.progress ?? 0.20,
          goal.stepsCompleted ?? 1,
          goal.stepsTotal || (steps ? steps.length : 5),
          goal.xpReward ?? 150,
          goal.isMain || false,
        ]
      );

      if (goalResult.rows.length === 0) {
        const error = new Error('Accès interdit à cet objectif');
        error.statusCode = 403;
        throw error;
      }

      const savedGoal = goalResult.rows[0];

      // 2. Si des étapes de parcours sont fournies, réinsérer les étapes
      if (steps && Array.isArray(steps) && steps.length > 0) {
        await client.query('DELETE FROM journey_steps WHERE goal_id = $1', [savedGoal.id]);

        for (let i = 0; i < steps.length; i++) {
          const step = steps[i];
          await client.query(
            `INSERT INTO journey_steps (goal_id, step_number, title, description, label, status, is_left)
             VALUES ($1, $2, $3, $4, $5, $6, $7)`,
            [
              savedGoal.id,
              i + 1,
              step.title || `Étape ${i + 1}`,
              step.description || '',
              step.label || null,
              step.status || 'locked',
              step.isLeft || false,
            ]
          );
        }
      }

      logger.info('[GOAL SYNCED TO PG SUCCESS]', { userId, goalId: savedGoal.id });
      return savedGoal;
    });
  } catch (err) {
    logger.error('❌ Erreur SQL saveGoalWithSteps', { userId, error: err.message });
    throw err;
  }
};

const getUserGoalsWithSteps = async ({ userId }) => {
  if (!userId || userId === 'mock_user_1') return [];

  try {
    const goalsResult = await query(
      'SELECT * FROM goals WHERE user_id = $1 ORDER BY updated_at DESC',
      [userId]
    );

    const goalsWithSteps = [];
    for (const goalRow of goalsResult.rows) {
      const stepsResult = await query(
        'SELECT * FROM journey_steps WHERE goal_id = $1 ORDER BY step_number ASC',
        [goalRow.id]
      );

      goalsWithSteps.push({
        id: goalRow.id,
        title: goalRow.title,
        subtitle: goalRow.subtitle,
        status: goalRow.status,
        progress: parseFloat(goalRow.progress),
        stepsCompleted: goalRow.steps_completed,
        stepsTotal: goalRow.steps_total,
        xpReward: goalRow.xp_reward,
        isMain: goalRow.is_main,
        steps: stepsResult.rows.map(s => ({
          id: s.id,
          title: s.title,
          description: s.description,
          label: s.label,
          status: s.status,
          isLeft: s.is_left,
        })),
      });
    }

    logger.info('[GOALS FETCHED FROM PG SUCCESS]', { userId, count: goalsWithSteps.length });
    return goalsWithSteps;
  } catch (err) {
    logger.error('❌ Erreur SQL getUserGoalsWithSteps', { userId, error: err.message });
    return [];
  }
};

const deleteGoal = async ({ userId, goalId }) => {
  if (!userId || !goalId || userId === 'mock_user_1') return;

  try {
    await query('DELETE FROM goals WHERE id = $1 AND user_id = $2', [goalId, userId]);
    logger.info('[GOAL DELETED FROM PG SUCCESS]', { userId, goalId });
  } catch (err) {
    logger.error('❌ Erreur SQL deleteGoal', { userId, goalId, error: err.message });
  }
};

module.exports = { saveGoalWithSteps, getUserGoalsWithSteps, deleteGoal };
