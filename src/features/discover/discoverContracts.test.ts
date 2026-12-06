import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import test from "node:test";

const read = (relativePath: string) =>
  readFileSync(new URL(relativePath, import.meta.url), "utf8");

test("unapproved high-risk features are hidden and direct routes are gated", () => {
  const discover = read("./DiscoverScreen.tsx");
  assert.match(discover, /productionReady !== false/);

  for (const route of [
    "../../../app/chit-fund.tsx",
    "../../../app/missing-persons.tsx",
    "../../../app/anonymous-chat.tsx",
  ]) {
    const source = read(route);
    assert.match(source, /ProductionFeatureUnavailable/);
  }
});

test("buyer product page hides private SKU and exact inventory except a low-stock message", () => {
  const product = read("../../../app/store/[slug]/product/[productSlug].tsx");
  assert.doesNotMatch(product, /SKU \{product\.sku/);
  assert.doesNotMatch(product, /Inventory\{" "\}/);
  assert.match(product, /product\.inventory <= 5/);
});
