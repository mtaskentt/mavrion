// Reference-only order creation service.
// It creates a quote and reserves inventory through a transactional adapter.
// It does not accept payments, verify chain activity, connect wallets, or transfer MAVR.

const { quoteOrder } = require('./order-engine');
const { reserveInventory } = require('./inventory-reservations');

function requireText(value, field, min = 1, max = 160) {
  if (typeof value !== 'string' || value.trim().length < min || value.length > max) {
    throw new TypeError(field + ' is invalid');
  }
  return value.trim();
}

function requireTimestamp(value, field) {
  const text = requireText(value, field, 20, 40);
  const date = new Date(text);
  if (!Number.isFinite(date.getTime()) || date.toISOString() !== text) {
    throw new TypeError(field + ' must be a canonical ISO-8601 timestamp');
  }
  return date.getTime();
}

/**
 * Creates a server-side order reservation.
 *
 * The supplied store must implement the transactional adapter contract
 * documented in inventory-reservations.js. Production must use a real
 * PostgreSQL transaction with row locks/serializable isolation.
 *
 * The buyer wallet is stored as an untrusted submitted address. This module
 * does not validate TRON Base58Check or prove wallet ownership.
 */
async function createOrder(store, input) {
  if (!input || typeof input !== 'object') {
    throw new TypeError('Order input is required');
  }

  const idempotencyKey = requireText(input.idempotencyKey, 'idempotencyKey', 8, 128);
  const orderId = requireText(input.orderId, 'orderId', 8, 64);
  const orderNumber = requireText(input.orderNumber, 'orderNumber', 6, 64);
  const buyerWalletAddress = requireText(input.buyerWalletAddress, 'buyerWalletAddress', 20, 128);
  const campaignVersion = input.campaignVersion;
  if (!Number.isSafeInteger(campaignVersion) || campaignVersion < 1) {
    throw new TypeError('campaignVersion must be a positive safe integer');
  }
  const paymentAssetId = requireText(input.paymentAssetId, 'paymentAssetId', 3, 80);
  const createdAtMs = requireTimestamp(input.createdAt, 'createdAt');
  const expiresAtMs = requireTimestamp(input.expiresAt, 'expiresAt');
  if (expiresAtMs <= createdAtMs) {
    throw new RangeError('expiresAt must be later than createdAt');
  }

  const quote = quoteOrder(input.purchaseAmountMavr);
  const reservation = await reserveInventory(store, {
    idempotencyKey,
    orderId,
    orderNumber,
    buyerWalletAddress,
    campaignVersion,
    paymentAssetId,
    paymentMicroUsdt: quote.paymentMicroUsdt,
    saleAmountBaseUnits: quote.purchasedTokenBaseUnits,
    bonusAmountBaseUnits: quote.bonusTokenBaseUnits,
    createdAt: input.createdAt,
    expiresAt: input.expiresAt
  });

  return Object.freeze({
    ...reservation,
    quote,
    paymentStatus: 'not_paid',
    deliveryStatus: 'not_queued'
  });
}

module.exports = { createOrder };
