// ─────────────────────────────────────────────────────────────
// config/database.js — Connexion sécurisée à PostgreSQL (Neon/Railway)
// ─────────────────────────────────────────────────────────────
const { Pool } = require('pg');
const config   = require('./env');
const logger   = require('../utils/logger');

const poolConfig = {
  connectionString: config.db.url,
  max:                     config.db.poolMax || 10,
  idleTimeoutMillis:       config.db.idleTimeoutMillis || 30000,
  connectionTimeoutMillis: 10000, // 10s pour handshake SSL sur Neon/Railway
};

if (config.IS_PROD) {
  poolConfig.ssl = {
    rejectUnauthorized: config.db.sslRejectUnauthorized,
    ...(config.db.sslCa ? { ca: config.db.sslCa } : {}),
  };
}

const pool = new Pool(poolConfig);

pool.on('error', (err) => {
  logger.error('Erreur inattendue sur client PostgreSQL inactif', {
    code: err.code,
  });
});

pool.on('connect', () => {
  logger.debug('Nouvelle connexion PostgreSQL établie dans le pool');
});

const query = async (text, params) => {
  const start = Date.now();

  try {
    const result = await pool.query(text, params);
    const duration = Date.now() - start;

    if (config.IS_DEV && duration > 100) {
      logger.warn('Requête lente détectée', {
        duration: `${duration}ms`,
        query: text.substring(0, 50) + '...',
      });
    }

    return result;
  } catch (err) {
    logger.error('Erreur requête PostgreSQL', {
      code: err.code,
    });
    throw err;
  }
};

const withTransaction = async (callback) => {
  const client = await pool.connect();

  try {
    await client.query('BEGIN');
    const result = await callback(client);
    await client.query('COMMIT');
    return result;

  } catch (err) {
    await client.query('ROLLBACK');
    logger.error('Transaction annulée (ROLLBACK)', { code: err.code });
    throw err;

  } finally {
    client.release();
  }
};

const testConnection = async () => {
  try {
    const result = await query('SELECT NOW() as time');
    logger.info('✅ PostgreSQL connecté', {
      time: result.rows[0].time,
    });
  } catch (err) {
    logger.error('❌ Impossible de se connecter à PostgreSQL', {
      code: err.code,
    });
    process.exit(1);
  }
};

module.exports = { pool, query, withTransaction, testConnection };
