// Reference-only MAVR order quote engine.
// No payment verification, wallet access, database writes, or token transfers.

const TOKEN_DECIMALS = 18;
const TOKEN_SCALE = 10n ** 18n;
const PRICE_MICRO_USDT_PER_MAVR = 55_000n; // 0.055 USDT
const BONUS_BPS = 1_000n;
const BONUS_BPS_DENOMINATOR = 10_000n;
const TOTAL_DISTRIBUTION_CAP = 12_500_000n * TOKEN_SCALE;

const SALE_CAP = (TOTAL_DISTRIBUTION_CAP * BONUS_BPS_DENOMINATOR) /
  (BONUS_BPS_DENOMINATOR + BONUS_BPS);
const BONUS_CAP = TOTAL_DISTRIBUTION_CAP - SALE_CAP;

function parseTokenAmount(value) {
  if (typeof value !== "string" || !/^(0|[1-9]\d*)(\.\d{1,18})?$/.test(value)) {
    throw new TypeError("Token amount must be a plain decimal string with up to 18 decimals.");
  }
  const parts = value.split(".");
  const whole = parts[0];
  const fraction = parts[1] || "";
  return BigInt(whole) * TOKEN_SCALE +
    BigInt((fraction + "0".repeat(TOKEN_DECIMALS)).slice(0, TOKEN_DECIMALS));
}

function formatUnits(units, decimals = TOKEN_DECIMALS) {
  const scale = 10n ** BigInt(decimals);
  const whole = units / scale;
  const fraction = (units % scale).toString().padStart(decimals, "0").replace(/0+$/, "");
  return fraction ? whole.toString() + "." + fraction : whole.toString();
}

function quoteOrder(purchaseAmount) {
  const purchasedUnits = typeof purchaseAmount === "bigint"
    ? purchaseAmount
    : parseTokenAmount(purchaseAmount);

  if (purchasedUnits <= 0n) throw new RangeError("Purchase amount must be greater than zero.");
  if (purchasedUnits > SALE_CAP) throw new RangeError("Purchase amount exceeds the sale allocation cap.");

  const bonusUnits = (purchasedUnits * BONUS_BPS) / BONUS_BPS_DENOMINATOR;
  const totalUnits = purchasedUnits + bonusUnits;

  if (bonusUnits > BONUS_CAP || totalUnits > TOTAL_DISTRIBUTION_CAP) {
    throw new RangeError("Order exceeds the combined sale and bonus distribution cap.");
  }

  // USDT has 6 decimals; round payment UP to prevent under-collection.
  const numerator = purchasedUnits * PRICE_MICRO_USDT_PER_MAVR;
  const paymentMicroUsdt = (numerator + TOKEN_SCALE - 1n) / TOKEN_SCALE;

  return Object.freeze({
    purchasedTokenBaseUnits: purchasedUnits.toString(),
    bonusTokenBaseUnits: bonusUnits.toString(),
    totalTokenBaseUnits: totalUnits.toString(),
    paymentMicroUsdt: paymentMicroUsdt.toString(),
    purchasedMavr: formatUnits(purchasedUnits),
    bonusMavr: formatUnits(bonusUnits),
    totalMavr: formatUnits(totalUnits),
    paymentUsdt: formatUnits(paymentMicroUsdt, 6),
  });
}

module.exports = {
  TOKEN_SCALE, TOTAL_DISTRIBUTION_CAP, SALE_CAP, BONUS_CAP,
  parseTokenAmount, quoteOrder,
};
