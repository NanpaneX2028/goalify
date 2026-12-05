// ─────────────────────────────────────────────────────────────
// modules/payments/payment_routes.js — Routes Express Webhook Paiement
// ─────────────────────────────────────────────────────────────
const express = require('express');
const router = express.Router();
const { handleWebhook } = require('./payment_controller');
const { validateBody, revenueCatWebhookSchema } = require('../../middleware/validate');

router.post('/webhook', validateBody(revenueCatWebhookSchema), handleWebhook);

module.exports = router;
