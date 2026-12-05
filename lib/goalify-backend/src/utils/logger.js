// ─────────────────────────────────────────────────────────────
// utils/logger.js — Système de logs sécurisé
//
// Règles de sécurité dans les logs :
//   ❌ Jamais de mot de passe
//   ❌ Jamais d'email en clair
//   ❌ Jamais de token JWT
//   ❌ Jamais de données personnelles
//   ✅ IDs anonymisés (userId: "abc123")
//   ✅ Codes d'erreur
//   ✅ Durées de requêtes
//   ✅ Timestamps
//
// Winston écrit dans la console ET dans des fichiers rotatifs.
// Les fichiers de log sont séparés par niveau et par jour.
// ─────────────────────────────────────────────────────────────
const winston = require('winston');
const DailyRotateFile = require('winston-daily-rotate-file');
const config = require('../config/env');
const path = require('path');

// ── Champs à masquer automatiquement dans les logs ─────────
// Si un objet contient ces clés, leur valeur est remplacée
const SENSITIVE_FIELDS = [
  'password', 'password_hash', 'token', 'accessToken',
  'refreshToken', 'apiKey', 'secret', 'email', 'email_enc',
  'authorization', 'cookie',
];

// Filtre récursif qui masque les données sensibles
const maskSensitiveData = (obj, seen = new WeakSet()) => {
  if (typeof obj !== 'object' || obj === null) return obj;
  if (seen.has(obj)) return '[CIRCULAR]';
  seen.add(obj);

  if (Array.isArray(obj)) {
    return obj.map((item) => maskSensitiveData(item, seen));
  }

  const masked = {};
  for (const key of Object.keys(obj)) {
    if (SENSITIVE_FIELDS.some((f) => key.toLowerCase().includes(f))) {
      masked[key] = '[MASQUÉ]';
    } else if (typeof obj[key] === 'object' && obj[key] !== null) {
      masked[key] = maskSensitiveData(obj[key], seen);
    } else {
      masked[key] = obj[key];
    }
  }
  return masked;
};

const PRESERVED_LOG_KEYS = new Set(['level', 'message', 'timestamp', 'stack']);

// ── Format des logs ────────────────────────────────────────
const logFormat = winston.format.combine(
  // Masque les données sensibles directement sur les métadonnées de premier niveau (Winston v3)
  winston.format((info) => {
    for (const key of Object.keys(info)) {
      if (PRESERVED_LOG_KEYS.has(key)) continue;
      if (SENSITIVE_FIELDS.some((f) => key.toLowerCase().includes(f))) {
        info[key] = '[MASQUÉ]';
      } else if (typeof info[key] === 'object' && info[key] !== null) {
        info[key] = maskSensitiveData(info[key]);
      }
    }
    return info;
  })(),

  winston.format.timestamp({ format: 'YYYY-MM-DD HH:mm:ss' }),
  winston.format.errors({ stack: true }),

  // Format différent selon l'environnement
  config.IS_DEV
    ? winston.format.combine(
        winston.format.colorize(),
        winston.format.printf(({ timestamp, level, message, ...meta }) => {
          const metaStr = Object.keys(meta).length
            ? '\n  ' + JSON.stringify(meta, null, 2).replace(/\n/g, '\n  ')
            : '';
          return `${timestamp} [${level}] ${message}${metaStr}`;
        })
      )
    : winston.format.json() // JSON structuré en production pour les outils de monitoring
);

// ── Transports (où écrire les logs) ───────────────────────
const transports = [
  // Console : toujours actif
  new winston.transports.Console(),
];

// Fichiers rotatifs seulement en production
// (en dev les fichiers de log polluent)
if (config.IS_PROD) {
  // Logs d'erreurs — gardés 30 jours
  transports.push(
    new DailyRotateFile({
      filename: path.join(config.logs.dir, 'error-%DATE%.log'),
      datePattern: 'YYYY-MM-DD',
      level: 'error',
      maxFiles: '30d',
      maxSize: '20m',
      zippedArchive: true,
    })
  );

  // Tous les logs — gardés 14 jours
  transports.push(
    new DailyRotateFile({
      filename: path.join(config.logs.dir, 'combined-%DATE%.log'),
      datePattern: 'YYYY-MM-DD',
      maxFiles: '14d',
      maxSize: '50m',
      zippedArchive: true,
    })
  );
}

const logger = winston.createLogger({
  level: config.logs.level,
  format: logFormat,
  transports,
  // Ne pas crasher si un transport échoue
  exitOnError: false,
});

module.exports = logger;
