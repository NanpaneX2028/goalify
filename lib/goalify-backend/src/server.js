// ─────────────────────────────────────────────────────────────
// server.js — Point d'entrée du backend Goalify
//
// Ordre de démarrage CRITIQUE :
//   1. Validation des variables d'environnement (env.js)
//   2. Connexion Redis
//   3. Connexion PostgreSQL
//   4. Configuration Express + middlewares sécurité
//   5. Chargement des routes
//   6. Démarrage du serveur HTTP
//
// Si une étape échoue, on arrête tout (fail fast).
// ─────────────────────────────────────────────────────────────

// ── 1. Validation de l'environnement ──────────────────────
// DOIT être le premier require — avant tout le reste
const config = require('./config/env');

const express      = require('express');
const helmet       = require('helmet');
const cors         = require('cors');
const compression  = require('compression');
const cookieParser = require('cookie-parser');

// Import nécessaire pour gérer les async errors dans Express
require('express-async-errors');

const logger          = require('./utils/logger');
const { connectRedis }  = require('./config/redis');
const { testConnection } = require('./config/database');
const { globalLimiter } = require('./middleware/rate_limit');

const app = express();

// Nécessaire derrière le reverse proxy Railway/Render pour req.ip et rate-limiting
app.set('trust proxy', 1);

// ═══════════════════════════════════════════════════════════
// MIDDLEWARES DE SÉCURITÉ
// L'ordre est important — la sécurité s'applique AVANT
// tout traitement des requêtes
// ═══════════════════════════════════════════════════════════

// ── Helmet — Headers HTTP de sécurité ─────────────────────
// Configure automatiquement ~12 headers qui protègent contre :
// XSS, clickjacking, MIME sniffing, etc.
app.use(helmet({
  // Content Security Policy — ce que le navigateur peut charger
  contentSecurityPolicy: {
    directives: {
      defaultSrc: ["'self'"],
      scriptSrc:  ["'self'"],
      styleSrc:   ["'self'"],
      imgSrc:     ["'self'", 'data:'],
    },
  },
  // Force HTTPS en production
  hsts: config.IS_PROD
    ? { maxAge: 31536000, includeSubDomains: true, preload: true }
    : false,
}));

// ── CORS — Origines autorisées ─────────────────────────────
// En dev : toutes les origines (Flutter en local)
// En prod : SEULEMENT les domaines configurés (les requêtes natives mobiles sans Origin restent autorisées)
const allowedOriginsList = config.security.allowedOrigins
  .split(',')
  .map((o) => o.trim())
  .filter(Boolean);
const isWildcardOrigin = allowedOriginsList.length === 0 || allowedOriginsList.includes('*');

const corsOptions = {
  origin: config.IS_PROD
    ? (isWildcardOrigin ? false : allowedOriginsList)
    : '*',
  methods: ['GET', 'POST', 'PATCH', 'DELETE'],
  allowedHeaders: ['Content-Type', 'Authorization'],
  credentials: !isWildcardOrigin,
  // Cache la réponse preflight 10 minutes
  maxAge: 600,
};
app.use(cors(corsOptions));

// ── Compression ───────────────────────────────────────────
// Compresse les réponses JSON — réduit la bande passante de 60-80%
app.use(compression());

// ── Parsing du body ───────────────────────────────────────
// Limite à 10kb — protège contre les attaques par payload géant
app.use(express.json({ limit: '10kb' }));
app.use(express.urlencoded({ extended: false, limit: '10kb' }));

// ── Cookies sécurisés ─────────────────────────────────────
// Nécessaire pour lire les refresh tokens en HttpOnly cookie
app.use(cookieParser());

// ── Log de chaque requête ─────────────────────────────────
// Sans données sensibles — juste méthode, URL, durée, statut
app.use((req, res, next) => {
  const start = Date.now();
  res.on('finish', () => {
    // On ne log pas les URLs qui contiennent des tokens
    const safeUrl = req.path.replace(/\/[a-f0-9-]{36}/gi, '/:id');
    logger.info('Requête', {
      method:   req.method,
      path:     safeUrl,
      status:   res.statusCode,
      duration: `${Date.now() - start}ms`,
      // Pas d'IP complète — 3 premiers octets seulement (RGPD)
      ip: req.ip?.split('.').slice(0, 3).join('.') + '.x',
    });
  });
  next();
});

// ═══════════════════════════════════════════════════════════
// ROUTES
// ═══════════════════════════════════════════════════════════

// Route de santé — vérifie que le serveur tourne
// Utilisée par Railway/Render pour les health checks
app.get('/health', (req, res) => {
  res.json({
    status:    'ok',
    timestamp: new Date().toISOString(),
    env:       config.NODE_ENV,
    ai:        config.ai.provider,
  });
});

// ── Rate Limiter Global sur /api ──────────────────────────
app.use('/api', globalLimiter);

// ── Routes API v1 ──────────────────────────────────────────
app.use('/api/v1/auth',     require('./modules/auth/auth_routes'));
app.use('/api/v1/ai',       require('./modules/ai/ai_routes'));
app.use('/api/v1/user',     require('./modules/user/user_routes'));
app.use('/api/v1/goals',    require('./modules/goals/goals_routes'));
app.use('/api/v1/payments', require('./modules/payments/payment_routes'));

// ── Route 404 ─────────────────────────────────────────────
app.use((req, res) => {
  res.status(404).json({ error: 'Route non trouvée' });
});

// ── Gestionnaire d'erreurs global ─────────────────────────
// Attrape toutes les erreurs non gérées dans les routes async
// DOIT avoir 4 paramètres (err, req, res, next) — c'est Express
// eslint-disable-next-line no-unused-vars
app.use((err, req, res, next) => {
  // Log sans exposer les détails internes au client
  logger.error('Erreur non gérée', {
    message: err.message,
    code:    err.code,
    // Stack seulement en dev
    ...(config.IS_DEV && { stack: err.stack }),
  });

  // Réponse générique au client
  // On ne révèle JAMAIS les détails d'une erreur 500 en production
  const statusCode = err.statusCode || err.status || 500;
  const clientMessage =
    config.IS_PROD && statusCode >= 500
      ? 'Une erreur interne est survenue'
      : (err.message || 'Une erreur est survenue');

  res.status(statusCode).json({
    error: clientMessage,
  });
});

// ═══════════════════════════════════════════════════════════
// DÉMARRAGE SÉCURISÉ
// ═══════════════════════════════════════════════════════════
const start = async () => {
  try {
    logger.info('🚀 Démarrage de Goalify Backend...');

    // ── 2. Connexion Redis ─────────────────────────────
    await connectRedis();

    // ── 3. Connexion PostgreSQL ────────────────────────
    await testConnection();

    // ── 6. Démarrage HTTP (bind explicite sur 0.0.0.0 pour Railway/Docker) ──
    app.listen(config.PORT, '0.0.0.0', () => {
      logger.info(`✅ Serveur démarré`, {
        port:     config.PORT,
        env:      config.NODE_ENV,
        provider: config.ai.provider,
      });

      if (config.IS_DEV) {
        logger.info(`→ http://localhost:${config.PORT}/health`);
      }
    });

  } catch (err) {
    logger.error('❌ Échec du démarrage', { error: err.message });
    process.exit(1);
  }
};

// ── Arrêt propre ───────────────────────────────────────────
// Quand le process reçoit un signal d'arrêt (Ctrl+C, Railway deploy),
// on ferme proprement les connexions avant de quitter.
// Sans ça, des transactions peuvent rester ouvertes en base.
process.on('SIGTERM', async () => {
  logger.info('Signal SIGTERM reçu — arrêt propre...');
  const { pool } = require('./config/database');
  await pool.end();
  logger.info('Pool PostgreSQL fermé');
  process.exit(0);
});

process.on('SIGINT', async () => {
  logger.info('Signal SIGINT reçu (Ctrl+C) — arrêt propre...');
  const { pool } = require('./config/database');
  await pool.end();
  process.exit(0);
});

// Évite les crashs sur les erreurs non attrapées
process.on('unhandledRejection', (reason) => {
  logger.error('Promise rejetée non gérée', {
    reason: reason?.message || String(reason),
  });
});

start();
