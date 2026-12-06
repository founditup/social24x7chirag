-- Canonical commerce geography and stable public order references.
-- This migration is intentionally provider-neutral and does not enable demo payments.

create or replace function private.india_state_code(raw_value text)
returns text
language sql
immutable
strict
security invoker
set search_path = ''
as $$
  select case regexp_replace(upper(trim(raw_value)), '[^A-Z]', '', 'g')
    when 'AN' then 'AN' when 'ANDAMANNICOBARISLANDS' then 'AN'
    when 'AP' then 'AP' when 'ANDHRAPRADESH' then 'AP'
    when 'AR' then 'AR' when 'ARUNACHALPRADESH' then 'AR'
    when 'AS' then 'AS' when 'ASSAM' then 'AS'
    when 'BR' then 'BR' when 'BIHAR' then 'BR'
    when 'CH' then 'CH' when 'CHANDIGARH' then 'CH'
    when 'CG' then 'CG' when 'CHHATTISGARH' then 'CG'
    when 'CT' then 'CG'
    when 'DN' then 'DN' when 'DADRAANDNAGARHAVELIANDDAMANANDDIU' then 'DN'
    when 'DD' then 'DN'
    when 'DL' then 'DL' when 'DELHI' then 'DL' when 'NCTOFDELHI' then 'DL'
    when 'GA' then 'GA' when 'GOA' then 'GA'
    when 'GJ' then 'GJ' when 'GUJARAT' then 'GJ'
    when 'HR' then 'HR' when 'HARYANA' then 'HR'
    when 'HP' then 'HP' when 'HIMACHALPRADESH' then 'HP'
    when 'JK' then 'JK' when 'JAMMUANDKASHMIR' then 'JK'
    when 'JH' then 'JH' when 'JHARKHAND' then 'JH'
    when 'KA' then 'KA' when 'KARNATAKA' then 'KA'
    when 'KL' then 'KL' when 'KERALA' then 'KL'
    when 'LA' then 'LA' when 'LADAKH' then 'LA'
    when 'LD' then 'LD' when 'LAKSHADWEEP' then 'LD'
    when 'MP' then 'MP' when 'MADHYAPRADESH' then 'MP'
    when 'MH' then 'MH' when 'MAHARASHTRA' then 'MH'
    when 'MN' then 'MN' when 'MANIPUR' then 'MN'
    when 'ML' then 'ML' when 'MEGHALAYA' then 'ML'
    when 'MZ' then 'MZ' when 'MIZORAM' then 'MZ'
    when 'NL' then 'NL' when 'NAGALAND' then 'NL'
    when 'OD' then 'OD' when 'OR' then 'OD' when 'ODISHA' then 'OD' when 'ORISSA' then 'OD'
    when 'PY' then 'PY' when 'PUDUCHERRY' then 'PY' when 'PONDICHERRY' then 'PY'
    when 'PB' then 'PB' when 'PUNJAB' then 'PB'
    when 'RJ' then 'RJ' when 'RAJASTHAN' then 'RJ'
    when 'SK' then 'SK' when 'SIKKIM' then 'SK'
    when 'TN' then 'TN' when 'TAMILNADU' then 'TN'
    when 'TS' then 'TS' when 'TG' then 'TS' when 'TELANGANA' then 'TS'
    when 'TR' then 'TR' when 'TRIPURA' then 'TR'
    when 'UP' then 'UP' when 'UTTARPRADESH' then 'UP'
    when 'UK' then 'UK' when 'UA' then 'UK' when 'UTTARAKHAND' then 'UK' when 'UTTARANCHAL' then 'UK'
    when 'WB' then 'WB' when 'WESTBENGAL' then 'WB'
    else null
  end
$$;

revoke all on function private.india_state_code(text) from public;

create or replace function private.canonicalize_commerce_state()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  normalized text;
begin
  if tg_table_name = 'seller_applications' then
    normalized := private.india_state_code(coalesce(nullif(new.state_code, ''), new.registered_state));
    if normalized is null and coalesce(nullif(trim(new.state_code), ''), nullif(trim(new.registered_state), '')) is not null then
      raise exception 'Select a valid Indian state or union territory.' using errcode = '22023';
    end if;
    if normalized is not null then
      new.state_code := normalized;
      new.registered_state := normalized;
    end if;
  else
    if tg_table_name = 'storefronts' and nullif(trim(new.state_code), '') is null then
      return new;
    end if;
    normalized := private.india_state_code(new.state_code);
    if normalized is null then
      raise exception 'Select a valid Indian state or union territory.' using errcode = '22023';
    end if;
    new.state_code := normalized;
  end if;
  return new;
end;
$$;

revoke all on function private.canonicalize_commerce_state() from public;

update public.buyer_delivery_addresses
set state_code = private.india_state_code(state_code)
where private.india_state_code(state_code) is not null
  and state_code is distinct from private.india_state_code(state_code);

update public.storefronts
set state_code = private.india_state_code(state_code)
where nullif(trim(state_code), '') is not null
  and private.india_state_code(state_code) is not null
  and state_code is distinct from private.india_state_code(state_code);

update public.seller_applications
set state_code = private.india_state_code(coalesce(nullif(state_code, ''), registered_state)),
    registered_state = private.india_state_code(coalesce(nullif(state_code, ''), registered_state))
where private.india_state_code(coalesce(nullif(state_code, ''), registered_state)) is not null;

drop trigger if exists canonicalize_buyer_delivery_address_state on public.buyer_delivery_addresses;
create trigger canonicalize_buyer_delivery_address_state
before insert or update of state_code on public.buyer_delivery_addresses
for each row execute function private.canonicalize_commerce_state();

drop trigger if exists canonicalize_storefront_state on public.storefronts;
create trigger canonicalize_storefront_state
before insert or update of state_code on public.storefronts
for each row execute function private.canonicalize_commerce_state();

drop trigger if exists canonicalize_seller_application_state on public.seller_applications;
create trigger canonicalize_seller_application_state
before insert or update of state_code, registered_state on public.seller_applications
for each row execute function private.canonicalize_commerce_state();

alter table public.orders
  add column if not exists public_order_number text;

update public.orders
set public_order_number = 'S24-' || upper(substr(replace(id::text, '-', ''), 1, 16))
where public_order_number is null;

alter table public.orders
  alter column public_order_number set not null;

create unique index if not exists orders_public_order_number_key
  on public.orders (public_order_number);

create or replace function private.assign_public_order_number()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.public_order_number is null then
    new.public_order_number := 'S24-' || upper(substr(replace(new.id::text, '-', ''), 1, 16));
  end if;
  return new;
end;
$$;

revoke all on function private.assign_public_order_number() from public;

drop trigger if exists assign_public_order_number on public.orders;
create trigger assign_public_order_number
before insert on public.orders
for each row execute function private.assign_public_order_number();

comment on column public.orders.public_order_number is
  'Stable customer-facing order reference shared by buyer, seller, receipts, and chat. The UUID remains the internal key.';

-- The legacy checkout RPC can record a captured_test external payment. Keep that
-- path available only in explicit non-production test mode until a signed
-- provider webhook replaces it.
create or replace function private.guard_checkout_payment_mode()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  runtime_environment text;
  runtime_test_mode boolean;
begin
  select config.environment, config.test_mode_enabled
  into runtime_environment, runtime_test_mode
  from public.commerce_runtime_config config
  where config.singleton = true;

  if new.payment_method = 'external'
    and (coalesce(runtime_environment, 'production') = 'production' or not coalesce(runtime_test_mode, false)) then
    raise exception 'Online payment is unavailable until a verified payment provider is connected.'
      using errcode = '0A000';
  end if;
  return new;
end;
$$;

revoke all on function private.guard_checkout_payment_mode() from public;

drop trigger if exists guard_checkout_payment_mode on public.checkout_groups;
create trigger guard_checkout_payment_mode
before insert or update on public.checkout_groups
for each row execute function private.guard_checkout_payment_mode();
