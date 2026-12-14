const test = require('node:test');
const assert = require('node:assert/strict');
const { createOrder } = require('./order-service');

function makeStore(inventory) {
  const reservations = new Map();
  const audit = [];
  let reservedSale = 0n;
  let reservedBonus = 0n;
  return {
    reservations,
    audit,
    async withTransaction(fn) {
      return fn({
        async findReservationByIdempotencyKey(key) {
          return reservations.get(key) || null;
        },
        async lockCampaignInventory() {
          return { ...inventory };
        },
        async incrementReservedInventory(amounts) {
          reservedSale += BigInt(amounts.saleAmountBaseUnits);
          reservedBonus += BigInt(amounts.bonusAmountBaseUnits);
        },
        async insertReservation(record) {
          reservations.set(record.idempotencyKey, { ...record });
          return { ...record };
        },
        async appendAuditEvent(event) { audit.push(event); }
      });
    },
    getReserved() {
      return { sale: reservedSale.toString(), bonus: reservedBonus.toString() };
    }
  };
}

const input = {
  idempotencyKey: 'mavr-order-key-0001',
  orderId: 'order-uuid-000001',
  orderNumber: 'MAVR-2026-0001',
  buyerWalletAddress: 'TAbcdefghijklmnopqrstuvwxyz123456',
  purchaseAmountMavr: '1000',
  campaignVersion: 1,
  paymentAssetId: 'tron-usdt-proposed',
  createdAt: '2026-12-14T12:00:00.000Z',
  expiresAt: '2026-12-14T12:15:00.000Z'
};

function activeStore() {
  return makeStore({
    active: true,
    saleAvailableBaseUnits: '2000000000000000000000000',
    bonusAvailableBaseUnits: '200000000000000000000000',
    combinedAvailableBaseUnits: '2200000000000000000000000'
  });
}

test('creates a quote and reserves purchased plus bonus inventory', async () => {
  const store = activeStore();
  const result = await createOrder(store, input);
  assert.equal(result.status, 'reserved');
  assert.equal(result.orderNumber, input.orderNumber);
  assert.equal(result.buyerWalletAddress, input.buyerWalletAddress);
  assert.equal(result.quote.purchasedMavr, '1000');
  assert.equal(result.quote.bonusMavr, '100');
  assert.equal(result.quote.totalMavr, '1100');
  assert.equal(result.quote.paymentUsdt, '55');
  assert.equal(result.paymentStatus, 'not_paid');
  assert.equal(result.deliveryStatus, 'not_queued');
  assert.equal(store.audit.length, 1);
});

test('same idempotency key and identical order returns the same reservation', async () => {
  const store = activeStore();
  const first = await createOrder(store, input);
  const second = await createOrder(store, input);
  assert.equal(first.reused, false);
  assert.equal(second.reused, true);
  assert.equal(store.audit.length, 1);
});

test('rejects reusing an idempotency key with a different expiry', async () => {
  const store = activeStore();
  await createOrder(store, input);
  await assert.rejects(
    createOrder(store, { ...input, expiresAt: '2026-12-14T12:30:00.000Z' }),
    /IDEMPOTENCY_KEY_REUSED_WITH_DIFFERENT_QUOTE/
  );
});

test('rejects reusing an idempotency key for a different wallet or payment config', async () => {
  const store = activeStore();
  await createOrder(store, input);
  await assert.rejects(
    createOrder(store, { ...input, buyerWalletAddress: 'TAnotherWalletAddress123456789012' }),
    /IDEMPOTENCY_KEY_REUSED_WITH_DIFFERENT_QUOTE/
  );
});

test('rejects invalid or reversed expiry timestamps', async () => {
  const store = activeStore();
  await assert.rejects(
    createOrder(store, { ...input, expiresAt: input.createdAt }),
    /expiresAt must be later than createdAt/
  );
});

test('rejects inactive campaigns without reserving inventory', async () => {
  const store = makeStore({
    active: false,
    saleAvailableBaseUnits: '2000000000000000000000000',
    bonusAvailableBaseUnits: '200000000000000000000000',
    combinedAvailableBaseUnits: '2200000000000000000000000'
  });
  await assert.rejects(createOrder(store, input), /CAMPAIGN_NOT_ACTIVE/);
  assert.equal(store.audit.length, 0);
});
