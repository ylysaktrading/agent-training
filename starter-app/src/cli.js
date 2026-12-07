#!/usr/bin/env node
// Usage: node src/cli.js <total> <name> [name...] [--tip 15] [--currency USD]
import { toCents, fromCents, splitBill, addTip } from "./split.js";

const args = process.argv.slice(2);
const tipIdx = args.indexOf("--tip");
let tip = 0;
if (tipIdx !== -1) {
  tip = Number(args[tipIdx + 1]);
  args.splice(tipIdx, 2);
}

const currencyIdx = args.indexOf("--currency");
let currency = getDefaultCurrency();
if (currencyIdx !== -1) {
  currency = args[currencyIdx + 1];
  args.splice(currencyIdx, 2);
}

const [total, ...people] = args;

if (!total || people.length === 0) {
  console.error("Usage: split <total> <name> [name...] [--tip 15] [--currency USD]");
  process.exit(1);
}

const cents = addTip(toCents(total), tip);
for (const { name, cents: c } of splitBill(cents, people)) {
  console.log(`${name.padEnd(12)} ${fromCents(c, currency)}`);
}

function getDefaultCurrency() {
  try {
    const locale = new Intl.NumberFormat().resolvedOptions().locale;
    const regionCode = locale.split("-")[1]?.toUpperCase();
    
    const currencyMap = {
      US: "USD",
      GB: "GBP",
      DE: "EUR",
      FR: "EUR",
      JP: "JPY",
      IN: "INR",
      CN: "CNY",
      CH: "CHF",
      CA: "CAD",
      AU: "AUD",
    };
    
    return currencyMap[regionCode] || "USD";
  } catch {
    return "USD";
  }
}
