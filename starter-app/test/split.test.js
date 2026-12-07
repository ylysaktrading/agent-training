import { test } from "node:test";
import assert from "node:assert/strict";
import { splitBill, toCents, addTip } from "../src/split.js";

test("splits evenly when it divides cleanly", () => {
  const out = splitBill(900, ["a", "b", "c"]);
  assert.deepEqual(out.map((p) => p.cents), [300, 300, 300]);
});

test("shares always add up to the total", () => {
  const out = splitBill(10000, ["a", "b", "c"]);
  const sum = out.reduce((s, p) => s + p.cents, 0);
  assert.equal(sum, 10000);
});

test("converts dollars to cents without float errors", () => {
  assert.equal(toCents("19.99"), 1999);
});

test("adds a tip", () => {
  assert.equal(addTip(1000, 15), 1150);
});
