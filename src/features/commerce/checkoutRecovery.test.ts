import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { test } from "node:test";

const migrationUrl = new URL(
  "../../../supabase/migrations/20260821130000_recover_checkout_and_demo_payment.sql",
  import.meta.url,
);

async function checkoutMigration() {
  return readFile(migrationUrl, "utf8");
}

test("checkout is buyer-owned, validates COD KYC, clears the cart, and keeps creator attribution", async () => {
  const sql = await checkoutMigration();

  assert.match(sql, /current_user_id uuid := auth\.uid\(\)/);
  assert.match(sql, /if current_user_id is null then/);
  assert.match(sql, /access\.buyer_kyc_status = 'verified'/);
  assert.match(sql, /Cash on delivery requires verified Buyer KYC/);
  assert.match(sql, /delete from public\.cart_items\s+where buyer_id = current_user_id/);
  assert.match(sql, /promotion_id,\s+promotion_click_id,\s+creator_id/s);
});

test("legacy non-production demo payment behavior remains explicit and auditable", async () => {
  const sql = await checkoutMigration();

  assert.match(sql, /selected_payment_status := case when selected_payment_method = 'cod' then 'cod_pending' else 'captured_test' end/);
  assert.match(sql, /case when selected_payment_method = 'cod' then 'cod' else 'demo_online' end/);
  assert.doesNotMatch(sql, /external_payment_pending'\s*;\s*--\s*new checkout/i);
});

test("abandoned checkout reservations are released without deleting their audit records", async () => {
  const sql = await checkoutMigration();

  assert.match(sql, /set inventory_reserved = greatest\(0, product\.inventory_reserved - abandoned\.quantity\)/);
  assert.match(sql, /set status = 'failed'/);
  assert.match(sql, /payment_status = 'failed'/);
  assert.doesNotMatch(sql, /delete from public\.orders/);
  assert.doesNotMatch(sql, /delete from public\.checkout_groups/);
});

test("seller lifecycle is forward-only and delivery settles stock and commission", async () => {
  const sql = await checkoutMigration();

  for (const transition of [
    "'placed', 'confirmed'",
    "'confirmed', 'processing'",
    "'processing', 'shipped'",
    "'shipped', 'out_for_delivery'",
    "'out_for_delivery', 'delivered'",
  ]) {
    assert.ok(sql.includes(transition), `missing lifecycle transition ${transition}`);
  }
  assert.match(sql, /inventory = greatest\(0, product\.inventory - sold\.quantity\)/);
  assert.match(sql, /inventory_reserved = greatest\(0, product\.inventory_reserved - sold\.quantity\)/);
  assert.match(sql, /set status = 'confirmed'/);
});

test("checkout and fulfillment RPCs are not executable by public or anonymous roles", async () => {
  const sql = await checkoutMigration();

  assert.match(sql, /revoke all on function public\.create_creator_commerce_checkout[\s\S]+from public, anon/);
  assert.match(sql, /grant execute on function public\.create_creator_commerce_checkout[\s\S]+to authenticated/);
  assert.match(sql, /revoke all on function public\.seller_update_creator_commerce_fulfillment[\s\S]+from public, anon/);
  assert.match(sql, /grant execute on function public\.seller_update_creator_commerce_fulfillment[\s\S]+to authenticated/);
});

test("commerce screens do not block initial load on an auth user network round trip", async () => {
  const repository = await readFile(
    new URL("../creatorCommerce/lifecycleRepository.ts", import.meta.url),
    "utf8",
  );

  assert.match(repository, /client\.auth\.getSession\?\.bind\(client\.auth\)/);
  assert.match(repository, /await getSession\(\)[\s\S]*sessionData\.session\?\.user\?\.id/);
  assert.match(repository, /if \(sessionUserId\) return sessionUserId/);
  assert.match(repository, /client\.auth\.getUser\(\)/);
});

test("cart and checkout only use full-screen loaders before first hydration", async () => {
  const screen = await readFile(
    new URL("CartCheckoutScreens.tsx", import.meta.url),
    "utf8",
  );

  assert.match(screen, /const \[hydrated, setHydrated\] = useState\(false\)/);
  assert.match(screen, /if \(!hydrated\) setLoading\(true\)/);
  assert.match(screen, /setHydrated\(true\)/);
  assert.match(screen, /if \(loading && !hydrated\) return <LoadingState label="Loading your bag…"/);
  assert.match(screen, /if \(loading && !hydrated\) return <LoadingState label="Preparing secure checkout…"/);
});

test("commerce canonicalizes Indian states on both client and server", async () => {
  const helper = await readFile(new URL("indiaStateCodes.ts", import.meta.url), "utf8");
  const hardening = await readFile(
    new URL("../../../supabase/migrations/20261206230705_commerce_order_state_hardening.sql", import.meta.url),
    "utf8",
  );
  assert.match(helper, /KARNATAKA:\s*"KA"/);
  assert.match(helper, /TELANGANA:\s*"TS"/);
  assert.match(helper, /throw new Error\("Select a valid Indian state or union territory\."\)/);
  assert.match(hardening, /private\.india_state_code/);
  assert.match(hardening, /canonicalize_buyer_delivery_address_state/);
  assert.match(hardening, /canonicalize_storefront_state/);
  assert.match(hardening, /canonicalize_seller_application_state/);
  assert.match(hardening, /guard_checkout_payment_mode/);
  assert.match(hardening, /Online payment is unavailable until a verified payment provider is connected/);
  assert.match(hardening, /function private\.canonicalize_commerce_state\(\)[\s\S]*?security definer[\s\S]*?set search_path = ''/);
  assert.match(hardening, /function private\.guard_checkout_payment_mode\(\)[\s\S]*?security definer[\s\S]*?set search_path = ''/);
});

test("orders receive a stable public reference and seller delivery projection", async () => {
  const hardening = await readFile(new URL("../../../supabase/migrations/20261206230705_commerce_order_state_hardening.sql", import.meta.url), "utf8");
  const repository = await readFile(new URL("supabaseShopRepository.ts", import.meta.url), "utf8");
  const sellerStudio = await readFile(new URL("SellerStudioScreen.tsx", import.meta.url), "utf8");
  assert.match(hardening, /public_order_number text/);
  assert.match(hardening, /create unique index if not exists orders_public_order_number_key/);
  assert.match(repository, /public_order_number/);
  assert.match(repository, /delivery_address_snapshot/);
  assert.match(sellerStudio, /order\.publicOrderNumber/);
  assert.match(sellerStudio, /order\.deliveryAddress\.recipientName/);
});

test("production checkout does not offer or claim demo online payment", async () => {
  const screen = await readFile(new URL("CartCheckoutScreens.tsx", import.meta.url), "utf8");
  assert.doesNotMatch(screen, /Online Payment \/ UPI \(Demo\)/);
  assert.doesNotMatch(screen, /Place Demo Online Order/);
  assert.doesNotMatch(screen, /protected by Supabase row-level security/);
  assert.match(screen, /Online payment will appear here after a verified payment provider is connected/);
});
