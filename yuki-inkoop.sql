-- Inkoopfacturen doorsturen naar Yuki: per inkoopfactuur (zelfde id) bijhouden of hij verstuurd is.
-- Staat los van "inkoopfacturen", zodat opslaan in de app dit nooit kan overschrijven (en niets dubbel gaat).
create table if not exists public.inkoop_yuki (
  id text primary key,                 -- = inkoopfacturen.id
  hash text,                           -- sha256 van het bestand: zelfde pdf niet twee keer
  verstuurd_op timestamptz,
  bezig_tot timestamptz,
  pogingen int not null default 0,
  fout text,
  created_at timestamptz not null default now()
);
create index if not exists inkoop_yuki_hash on public.inkoop_yuki(hash);
alter table public.inkoop_yuki enable row level security;
drop policy if exists "inkoop_yuki lezen" on public.inkoop_yuki;
create policy "inkoop_yuki lezen" on public.inkoop_yuki for select to authenticated using (public.is_beheer());
-- schrijven doet alleen de server (service-sleutel)
