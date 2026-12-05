// ─────────────────────────────────────────────────────────────
// modules/payments/payment_service.js — Webhook RevenueCat (100% Intègre)
// ─────────────────────────────────────────────────────────────
const { query } = require('../../config/database');
const logger = require('../../utils/logger');

const UUID_REGEX = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

const handleRevenueCatWebhook = async (eventData) => {
  const { event } = eventData || {};
  if (!event) return;

  const appUserId = event.app_user_id;
  const eventType = event.type;
  const productId = event.product_id || 'premium_subscription';
  const store = event.store || 'google_play';

  logger.info('[REVENUECAT WEBHOOK RECEIVED]', { userId: appUserId, eventType, productId });

  if (!appUserId || !UUID_REGEX.test(appUserId)) {
    logger.warn('[REVENUECAT WEBHOOK] app_user_id absent ou non-UUID ignoré', { appUserId });
    return;
  }

  const isPremium = (eventType === 'INITIAL_PURCHASE' || eventType === 'RENEWAL' || eventType === 'UNCANCELLATION');
  const planName = isPremium ? (productId.includes('annual') ? 'annual' : 'monthly') : 'free';

  try {
    // 1. Mise à jour du statut Premium dans la table USERS
    await query(
      'UPDATE users SET is_premium = $1, subscription_plan = $2, updated_at = NOW() WHERE id = $3',
      [isPremium, planName, appUserId]
    );

    // 2. Traçabilité dans la table SUBSCRIPTIONS
    await query(
      `INSERT INTO subscriptions (user_id, store, product_id, status)
       VALUES ($1, $2, $3, $4)`,
      [appUserId, store, productId, isPremium ? 'active' : 'expired']
    );

    logger.info('[REVENUECAT DB UPDATED]', { userId: appUserId, isPremium, planName });
  } catch (err) {
    logger.error('Erreur mise à jour Webhook RevenueCat', { error: err.message });
  }
};

module.exports = { handleRevenueCatWebhook };
