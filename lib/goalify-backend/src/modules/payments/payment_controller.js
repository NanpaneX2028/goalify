// ─────────────────────────────────────────────────────────────
// modules/payments/payment_controller.js — Contrôleur Webhook Paiement
// ─────────────────────────────────────────────────────────────
const crypto = require('crypto');
const config = require('../../config/env');
const logger = require('../../utils/logger');
const paymentService = require('./payment_service');

const timingSafeEqualString = (a, b) => {
  const bufA = Buffer.from(a, 'utf8');
  const bufB = Buffer.from(b, 'utf8');
  if (bufA.length !== bufB.length) return false;
  return crypto.timingSafeEqual(bufA, bufB);
};

const handleWebhook = async (req, res) => {
  const expectedSecret = config.revenueCat.webhookSecret;
  if (!expectedSecret) {
    logger.error('[REVENUECAT WEBHOOK] REVENUECAT_WEBHOOK_SECRET manquant — requête refusée');
    return res.status(503).json({ error: 'Webhook non configuré' });
  }

  const authHeader = req.headers.authorization || '';
  const providedSecret = authHeader.startsWith('Bearer ')
    ? authHeader.slice(7).trim()
    : authHeader.trim();

  if (!providedSecret || !timingSafeEqualString(providedSecret, expectedSecret)) {
    logger.warn('[REVENUECAT WEBHOOK] Signature invalide rejetée');
    return res.status(401).json({ error: 'Signature webhook invalide' });
  }

  await paymentService.handleRevenueCatWebhook(req.body);
  return res.json({ received: true });
};

module.exports = { handleWebhook };
