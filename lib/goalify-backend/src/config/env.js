// ─────────────────────────────────────────────────────────────
// config/env.js — Validation des variables d'environnement
// ─────────────────────────────────────────────────────────────
require('dotenv').config();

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

function validateEnv() {
  const missing = [];

  for (const key of REQUIRED_IN_ALL) {
    if (!process.env[key]) {
      missing.push(key);
    }
  }

  if (process.env.NODE_ENV === 'production') {
    for (const key of REQUIRED_IN_PRODUCTION) {
      if (!process.env[key]) missing.push(key);
    }

    if (process.env.ENCRYPTION_KEY?.length !== 64) {
      console.error('❌ ENCRYPTION_KEY doit faire exactement 64 caractères hexadécimaux (32 bytes)');
      process.exit(1);
    }

    if (process.env.JWT_ACCESS_SECRET?.length < 32) {
      console.error('❌ JWT_ACCESS_SECRET trop court — minimum 32 caractères');
      process.exit(1);
    }

    if (process.env.JWT_REFRESH_SECRET?.length < 32) {
      console.error('❌ JWT_REFRESH_SECRET trop court — minimum 32 caractères');
      process.exit(1);
    }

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
    console.error('→ Renseignez ces variables dans le panneau de votre hébergeur (Railway/Render).');
    process.exit(1);
  }

  // ── Validation du format des URLs (DATABASE_URL & REDIS_URL) ──────────────
  if (process.env.DATABASE_URL) {
    try {
      new URL(process.env.DATABASE_URL.trim());
    } catch (e) {
      console.error(`❌ DATABASE_URL invalide sur votre hébergeur: "${process.env.DATABASE_URL}". Format attendu: postgresql://user:pass@host:port/dbname?sslmode=require`);
      process.exit(1);
    }
  }

  if (process.env.REDIS_URL) {
    try {
      new URL(process.env.REDIS_URL.trim());
    } catch (e) {
      console.error(`❌ REDIS_URL invalide sur votre hébergeur: "${process.env.REDIS_URL}". Format attendu: rediss://default:token@host.upstash.io:6380 (ou redis://)`);
      process.exit(1);
    }
  }

  console.log('✅ Variables d\'environnement validées');
}

validateEnv();

module.exports = {
  NODE_ENV:   process.env.NODE_ENV || 'development',
  PORT:       parseInt(process.env.PORT || '3000', 10),
  IS_PROD:    process.env.NODE_ENV === 'production',
  IS_DEV:     process.env.NODE_ENV === 'development',

  db: {
    url:                   process.env.DATABASE_URL?.trim(),
    poolMax:               parseInt(process.env.DB_POOL_MAX || '10', 10),
    idleTimeoutMillis:     parseInt(process.env.DB_POOL_IDLE_TIMEOUT || '30000', 10),
    connectionTimeout:     parseInt(process.env.DB_CONNECTION_TIMEOUT || '2000', 10),
    sslRejectUnauthorized: process.env.DB_SSL_REJECT_UNAUTHORIZED !== 'false',
    sslCa:                 process.env.DB_SSL_CA || '',
  },

  redis: {
    url: process.env.REDIS_URL?.trim(),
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
      model:  process.env.GROQ_MODEL || 'openai/gpt-oss-20b',
    },
    claude: {
      apiKey: process.env.CLAUDE_API_KEY,
      model:  process.env.CLAUDE_MODEL || 'claude-sonnet-4-6',
    },
  },

  revenueCat: {
    webhookSecret: process.env.REVENUECAT_WEBHOOK_SECRET || '',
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
