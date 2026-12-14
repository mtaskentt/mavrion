const test = require('node:test');
const assert = require('node:assert/strict');
const { reserveInventory } = require('./inventory-reservations');

function makeStore(inventory) {
  const reservations = new Map();
  const audit = [];
  let reservedSale = 0n;
  let reservedBonus = 0n;

  return {
    reservations,
    audit,
    getReserved: () => ({ sale: reservedSale.toString(), bonus: reservedBonus.toString() }),
    async withTransaction(fn) {
      // Test adapter only. Production requires database transaction isolation.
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
    }
  };
}

const baseInput = {
  idempotencyKey: 'order-key-0001',
  saleAmountBaseUnits: '100000000000000000000',
  bonusAmountBaseUnits: '10000000000000000000',
  createdAt: '2026-12-14T12:00:00.000Z',
  expiresAt: '2026-12-14T12:15:00.000Z'
};

test('reserves sale and bonus inventory together', async () => {
  const store = makeStore({
    active: true,
    saleAvailableBaseUnits: '200000000000000000000',
    bonusAvailableBaseUnits: '20000000000000000000',
    combinedAvailableBaseUnits: '220000000000000000000'
  });
  const result = await reserveInventory(store, baseInput);
  assert.equal(result.status, 'reserved');
  assert.equal(result.totalAmountBaseUnits, '110000000000000000000');
  assert.deepEqual(store.getReserved(), {
    sale: '100000000000000000000',
    bonus: '10000000000000000000'
  });
  assert.equal(store.audit.length, 1);
});

test('same idempotency key and same quote reuses reservation', async () => {
  const store = makeStore({
    active: true,
    saleAvailableBaseUnits: '200000000000000000000',
    bonusAvailableBaseUnits: '20000000000000000000',
    combinedAvailableBaseUnits: '220000000000000000000'
  });
  const first = await reserveInventory(store, baseInput);
  const second = await reserveInventory(store, baseInput);
  assert.equal(first.reused, false);
  assert.equal(second.reused, true);
  assert.equal(store.audit.length, 1);
});

test('same idempotency key with different quote is rejected', async () => {
  const store = makeStore({
    active: true,
    saleAvailableBaseUnits: '200000000000000000000',
    bonusAvailableBaseUnits: '20000000000000000000',
    combinedAvailableBaseUnits: '220000000000000000000'
  });
  await reserveInventory(store, baseInput);
  await assert.rejects(
    reserveInventory(store, { ...baseInput, saleAmountBaseUnits: '200000000000000000000' }),
    /IDEMPOTENCY_KEY_REUSED_WITH_DIFFERENT_QUOTE/
  );
});

test('rejects insufficient bonus reserve', async () => {
  const store = makeStore({
    active: true,
    saleAvailableBaseUnits: '200000000000000000000',
    bonusAvailableBaseUnits: '1',
    combinedAvailableBaseUnits: '220000000000000000000'
  });
  await assert.rejects(reserveInventory(store, baseInput), /BONUS_INVENTORY_EXCEEDED/);
});

test('rejects inactive campaign and malformed integer input', async () => {
  const store = makeStore({
    active: false,
    saleAvailableBaseUnits: '200000000000000000000',
    bonusAvailableBaseUnits: '20000000000000000000',
    combinedAvailableBaseUnits: '220000000000000000000'
  });
  await assert.rejects(reserveInventory(store, baseInput), /CAMPAIGN_NOT_ACTIVE/);
  await assert.rejects(
    reserveInventory(store, { ...baseInput, saleAmountBaseUnits: '1.5' }),
    /saleAmountBaseUnits must be an unsigned integer string/
  );
});
