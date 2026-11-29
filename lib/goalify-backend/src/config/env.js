// ─────────────────────────────────────────────────────────────
// config/env.js — Validation des variables d'environnement
//
// Ce fichier est le PREMIER chargé au démarrage du serveur.
// Il vérifie que toutes les variables critiques sont présentes
// AVANT que l'app démarre.
//
// Principe de sécurité : fail fast.
// Mieux vaut crasher au démarrage avec un message clair
// que de démarrer avec une config incomplète et avoir des
// comportements imprévisibles en production.
// ─────────────────────────────────────────────────────────────
require('dotenv').config();

// Variables obligatoires selon l'environnement
const REQUIRED_IN_ALL = [
  'DATABASE_URL',
  'REDIS_URL',
  'JWT_ACCESS_SECRET',
  'JWT_REFRESH_SECRET',
  'ENCRYPTION_KEY',
  'AI_PROVIDER',
];

const REQUIRED_IN_PRODUCTION = [
  'NODE_ENV',
  'PORT',
];

// Validation au démarrage
function validateEnv() {
  const missing = [];

  // Vérifie les variables obligatoires partout
  for (const key of REQUIRED_IN_ALL) {
    if (!process.env[key]) {
      missing.push(key);
    }
  }

  // En production, vérifications supplémentaires
  if (process.env.NODE_ENV === 'production') {
    for (const key of REQUIRED_IN_PRODUCTION) {
      if (!process.env[key]) missing.push(key);
    }

    // La clé de chiffrement doit faire exactement 64 chars (32 bytes hex)
    if (process.env.ENCRYPTION_KEY?.length !== 64) {
      console.error('❌ ENCRYPTION_KEY doit faire exactement 64 caractères hexadécimaux');
      process.exit(1);
    }

    // JWT secrets doivent être assez longs
    if (process.env.JWT_ACCESS_SECRET?.length < 32) {
      console.error('❌ JWT_ACCESS_SECRET trop court — minimum 32 caractères');
      process.exit(1);
    }

    // Vérifie que le fournisseur IA est configuré
    const provider = process.env.AI_PROVIDER;
    if (provider === 'groq' && !process.env.GROQ_API_KEY) {
      missing.push('GROQ_API_KEY');
    }
    if (provider === 'claude' && !process.env.CLAUDE_API_KEY) {
      missing.push('CLAUDE_API_KEY');
    }
  }

  if (missing.length > 0) {
    console.error('❌ Variables d\'environnement manquantes :');
    missing.forEach(key => console.error(`   - ${key}`));
    console.error('→ Copie .env.example en .env et remplis les valeurs.');
    process.exit(1);
  }

  console.log('✅ Variables d\'environnement validées');
}

validateEnv();

// Export de la config typée — on accède toujours via cet objet,
// jamais via process.env directement dans le reste du code.
// Avantage : valeurs par défaut centralisées, plus facile à tester.
module.exports = {
  NODE_ENV:   process.env.NODE_ENV || 'development',
  PORT:       parseInt(process.env.PORT || '3000', 10),
  IS_PROD:    process.env.NODE_ENV === 'production',
  IS_DEV:     process.env.NODE_ENV === 'development',

  db: {
    url:               process.env.DATABASE_URL,
    poolMax:           parseInt(process.env.DB_POOL_MAX || '10', 10),
    idleTimeoutMillis: parseInt(process.env.DB_POOL_IDLE_TIMEOUT || '30000', 10),
    connectionTimeout: parseInt(process.env.DB_CONNECTION_TIMEOUT || '2000', 10),
  },

  redis: {
    url: process.env.REDIS_URL,
  },

  jwt: {
    accessSecret:  process.env.JWT_ACCESS_SECRET,
    refreshSecret: process.env.JWT_REFRESH_SECRET,
    accessExpires: process.env.JWT_ACCESS_EXPIRES  || '15m',
    refreshExpires: process.env.JWT_REFRESH_EXPIRES || '30d',
  },

  encryption: {
    key: process.env.ENCRYPTION_KEY,
  },

  ai: {
    provider: process.env.AI_PROVIDER || 'ollama',
    ollama: {
      baseUrl: process.env.OLLAMA_BASE_URL || 'http://localhost:11434',
      model:   process.env.OLLAMA_MODEL   || 'mistral',
    },
    groq: {
      apiKey: process.env.GROQ_API_KEY,
      model:  process.env.GROQ_MODEL || 'mixtral-8x7b-32768',
    },
    claude: {
      apiKey: process.env.CLAUDE_API_KEY,
      model:  process.env.CLAUDE_MODEL || 'claude-sonnet-4-6',
    },
  },

  security: {
    allowedOrigins:    process.env.ALLOWED_ORIGINS || '*',
    rateLimitWindow:   parseInt(process.env.RATE_LIMIT_WINDOW_MS    || '60000', 10),
    rateLimitMax:      parseInt(process.env.RATE_LIMIT_MAX_REQUESTS || '30', 10),
  },

  logs: {
    level: process.env.LOG_LEVEL || 'debug',
    dir:   process.env.LOG_DIR   || './logs',
  },
};
