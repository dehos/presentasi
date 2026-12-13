-- Akses sales: admin dapat menghentikan akses masuk tiap sales.
-- Sudah diterapkan ke Supabase (migrasi "lp_akses_sales_blokir"). Disimpan di sini sebagai catatan dan untuk memulihkan database.

-- Daftar sales yang diblokir; kunci = nama huruf kecil tanpa spasi tepi.
create table if not exists public.lp_sales_blokir (
  nama text primary key check (nama = lower(btrim(nama)) and nama <> ''),
  diblokir_at timestamptz not null default now()
);
alter table public.lp_sales_blokir enable row level security;
drop policy if exists lp_sales_blokir_admin on public.lp_sales_blokir;
create policy lp_sales_blokir_admin on public.lp_sales_blokir
  for all to authenticated using (public.lp_is_admin()) with check (public.lp_is_admin());
revoke all on public.lp_sales_blokir from anon, public;
grant select, insert, delete on public.lp_sales_blokir to authenticated;

-- Semua fungsi lp_sales_*, canvas, dan notes memakai lp_sales_ok, jadi satu pemeriksaan ini menutup semua jalur masuk sales.
create or replace function public.lp_sales_ok(p_name text, p_pass text)
returns boolean
language sql
stable
set search_path to 'public'
as $$
  select coalesce(p_pass,'') = lower(regexp_replace(coalesce(p_name,''), '\s', '', 'g')) || '123'
     and not exists (select 1 from public.lp_sales_blokir b where b.nama = lower(btrim(coalesce(p_name,''))))
$$;

-- Status login untuk pesan di layar: hanya mengungkap "blokir" bila password benar.
create or replace function public.lp_sales_status(p_name text, p_pass text)
returns text
language plpgsql
security definer
set search_path to 'public'
as $$
begin
  if coalesce(p_pass,'') <> lower(regexp_replace(coalesce(trim(p_name),''), '\s', '', 'g')) || '123' then
    perform pg_sleep(0.5);
    return 'salah';
  end if;
  if exists (select 1 from public.lp_sales_blokir b where b.nama = lower(btrim(coalesce(p_name,'')))) then
    return 'blokir';
  end if;
  return 'ok';
end
$$;
revoke all on function public.lp_sales_status(text, text) from public;
grant execute on function public.lp_sales_status(text, text) to anon, authenticated;

-- Untuk membatalkan fitur ini (kembalikan lp_sales_ok ke versi semula, lalu hapus tabel dan fungsi status):
--   create or replace function public.lp_sales_ok(p_name text, p_pass text) returns boolean language sql immutable
--     set search_path to 'public' as $f$ select coalesce(p_pass,'') = lower(regexp_replace(coalesce(p_name,''), '\s', '', 'g')) || '123' $f$;
--   drop function public.lp_sales_status(text, text);
--   drop table public.lp_sales_blokir;
