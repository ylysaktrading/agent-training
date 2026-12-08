// Split a bill between people.
// Amounts are handled in integer cents to avoid floating point errors.

const CURRENCY_SYMBOLS = {
  USD: "$",
  EUR: "€",
  GBP: "£",
  JPY: "¥",
  CHF: "CHF",
  CAD: "C$",
  AUD: "A$",
  INR: "₹",
  CNY: "¥",
};

export function toCents(amount) {
  return Math.round(Number(amount) * 100);
}

export function getCurrencySymbol(code) {
  return CURRENCY_SYMBOLS[code] || code;
}

export function fromCents(cents, currencyCode = "USD") {
  const symbol = getCurrencySymbol(currencyCode);
  return `${symbol}${(cents / 100).toFixed(2)}`;
}

/**
 * Split `totalCents` evenly between `people` names.
 * Returns [{ name, cents }]
 */
export function splitBill(totalCents, people) {
  if (!Number.isInteger(totalCents) || totalCents < 0) {
    throw new Error("total must be a non-negative integer number of cents");
  }
  if (!Array.isArray(people) || people.length === 0) {
    throw new Error("need at least one person");
  }
  const share = Math.floor(totalCents / people.length);
  const remainder = totalCents % people.length;
  return people.map((name, i) => ({
    name,
    cents: share + (i < remainder ? 1 : 0)
  }));
}

/** Add a percentage tip (e.g. 15) to an amount in cents. */
export function addTip(totalCents, percent) {
  return totalCents + Math.round((totalCents * percent) / 100);
}
