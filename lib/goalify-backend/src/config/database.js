// ─────────────────────────────────────────────────────────────
// config/database.js — Connexion sécurisée à PostgreSQL
//
// Points de sécurité importants ici :
//   - SSL activé en production (Neon l'exige)
//   - Pool limité pour éviter de saturer la base
//   - Logs d'erreurs sans données sensibles
//   - Reconnexion automatique en cas de perte de connexion
// ─────────────────────────────────────────────────────────────
const { Pool } = require('pg');
const config   = require('./env');
const logger   = require('../utils/logger');

const poolConfig = {
  connectionString: config.db.url,
  max:                    config.db.poolMax,
  idleTimeoutMillis:      config.db.idleTimeoutMillis,
  connectionTimeoutMillis:config.db.connectionTimeout,
};

// En production (Neon, Railway) → SSL obligatoire
// En dev local → pas de SSL (PostgreSQL local)
if (config.IS_PROD) {
  poolConfig.ssl = {
    rejectUnauthorized: true, // Vérifie le certificat du serveur
  };
}

const pool = new Pool(poolConfig);

// ── Gestion des erreurs du pool ────────────────────────────
// Sans ce handler, une erreur sur une connexion inactive
// fait crasher tout le processus Node.js
pool.on('error', (err) => {
  // On log SANS les détails de la requête (pourraient contenir des données)
  logger.error('Erreur inattendue sur client PostgreSQL inactif', {
    code: err.code,
    // Pas de err.message complet — peut contenir des données SQL
  });
});

pool.on('connect', () => {
  logger.debug('Nouvelle connexion PostgreSQL établie dans le pool');
});

// ── Fonction utilitaire de requête sécurisée ───────────────
// On n'utilise JAMAIS pool.query() directement dans les routes.
// On passe toujours par cette fonction qui :
//   1. Log la durée de la requête (sans les paramètres)
//   2. Gère les erreurs de façon uniforme
//   3. Protège contre les injections (paramètres séparés)
const query = async (text, params) => {
  const start = Date.now();

  try {
    const result = await pool.query(text, params);
    const duration = Date.now() - start;

    // Log en dev pour voir les requêtes lentes
    if (config.IS_DEV && duration > 100) {
      logger.warn('Requête lente détectée', {
        duration: `${duration}ms`,
        // On log seulement le début de la requête, pas les params
        query: text.substring(0, 50) + '...',
      });
    }

    return result;
  } catch (err) {
    logger.error('Erreur requête PostgreSQL', {
      code: err.code,
      // PAS de err.detail — peut contenir des données utilisateur
    });
    throw err;
  }
};

// ── Transaction sécurisée ──────────────────────────────────
// Certaines opérations doivent être atomiques :
// si une étape échoue, tout est annulé.
// Exemple : créer un user ET son profil — les deux ou aucun.
const withTransaction = async (callback) => {
  const client = await pool.connect();

  try {
    await client.query('BEGIN');
    const result = await callback(client);
    await client.query('COMMIT');
    return result;

  } catch (err) {
    // En cas d'erreur : on annule TOUT
    await client.query('ROLLBACK');
    logger.error('Transaction annulée (ROLLBACK)', { code: err.code });
    throw err;

  } finally {
    // TOUJOURS libérer le client dans le pool
    // Sans ça, le pool se sature et l'app se bloque
    client.release();
  }
};

// ── Test de connexion au démarrage ─────────────────────────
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
    // On arrête le serveur si la base est inaccessible
    process.exit(1);
  }
};

module.exports = { pool, query, withTransaction, testConnection };
