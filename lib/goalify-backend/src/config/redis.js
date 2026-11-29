// ─────────────────────────────────────────────────────────────
// config/redis.js — Connexion sécurisée à Redis
//
// Redis est utilisé pour 4 choses dans Goalify :
//   1. Cache (profils, streaks, classements)
//   2. Rate limiting (compteurs par utilisateur)
//   3. Sessions (refresh tokens révocables)
//   4. File d'attente IA (jobs BullMQ)
//
// Upstash en production utilise TLS (rediss://) — le double 's'
// est important pour la connexion chiffrée.
// ─────────────────────────────────────────────────────────────
const { createClient } = require('redis');
const config = require('./env');
const logger = require('../utils/logger');

let redisClient = null;

const connectRedis = async () => {
  redisClient = createClient({
    url: config.redis.url,

    socket: {
      // Reconnexion automatique avec backoff exponentiel
      // Tentative 1 → 100ms, 2 → 200ms, 3 → 400ms... max 3s
      reconnectStrategy: (retries) => {
        if (retries > 10) {
          logger.error('Redis : trop de tentatives de reconnexion, abandon');
          return new Error('Redis max retries exceeded');
        }
        const delay = Math.min(retries * 100, 3000);
        logger.warn(`Redis : reconnexion dans ${delay}ms (tentative ${retries})`);
        return delay;
      },

      // Timeout de connexion : 5 secondes
      connectTimeout: 5000,
    },
  });

  // ── Gestion des événements ─────────────────────────────
  redisClient.on('error', (err) => {
    // Log sans détails sensibles
    logger.error('Erreur Redis', { code: err.code });
  });

  redisClient.on('connect', () => {
    logger.info('✅ Redis connecté');
  });

  redisClient.on('reconnecting', () => {
    logger.warn('Redis : reconnexion en cours...');
  });

  redisClient.on('ready', () => {
    logger.info('Redis : prêt à recevoir des commandes');
  });

  await redisClient.connect();
  return redisClient;
};

// ── Helpers sécurisés ──────────────────────────────────────
// On n'appelle jamais redisClient directement dans les modules.
// Ces fonctions ajoutent une couche de validation et de logs.

// Récupère une valeur depuis le cache
const getCache = async (key) => {
  try {
    const value = await redisClient.get(key);
    return value ? JSON.parse(value) : null;
  } catch (err) {
    // Si Redis échoue, on continue sans cache
    // L'app fonctionne en mode dégradé, pas en crash
    logger.warn('Redis getCache échoué, mode dégradé', { key });
    return null;
  }
};

// Stocke une valeur avec expiration obligatoire
// On exige TOUJOURS un TTL — pas de données permanentes en cache
const setCache = async (key, value, ttlSeconds) => {
  if (!ttlSeconds) {
    throw new Error('TTL obligatoire pour setCache — pas de cache infini');
  }
  try {
    await redisClient.setEx(key, ttlSeconds, JSON.stringify(value));
    return true;
  } catch (err) {
    logger.warn('Redis setCache échoué', { key });
    return false;
  }
};

// Supprime une entrée du cache (ex: après mise à jour des données)
const deleteCache = async (key) => {
  try {
    await redisClient.del(key);
  } catch (err) {
    logger.warn('Redis deleteCache échoué', { key });
  }
};

// Incrémente un compteur avec expiration (pour le rate limiting)
const incrementWithExpiry = async (key, ttlSeconds) => {
  try {
    const count = await redisClient.incr(key);
    if (count === 1) {
      // On set l'expiration seulement à la première incrémentation
      await redisClient.expire(key, ttlSeconds);
    }
    return count;
  } catch (err) {
    logger.warn('Redis increment échoué', { key });
    return 0;
  }
};

const getClient = () => {
  if (!redisClient) {
    throw new Error('Redis non initialisé — appelle connectRedis() d\'abord');
  }
  return redisClient;
};

module.exports = {
  connectRedis,
  getClient,
  getCache,
  setCache,
  deleteCache,
  incrementWithExpiry,
};
