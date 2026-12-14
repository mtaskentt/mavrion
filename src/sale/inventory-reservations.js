/**
 * MAVR inventory reservation domain contract.
 *
 * Reference-only: production must provide a database-backed transaction
 * implementation with row locks/serializable isolation. An in-memory mutex
 * is not safe across multiple application instances.
 */

const MAX_UINT = (1n << 256n) - 1n;

function toBaseUnits(value, field) {
  if (typeof value !== 'string' || !/^(0|[1-9]\\d*)$/.test(value)) {
    throw new TypeError(field + ' must be an unsigned integer string');
  }
  const parsed = BigInt(value);
  if (parsed <= 0n || parsed > MAX_UINT) {
    throw new RangeError(field + ' is outside the supported range');
  }
  return parsed;
}

function sameQuote(existing, requested) {
  return existing.saleAmountBaseUnits === requested.saleAmountBaseUnits &&
    existing.bonusAmountBaseUnits === requested.bonusAmountBaseUnits &&
    existing.totalAmountBaseUnits === requested.totalAmountBaseUnits &&
    existing.orderId === requested.orderId &&
    existing.orderNumber === requested.orderNumber &&
    existing.buyerWalletAddress === requested.buyerWalletAddress &&
    existing.paymentMicroUsdt === requested.paymentMicroUsdt &&
    existing.campaignVersion === requested.campaignVersion &&
    existing.paymentAssetId === requested.paymentAssetId &&
    existing.createdAt === requested.createdAt &&
    existing.expiresAt === requested.expiresAt;
}

/**
 * store.withTransaction(async tx => ...)
 *
 * Required tx methods:
 * - findReservationByIdempotencyKey(key)
 * - lockCampaignInventory()
 * - insertReservation(record)
 * - incrementReservedInventory({ saleAmountBaseUnits, bonusAmountBaseUnits })
 * - appendAuditEvent(event)
 *
 * lockCampaignInventory() returns decimal-string fields:
 * - active
 * - saleAvailableBaseUnits
 * - bonusAvailableBaseUnits
 * - combinedAvailableBaseUnits
 */
async function reserveInventory(store, input) {
  if (!store || typeof store.withTransaction !== 'function') {
    throw new TypeError('A transactional store adapter is required');
  }
  if (!input || typeof input.idempotencyKey !== 'string' ||
      input.idempotencyKey.trim().length < 8 ||
      input.idempotencyKey.length > 128) {
    throw new TypeError('A valid idempotencyKey is required');
  }

  const sale = toBaseUnits(input.saleAmountBaseUnits, 'saleAmountBaseUnits');
  const bonus = input.bonusAmountBaseUnits === '0'
    ? 0n
    : toBaseUnits(input.bonusAmountBaseUnits, 'bonusAmountBaseUnits');
  const total = sale + bonus;
  if (total > MAX_UINT) throw new RangeError('Combined amount is too large');

  const requested = {
    saleAmountBaseUnits: sale.toString(),
    bonusAmountBaseUnits: bonus.toString(),
    totalAmountBaseUnits: total.toString(),
    orderId: input.orderId,
    orderNumber: input.orderNumber,
    buyerWalletAddress: input.buyerWalletAddress,
    paymentMicroUsdt: input.paymentMicroUsdt,
    campaignVersion: input.campaignVersion,
    paymentAssetId: input.paymentAssetId,
    createdAt: input.createdAt,
    expiresAt: input.expiresAt
  };

  return store.withTransaction(async (tx) => {
    const existing = await tx.findReservationByIdempotencyKey(input.idempotencyKey);
    if (existing) {
      if (!sameQuote(existing, requested)) {
        throw new Error('IDEMPOTENCY_KEY_REUSED_WITH_DIFFERENT_QUOTE');
      }
      return { ...existing, reused: true };
    }

    const inventory = await tx.lockCampaignInventory();
    if (!inventory || inventory.active !== true) {
      throw new Error('CAMPAIGN_NOT_ACTIVE');
    }

    const saleAvailable = BigInt(inventory.saleAvailableBaseUnits);
    const bonusAvailable = BigInt(inventory.bonusAvailableBaseUnits);
    const combinedAvailable = BigInt(inventory.combinedAvailableBaseUnits);

    if (sale > saleAvailable) throw new Error('SALE_INVENTORY_EXCEEDED');
    if (bonus > bonusAvailable) throw new Error('BONUS_INVENTORY_EXCEEDED');
    if (total > combinedAvailable) throw new Error('COMBINED_INVENTORY_EXCEEDED');

    const record = {
      idempotencyKey: input.idempotencyKey,
      ...requested,
      status: 'reserved'
    };

    await tx.incrementReservedInventory({
      saleAmountBaseUnits: requested.saleAmountBaseUnits,
      bonusAmountBaseUnits: requested.bonusAmountBaseUnits
    });
    const created = await tx.insertReservation(record);
    await tx.appendAuditEvent({
      eventType: 'inventory.reserved',
      idempotencyKey: input.idempotencyKey,
      amounts: requested,
      occurredAt: input.createdAt
    });

    return { ...created, reused: false };
  });
}

module.exports = { reserveInventory };
