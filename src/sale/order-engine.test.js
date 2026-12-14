const test = require("node:test");
const assert = require("node:assert/strict");
const {
  BONUS_CAP, SALE_CAP, TOTAL_DISTRIBUTION_CAP, TOKEN_SCALE,
  parseTokenAmount, quoteOrder,
} = require("./order-engine.js");

test("quotes 100 MAVR at 0.055 USDT with a 10% bonus", () => {
  const q = quoteOrder("100");
  assert.equal(q.purchasedMavr, "100");
  assert.equal(q.bonusMavr, "10");
  assert.equal(q.totalMavr, "110");
  assert.equal(q.paymentUsdt, "5.5");
});

test("rounds payment up to one micro-USDT for a tiny order", () => {
  const q = quoteOrder("0.000000000000000001");
  assert.equal(q.purchasedTokenBaseUnits, "1");
  assert.equal(q.bonusTokenBaseUnits, "0");
  assert.equal(q.paymentMicroUsdt, "1");
});

test("rejects zero, negative, malformed, and over-precision amounts", () => {
  for (const value of ["0", "-1", "1e3", "01", "1.0000000000000000001", "abc"]) {
    assert.throws(() => quoteOrder(value));
  }
});

test("maximum permitted purchase stays within the combined cap", () => {
  const q = quoteOrder(SALE_CAP);
  const total = BigInt(q.totalTokenBaseUnits);
  const bonus = BigInt(q.bonusTokenBaseUnits);
  assert.ok(total <= TOTAL_DISTRIBUTION_CAP);
  assert.ok(bonus <= BONUS_CAP);
  assert.equal(total, TOTAL_DISTRIBUTION_CAP - 1n);
});

test("rejects one base unit above the maximum sale allocation", () => {
  assert.throws(() => quoteOrder(SALE_CAP + 1n), /sale allocation cap/);
});

test("bonus uses floor rounding in token base units", () => {
  const q = quoteOrder("0.000000000000000009");
  assert.equal(BigInt(q.bonusTokenBaseUnits), 0n);
  assert.equal(BigInt(q.totalTokenBaseUnits), 9n);
});

test("parser preserves all 18 decimal places", () => {
  assert.equal(parseTokenAmount("1.000000000000000001"), TOKEN_SCALE + 1n);
});
