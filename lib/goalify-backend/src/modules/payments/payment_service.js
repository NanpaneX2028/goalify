// ─────────────────────────────────────────────────────────────
// modules/payments/payment_service.js — Webhook RevenueCat
// ─────────────────────────────────────────────────────────────
const { query } = require('../../config/database');
const logger = require('../../utils/logger');

const handleRevenueCatWebhook = async (eventData) => {
  const { event } = eventData || {};
  if (!event) return;

  const appUserId = event.app_user_id;
  const eventType = event.type;

  logger.info('[REVENUECAT WEBHOOK RECEIVED]', { userId: appUserId, eventType });

  if (!appUserId) return;

  const isPremium = (eventType === 'INITIAL_PURCHASE' || eventType === 'RENEWAL' || eventType === 'UNCANCELLATION');

  try {
    await query(
      'UPDATE users SET adn_profile_title = $1 WHERE id = $2',
      [isPremium ? 'Élève Premium 💎' : 'Élève Goalify', appUserId]
    );
    logger.info('[REVENUECAT DB UPDATED]', { userId: appUserId, isPremium });
  } catch (err) {
    logger.error('Erreur mise à jour Webhook RevenueCat', { error: err.message });
  }
};

module.exports = { handleRevenueCatWebhook };
