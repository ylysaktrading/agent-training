#!/usr/bin/env node
// Usage: node src/cli.js <total> <name> [name...] [--tip 15]
import { toCents, fromCents, splitBill, addTip } from "./split.js";

const args = process.argv.slice(2);
const tipIdx = args.indexOf("--tip");
let tip = 0;
if (tipIdx !== -1) {
  tip = Number(args[tipIdx + 1]);
  args.splice(tipIdx, 2);
}
const [total, ...people] = args;

if (!total || people.length === 0) {
  console.error("Usage: split <total> <name> [name...] [--tip 15]");
  process.exit(1);
}

const cents = addTip(toCents(total), tip);
for (const { name, cents: c } of splitBill(cents, people)) {
  console.log(`${name.padEnd(12)} $${fromCents(c)}`);
}
