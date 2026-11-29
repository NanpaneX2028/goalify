// ─────────────────────────────────────────────────────────────
// utils/crypto.js — Chiffrement des données personnelles
//
// Utilisé pour chiffrer l'email en base de données.
// Si la base est compromise, les emails restent illisibles.
//
// Algorithme : AES-256-GCM
//   - AES-256 : chiffrement symétrique très solide
//   - GCM     : mode qui garantit l'intégrité (détecte la falsification)
//   - IV      : vecteur d'initialisation aléatoire à chaque chiffrement
//               (même email → résultat différent à chaque fois)
//
// Schéma de stockage : iv:authTag:données_chiffrées (tout en hex)
// ─────────────────────────────────────────────────────────────
const crypto = require('crypto');
const config = require('../config/env');

const ALGORITHM = 'aes-256-gcm';
const IV_LENGTH = 16;      // 128 bits — standard GCM
const AUTH_TAG_LENGTH = 16; // 128 bits — tag d'authentification GCM

// La clé doit être un Buffer de 32 bytes (256 bits)
// On la dérive depuis la string hexadécimale du .env
const getKey = () => Buffer.from(config.encryption.key, 'hex');

// ── Chiffrement ────────────────────────────────────────────
// Entrée  : string en clair (ex: "user@email.com")
// Sortie  : string chiffrée (ex: "a1b2c3:d4e5f6:789abc...")
const encrypt = (plaintext) => {
  if (!plaintext) return null;

  // IV aléatoire à chaque chiffrement — crucial pour la sécurité
  // Sans IV aléatoire, deux emails identiques auraient le même chiffré
  const iv = crypto.randomBytes(IV_LENGTH);

  const cipher = crypto.createCipheriv(ALGORITHM, getKey(), iv);

  const encrypted = Buffer.concat([
    cipher.update(plaintext, 'utf8'),
    cipher.final(),
  ]);

  // getAuthTag() doit être appelé APRÈS cipher.final()
  const authTag = cipher.getAuthTag();

  // On concatène iv + authTag + données chiffrées en hex
  // séparés par ':' pour pouvoir les séparer au déchiffrement
  return [
    iv.toString('hex'),
    authTag.toString('hex'),
    encrypted.toString('hex'),
  ].join(':');
};

// ── Déchiffrement ──────────────────────────────────────────
// Entrée  : string chiffrée (format iv:authTag:données)
// Sortie  : string en clair ou null si invalide
const decrypt = (encryptedData) => {
  if (!encryptedData) return null;

  try {
    const parts = encryptedData.split(':');
    if (parts.length !== 3) throw new Error('Format invalide');

    const [ivHex, authTagHex, encryptedHex] = parts;

    const iv      = Buffer.from(ivHex,      'hex');
    const authTag = Buffer.from(authTagHex,  'hex');
    const encrypted = Buffer.from(encryptedHex, 'hex');

    const decipher = crypto.createDecipheriv(ALGORITHM, getKey(), iv);
    decipher.setAuthTag(authTag);

    const decrypted = Buffer.concat([
      decipher.update(encrypted),
      decipher.final(), // Lance une erreur si authTag invalide (données falsifiées)
    ]);

    return decrypted.toString('utf8');

  } catch (err) {
    // On ne log pas le détail — pourrait révéler des infos sur les données
    return null;
  }
};

// ── Hash d'email pour la recherche ────────────────────────
// Le chiffrement AES produit un résultat différent à chaque fois
// (à cause de l'IV aléatoire) — on ne peut donc pas faire
// SELECT * WHERE email_enc = encrypt(email) directement.
//
// Solution : stocker aussi un HASH déterministe de l'email
// pour la recherche, en plus de la version chiffrée pour l'affichage.
//
// SHA-256 avec sel fixe (HMAC) — le sel empêche les attaques
// par table arc-en-ciel (rainbow table attacks).
const hashEmail = (email) => {
  if (!email) return null;

  // On normalise l'email avant de hasher (minuscules, trim)
  const normalized = email.toLowerCase().trim();

  // HMAC-SHA256 avec la clé de chiffrement comme sel
  return crypto
    .createHmac('sha256', getKey())
    .update(normalized)
    .digest('hex');
};

// ── Hash de token pour stockage ────────────────────────────
// Les refresh tokens ne sont jamais stockés en clair en base.
// On stocke seulement leur hash SHA-256.
// Ainsi même en cas de fuite de la base, les tokens sont inutilisables.
const hashToken = (token) => {
  return crypto.createHash('sha256').update(token).digest('hex');
};

// ── Génération de token sécurisé ───────────────────────────
const generateSecureToken = (bytes = 32) => {
  return crypto.randomBytes(bytes).toString('hex');
};

module.exports = {
  encrypt,
  decrypt,
  hashEmail,
  hashToken,
  generateSecureToken,
};
