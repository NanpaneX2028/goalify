// ─────────────────────────────────────────────────────────────
// config/migrate.js — Script de Reconstruction DDL PostgreSQL
// ─────────────────────────────────────────────────────────────
const { pool, withTransaction } = require('./database');
const logger = require('../utils/logger');

const runMigration = async () => {
  logger.info('🛠️ Début de la reconstruction et migration de la base PostgreSQL...');

  try {
    await withTransaction(async (client) => {
      // 1. Extensions SQL
      logger.info('→ Activation des extensions SQL...');
      await client.query('CREATE EXTENSION IF NOT EXISTS "uuid-ossp";');
      await client.query('CREATE EXTENSION IF NOT EXISTS "pgcrypto";');

      // 2. Table USERS
      logger.info('→ Reconstruction de la table USERS...');
      await client.query(`
        CREATE TABLE IF NOT EXISTS users (
          id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
          email_hash VARCHAR(64) UNIQUE NOT NULL,
          email_encrypted VARCHAR(512) NOT NULL,
          password_hash VARCHAR(255) NOT NULL,
          name VARCHAR(100) NOT NULL,
          level INT NOT NULL DEFAULT 1,
          streak_days INT NOT NULL DEFAULT 0,
          best_streak_days INT NOT NULL DEFAULT 0,
          xp_points INT NOT NULL DEFAULT 50,
          is_premium BOOLEAN NOT NULL DEFAULT false,
          subscription_plan VARCHAR(50) NOT NULL DEFAULT 'free',
          last_active_date DATE DEFAULT NULL,
          created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
          updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
        );
      `);

      await client.query('ALTER TABLE users ADD COLUMN IF NOT EXISTS email_hash VARCHAR(64);');
      await client.query('ALTER TABLE users ADD COLUMN IF NOT EXISTS is_premium BOOLEAN NOT NULL DEFAULT false;');
      await client.query('ALTER TABLE users ADD COLUMN IF NOT EXISTS subscription_plan VARCHAR(50) NOT NULL DEFAULT \'free\';');
      await client.query('ALTER TABLE users ADD COLUMN IF NOT EXISTS last_active_date DATE DEFAULT NULL;');

      // 3. Table GOALS (id VARCHAR(100) pour accepter les IDs générés par le client)
      logger.info('→ Reconstruction de la table GOALS...');
      await client.query(`
        CREATE TABLE IF NOT EXISTS goals (
          id VARCHAR(100) PRIMARY KEY,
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

      // Migration de type pour goals.id si la table existait déjà en UUID
      try {
        await client.query('ALTER TABLE journey_steps DROP CONSTRAINT IF EXISTS journey_steps_goal_id_fkey;');
        await client.query('ALTER TABLE goals ALTER COLUMN id TYPE VARCHAR(100);');
        await client.query('ALTER TABLE journey_steps ALTER COLUMN goal_id TYPE VARCHAR(100);');
        await client.query('ALTER TABLE journey_steps ADD CONSTRAINT journey_steps_goal_id_fkey FOREIGN KEY (goal_id) REFERENCES goals(id) ON DELETE CASCADE;');
      } catch (e) {
        logger.warn('Mise à jour du type de colonne goals.id', { error: e.message });
      }

      // 4. Table JOURNEY_STEPS
      logger.info('→ Reconstruction de la table JOURNEY_STEPS...');
      await client.query(`
        CREATE TABLE IF NOT EXISTS journey_steps (
          id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
          goal_id VARCHAR(100) NOT NULL REFERENCES goals(id) ON DELETE CASCADE,
          step_number INT NOT NULL,
          title TEXT NOT NULL,
          description TEXT NOT NULL DEFAULT '',
          label VARCHAR(100) DEFAULT NULL,
          status VARCHAR(50) NOT NULL DEFAULT 'locked',
          is_left BOOLEAN NOT NULL DEFAULT false,
          created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
        );
      `);

      // 5. Table USER_ACTIVITY_LOGS (Calendrier de Discipline Style GitHub)
      logger.info('→ Création de la table USER_ACTIVITY_LOGS...');
      await client.query(`
        CREATE TABLE IF NOT EXISTS user_activity_logs (
          id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
          user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
          activity_date DATE NOT NULL,
          validations_count INT NOT NULL DEFAULT 1,
          created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
          UNIQUE(user_id, activity_date)
        );
      `);

      // 6. Table SUBSCRIPTIONS (Traçabilité RevenueCat)
      logger.info('→ Création de la table SUBSCRIPTIONS...');
      await client.query(`
        CREATE TABLE IF NOT EXISTS subscriptions (
          id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
          user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
          store VARCHAR(50) NOT NULL DEFAULT 'google_play',
          product_id VARCHAR(100) NOT NULL,
          status VARCHAR(50) NOT NULL DEFAULT 'active',
          expires_at TIMESTAMPTZ,
          created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
          updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
        );
      `);

      // 7. Indexation Haute Performance (< 1ms)
      logger.info('→ Création des index B-Tree de haute performance...');
      await client.query('CREATE INDEX IF NOT EXISTS idx_users_email_hash ON users(email_hash);');
      await client.query('CREATE INDEX IF NOT EXISTS idx_goals_user_id ON goals(user_id);');
      await client.query('CREATE INDEX IF NOT EXISTS idx_journey_steps_goal_id ON journey_steps(goal_id);');
      await client.query('CREATE INDEX IF NOT EXISTS idx_user_activity_logs_user_date ON user_activity_logs(user_id, activity_date);');
      await client.query('CREATE INDEX IF NOT EXISTS idx_subscriptions_user_id ON subscriptions(user_id);');
    });

    logger.info('✅ Reconstruction et migration PostgreSQL réussies avec succès !');
  } catch (err) {
    logger.error('❌ Échec de la migration PostgreSQL', { error: err.message });
    process.exit(1);
  } finally {
    await pool.end();
  }
};

runMigration();
