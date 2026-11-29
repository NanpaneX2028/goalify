// ─────────────────────────────────────────────────────────────
// config/migrate.js — Script de migration DDL pour PostgreSQL
//
// Exécution : npm run migrate (ou node src/config/migrate.js)
//
// Crée la structure complète des tables de Goalify :
//   - users            (Profil, niveau, XP, streak, ADN)
//   - goals            (Objectifs SMART principaux)
//   - journey_steps    (Jalons/Milestones explicatifs)
//   - daily_challenges (Défis quotidiens + streak)
//   - user_badges      (Trophées débloqués)
// ─────────────────────────────────────────────────────────────
const { pool, withTransaction } = require('./database');
const logger = require('../utils/logger');

const runMigration = async () => {
  logger.info('🛠️ Début de la migration PostgreSQL...');

  try {
    await withTransaction(async (client) => {
      // 1. Extension UUID
      logger.info('→ Activation des extensions SQL...');
      await client.query('CREATE EXTENSION IF NOT EXISTS "uuid-ossp";');
      await client.query('CREATE EXTENSION IF NOT EXISTS "pgcrypto";');

      // 2. Table USERS
      logger.info('→ Création de la table USERS...');
      await client.query(`
        CREATE TABLE IF NOT EXISTS users (
          id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
          email_encrypted VARCHAR(512) UNIQUE NOT NULL,
          password_hash VARCHAR(255) NOT NULL,
          name VARCHAR(100) NOT NULL,
          level INT NOT NULL DEFAULT 1,
          streak_days INT NOT NULL DEFAULT 1,
          best_streak_days INT NOT NULL DEFAULT 1,
          xp_points INT NOT NULL DEFAULT 50,
          adn_profile_title VARCHAR(150) NOT NULL DEFAULT 'Le Sprinter Ambitieux',
          adn_profile_description TEXT NOT NULL DEFAULT 'Tu excelles sur les défis courts et intenses. Ton pic d''efficacité est atteint le matin.',
          created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
          updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
        );
      `);

      // 3. Table GOALS
      logger.info('→ Création de la table GOALS...');
      await client.query(`
        CREATE TABLE IF NOT EXISTS goals (
          id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
          user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
          title TEXT NOT NULL,
          subtitle TEXT NOT NULL DEFAULT '',
          status VARCHAR(50) NOT NULL DEFAULT 'en_cours',
          progress NUMERIC(5,2) NOT NULL DEFAULT 0.20,
          steps_completed INT NOT NULL DEFAULT 1,
          steps_total INT NOT NULL DEFAULT 5,
          xp_reward INT NOT NULL DEFAULT 150,
          is_main BOOLEAN NOT NULL DEFAULT false,
          created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
          updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
        );
      `);

      // 4. Table JOURNEY_STEPS
      logger.info('→ Création de la table JOURNEY_STEPS...');
      await client.query(`
        CREATE TABLE IF NOT EXISTS journey_steps (
          id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
          goal_id UUID NOT NULL REFERENCES goals(id) ON DELETE CASCADE,
          step_number INT NOT NULL,
          title TEXT NOT NULL,
          description TEXT NOT NULL DEFAULT '',
          label VARCHAR(100) DEFAULT NULL,
          status VARCHAR(50) NOT NULL DEFAULT 'locked',
          is_left BOOLEAN NOT NULL DEFAULT false,
          created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
        );
      `);

      // 5. Table DAILY_CHALLENGES
      logger.info('→ Création de la table DAILY_CHALLENGES...');
      await client.query(`
        CREATE TABLE IF NOT EXISTS daily_challenges (
          id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
          user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
          title TEXT NOT NULL,
          time_remaining VARCHAR(50) NOT NULL DEFAULT '4h',
          xp_reward INT NOT NULL DEFAULT 50,
          has_streak_protection BOOLEAN NOT NULL DEFAULT true,
          is_completed_today BOOLEAN NOT NULL DEFAULT false,
          completed_at TIMESTAMPTZ DEFAULT NULL,
          created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
        );
      `);

      // 6. Table USER_BADGES
      logger.info('→ Création de la table USER_BADGES...');
      await client.query(`
        CREATE TABLE IF NOT EXISTS user_badges (
          id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
          user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
          badge_key VARCHAR(50) NOT NULL,
          unlocked_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
          UNIQUE(user_id, badge_key)
        );
      `);

      // 7. Index de performance pour les requêtes rapides
      logger.info('→ Création des index de performance...');
      await client.query('CREATE INDEX IF NOT EXISTS idx_goals_user_id ON goals(user_id);');
      await client.query('CREATE INDEX IF NOT EXISTS idx_journey_steps_goal_id ON journey_steps(goal_id);');
      await client.query('CREATE INDEX IF NOT EXISTS idx_daily_challenges_user_id ON daily_challenges(user_id);');
      await client.query('CREATE INDEX IF NOT EXISTS idx_user_badges_user_id ON user_badges(user_id);');
    });

    logger.info('✅ Migration PostgreSQL terminée avec succès !');
  } catch (err) {
    logger.error('❌ Échec de la migration PostgreSQL', { error: err.message });
    process.exit(1);
  } finally {
    await pool.end();
  }
};

runMigration();
