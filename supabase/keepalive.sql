-- Supabase ücretsiz planı, 7 gün boyunca veritabanı etkinliği olmayan projeyi
-- duraklatır. `.github/workflows/supabase-keepalive.yml` her gün bu fonksiyonu
-- çağırarak tek satırlık bir tabloya yazar; böylece gerçek bir veritabanı
-- işlemi oluşur ve proje uyumaz.
--
-- Supabase SQL Editor'da bir kez çalıştırılması yeterlidir; tekrar
-- çalıştırmak güvenlidir.

create table if not exists public.keepalive (
  id smallint primary key default 1 check (id = 1),
  son_ping timestamptz not null default now(),
  sayac bigint not null default 0
);

alter table public.keepalive enable row level security;
revoke all on table public.keepalive from anon, authenticated;

create or replace function public.keepalive()
returns timestamptz
language sql
security definer
set search_path = ''
as $$
  insert into public.keepalive (id, son_ping, sayac)
  values (1, now(), 1)
  on conflict (id) do update
    set son_ping = excluded.son_ping,
        sayac = public.keepalive.sayac + 1
  returning son_ping;
$$;

revoke all on function public.keepalive() from public;
grant execute on function public.keepalive() to anon, authenticated;
