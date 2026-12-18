-- ============================================================================
-- WROAKTYW — Schemat Supabase (PostgreSQL) dla systemu voucherów i kodów QR
-- Wersja: 1.0
-- Jak użyć: po utworzeniu projektu w Supabase wklej cały ten plik do
-- SQL Editor i kliknij "Run".
-- ============================================================================

create extension if not exists pgcrypto;

-- 1. Partnerzy (lokalne firmy we Wronkach)
create table if not exists public.partners (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  pin_code text check (pin_code is null or pin_code ~ '^[0-9]{4}$'),
  logo_url text,
  created_at timestamptz not null default now()
);

-- 2. Oferty voucherów w Katalogu korzyści
create table if not exists public.voucher_offers (
  id uuid primary key default gen_random_uuid(),
  partner_id uuid not null references public.partners(id) on delete cascade,
  title text not null,
  description text,
  cost_wrony integer not null check (cost_wrony > 0),
  expires_at timestamptz not null,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

-- 3. Pojedyncze kupony / tokeny QR
create table if not exists public.vouchers (
  id uuid primary key default gen_random_uuid(),
  offer_id uuid not null references public.voucher_offers(id) on delete cascade,
  token text not null unique,
  status text not null default 'available'
    check (status in ('available', 'assigned', 'used', 'expired')),
  user_id uuid references auth.users(id) on delete set null,
  assigned_at timestamptz,
  used_at timestamptz,
  created_at timestamptz not null default now()
);

create index if not exists idx_vouchers_offer_status on public.vouchers(offer_id, status);
create index if not exists idx_vouchers_token on public.vouchers(token);

-- ============================================================================
-- FUNKCJE RPC (logika po stronie serwera)
-- ============================================================================

-- A. Generowanie puli losowych tokenów QR (panel administratora)
create or replace function public.generate_voucher_batch(
  p_offer_id uuid,
  p_quantity integer
)
returns integer
language plpgsql
security definer
as $$
declare
  v_created integer := 0;
  v_token text;
begin
  if p_quantity is null or p_quantity < 1 or p_quantity > 500 then
    raise exception 'Liczba kodów musi być w zakresie 1-500.';
  end if;

  for i in 1..p_quantity loop
    v_token := upper(substr(replace(encode(gen_random_bytes(12), 'hex'), ' ', ''), 1, 16));
    insert into public.vouchers (offer_id, token, status)
    values (p_offer_id, v_token, 'available');
    v_created := v_created + 1;
  end loop;

  return v_created;
end;
$$;

-- B. Wydanie wolnego vouchera użytkownikowi (aplikacja mobilna)
create or replace function public.claim_voucher(
  p_offer_id uuid,
  p_user_id uuid
)
returns table(voucher_id uuid, token text, expires_at timestamptz)
language plpgsql
security definer
as $$
declare
  v_vid uuid;
  v_token text;
  v_exp timestamptz;
begin
  select o.expires_at into v_exp
  from public.voucher_offers o
  where o.id = p_offer_id and o.is_active = true;

  if not found or v_exp <= now() then
    raise exception 'Oferta jest nieaktywna lub wygasła.';
  end if;

  update public.vouchers
  set status = 'assigned',
      user_id = p_user_id,
      assigned_at = now()
  where id = (
    select id
    from public.vouchers
    where offer_id = p_offer_id and status = 'available'
    order by created_at asc
    limit 1
    for update skip locked
  )
  returning id, public.vouchers.token into v_vid, v_token;

  if v_vid is null then
    raise exception 'Brak wolnych kuponów w tej puli.';
  end if;

  return query select v_vid, v_token, v_exp;
end;
$$;

-- C. Podgląd vouchera po tokenie z kodu QR (strona kasa.wroaktyw.pl)
create or replace function public.get_voucher_by_token(p_token text)
returns jsonb
language plpgsql
security definer
as $$
declare
  v_row record;
begin
  select
    v.id,
    v.token,
    v.status,
    v.used_at,
    o.title as offer_title,
    o.description as offer_description,
    o.cost_wrony,
    o.expires_at,
    p.name as partner_name,
    (p.pin_code is not null) as pin_required
  into v_row
  from public.vouchers v
  join public.voucher_offers o on o.id = v.offer_id
  join public.partners p on p.id = o.partner_id
  where v.token = upper(trim(p_token));

  if not found then
    return jsonb_build_object('found', false, 'state', 'invalid');
  end if;

  if v_row.status = 'used' then
    return jsonb_build_object(
      'found', true,
      'state', 'used',
      'token', v_row.token,
      'offer_title', v_row.offer_title,
      'partner_name', v_row.partner_name,
      'used_at', v_row.used_at
    );
  end if;

  if v_row.status = 'expired' or v_row.expires_at <= now() then
    return jsonb_build_object(
      'found', true,
      'state', 'expired',
      'token', v_row.token,
      'offer_title', v_row.offer_title,
      'partner_name', v_row.partner_name,
      'expires_at', v_row.expires_at
    );
  end if;

  return jsonb_build_object(
    'found', true,
    'state', 'active',
    'token', v_row.token,
    'offer_title', v_row.offer_title,
    'offer_description', v_row.offer_description,
    'cost_wrony', v_row.cost_wrony,
    'partner_name', v_row.partner_name,
    'expires_at', v_row.expires_at,
    'pin_required', v_row.pin_required
  );
end;
$$;

-- D. Atomowa realizacja vouchera (kasa.wroaktyw.pl)
create or replace function public.redeem_voucher(
  p_token text,
  p_pin text default null
)
returns jsonb
language plpgsql
security definer
as $$
declare
  v_row record;
  v_used_at timestamptz;
begin
  select
    v.id,
    v.status,
    v.used_at,
    o.title as offer_title,
    o.expires_at,
    p.name as partner_name,
    p.pin_code
  into v_row
  from public.vouchers v
  join public.voucher_offers o on o.id = v.offer_id
  join public.partners p on p.id = o.partner_id
  where v.token = upper(trim(p_token))
  for update;

  if not found then
    return jsonb_build_object('ok', false, 'state', 'invalid', 'message', 'Nieprawidłowy kod vouchera.');
  end if;

  if v_row.status = 'used' then
    return jsonb_build_object('ok', false, 'state', 'used', 'used_at', v_row.used_at, 'message', 'Ten voucher został już zrealizowany.');
  end if;

  if v_row.status = 'expired' or v_row.expires_at <= now() then
    return jsonb_build_object('ok', false, 'state', 'expired', 'message', 'Termin ważności vouchera upłynął.');
  end if;

  if v_row.pin_code is not null and (p_pin is null or p_pin <> v_row.pin_code) then
    return jsonb_build_object('ok', false, 'state', 'bad_pin', 'message', 'Nieprawidłowy 4-cyfrowy PIN partnera.');
  end if;

  update public.vouchers
  set status = 'used',
      used_at = now()
  where id = v_row.id
    and status in ('available', 'assigned')
  returning used_at into v_used_at;

  return jsonb_build_object(
    'ok', true,
    'state', 'used',
    'used_at', v_used_at,
    'offer_title', v_row.offer_title,
    'partner_name', v_row.partner_name
  );
end;
$$;

-- RLS (włączone; dostęp przez funkcje RPC powyżej)
alter table public.partners enable row level security;
alter table public.voucher_offers enable row level security;
alter table public.vouchers enable row level security;
