// ─────────────────────────────────────────────────────────────
// modules/payments/payment_controller.js — Contrôleur Webhook Paiement
// ─────────────────────────────────────────────────────────────
const paymentService = require('./payment_service');

const handleWebhook = async (req, res) => {
  await paymentService.handleRevenueCatWebhook(req.body);
  res.json({ received: true });
};

module.exports = { handleWebhook };
