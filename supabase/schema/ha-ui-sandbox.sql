-- Apply only in the approved sandbox backend. No public order or asset access.
begin;
create table public.ha_ui_sandbox_orders (
  checkout_session_id text primary key check (left(checkout_session_id, 8) = 'cs_test_'),
  payment_intent_id text not null unique,
  buyer_email text not null check (buyer_email = lower(trim(buyer_email))),
  amount_total integer not null check (amount_total = 999),
  currency text not null check (currency = 'gbp'),
  created_at timestamptz not null default now(),
  revoked_at timestamptz
);
create index ha_ui_sandbox_orders_email_idx on public.ha_ui_sandbox_orders(buyer_email);
alter table public.ha_ui_sandbox_orders enable row level security;
revoke all on table public.ha_ui_sandbox_orders from public, anon, authenticated;
grant select, insert, update on table public.ha_ui_sandbox_orders to service_role;
insert into storage.buckets (id, name, public, allowed_mime_types)
values ('ha-ui-starter-private', 'ha-ui-starter-private', false, array['application/zip','application/x-zip-compressed','application/octet-stream']);
commit;
