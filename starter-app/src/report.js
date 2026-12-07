// Writes report.html: a tiny visual summary of a split.
// (Used in the MCP / browser lab — it has a deliberate layout bug.)
import { writeFileSync } from "node:fs";
import { splitBill, fromCents } from "./split.js";

const rows = splitBill(10000, ["Asha", "Ben", "Chen"])
  .map((r) => `<tr><td>${r.name}</td><td class="amt">$${fromCents(r.cents)}</td></tr>`)
  .join("");

writeFileSync(
  "report.html",
  `<!doctype html><meta charset="utf-8"><title>Split report</title>
<style>
  body { font: 16px system-ui; margin: 40px; }
  table { border-collapse: collapse; width: 320px; }
  td { padding: 8px; border-bottom: 1px solid #ddd; }
  .amt { text-align: right; }
  .total { position: absolute; top: 60px; left: 40px; font-weight: bold; }
</style>
<h1>Dinner split</h1>
<table>${rows}</table>
<p class="total">Total: $100.00</p>`
);
console.log("wrote report.html");
