// ─────────────────────────────────────────────────────────────
// middleware/rate_limit.js — Rate Limiting distribué via Redis
// ─────────────────────────────────────────────────────────────
const rateLimit = require('express-rate-limit');
const { RedisStore } = require('rate-limit-redis');
const { getClient } = require('../config/redis');
const config = require('../config/env');

// Initialisation paresseuse pour éviter d'appeler RedisStore.loadIncrementScript()
// avant que connectRedis() n'ait établi la connexion au démarrage.
const createLazyRateLimiter = ({ prefix, windowMs, max, keyGenerator, message }) => {
  let redisLimiter = null;
  let memoryLimiter = null;

  const buildOptions = (useRedis) => ({
    windowMs,
    max,
    standardHeaders: true,
    legacyHeaders: false,
    message: { error: message },
    ...(keyGenerator ? { keyGenerator } : {}),
    ...(useRedis
      ? {
          store: new RedisStore({
            prefix,
            sendCommand: (...args) => getClient().sendCommand(args),
          }),
        }
      : {}),
  });

  return (req, res, next) => {
    try {
      const client = getClient();
      if (client && client.isReady) {
        if (!redisLimiter) {
          redisLimiter = rateLimit(buildOptions(true));
        }
        return redisLimiter(req, res, next);
      }
    } catch (_) {
      // Redis non encore prêt : fallback mémoire
    }

    if (!memoryLimiter) {
      memoryLimiter = rateLimit(buildOptions(false));
    }
    return memoryLimiter(req, res, next);
  };
};

// Limiteur global API
const globalLimiter = createLazyRateLimiter({
  prefix: 'rl:global:',
  windowMs: config.security.rateLimitWindow || 60 * 1000,
  max: Math.max(config.security.rateLimitMax || 60, 60),
  message: 'Trop de requêtes. Veuillez patienter un moment.',
});

// Limiteur strict Auth (protection brute-force)
const authLimiter = createLazyRateLimiter({
  prefix: 'rl:auth:',
  windowMs: 15 * 60 * 1000,
  max: 10,
  message: 'Trop de tentatives d\'authentification. Réessayez dans 15 minutes.',
});

// Limiteur IA (protection quotas Groq / Claude)
const aiLimiter = createLazyRateLimiter({
  prefix: 'rl:ai:',
  windowMs: 15 * 60 * 1000,
  max: 25,
  keyGenerator: (req) => req.userId || req.ip,
  message: 'Limite de requêtes IA atteinte. Patientez quelques minutes.',
});

module.exports = {
  globalLimiter,
  authLimiter,
  aiLimiter,
};
