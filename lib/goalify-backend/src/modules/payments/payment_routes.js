// ─────────────────────────────────────────────────────────────
// modules/payments/payment_routes.js — Routes Express Webhook Paiement
// ─────────────────────────────────────────────────────────────
const express = require('express');
const router = express.Router();
const { handleWebhook } = require('./payment_controller');

router.post('/webhook', handleWebhook);

module.exports = router;
