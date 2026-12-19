-- Rencana Sales (chat di slide Rencana, proyek dehos/slide). Sudah diterapkan ke Supabase lewat migrasi lp_rencana_sales.
create table if not exists public.lp_rencana (
  id uuid primary key default gen_random_uuid(),
  sales text not null check (char_length(btrim(sales)) between 1 and 120),
  teks text not null check (char_length(btrim(teks)) between 1 and 400),
  created_at timestamptz not null default now()
);
create index if not exists lp_rencana_created_idx on public.lp_rencana (created_at desc);
alter table public.lp_rencana enable row level security;
drop policy if exists lp_rencana_admin on public.lp_rencana;
create policy lp_rencana_admin on public.lp_rencana for all to authenticated using (public.lp_is_admin()) with check (public.lp_is_admin());
revoke all on public.lp_rencana from anon, public;
grant select, delete on public.lp_rencana to authenticated;

create or replace function public.lp_rencana_publik() returns jsonb language sql stable security definer set search_path = '' as $$
  select coalesce(jsonb_agg(jsonb_build_object('id', x.id, 'sales', x.sales, 'teks', x.teks, 'at', x.created_at) order by x.created_at), '[]'::jsonb)
  from (select id, sales, teks, created_at from public.lp_rencana order by created_at desc limit 200) x
$$;

create or replace function public.lp_rencana_add(p_name text, p_pass text, p_teks text) returns jsonb language plpgsql security definer set search_path = 'public' as $$
declare nm text; t text; r_id uuid;
begin
  select s->>'name' into nm from public.lp_deck d, jsonb_array_elements(d.data->'sales') s
    where d.id = 'utama' and lower(trim(s->>'name')) = lower(trim(coalesce(p_name,''))) limit 1;
  if nm is null or not public.lp_sales_ok(trim(p_name), p_pass) then
    perform pg_sleep(0.5);
    return jsonb_build_object('ok', false, 'alasan', 'login');
  end if;
  t := btrim(coalesce(p_teks,''));
  if char_length(t) = 0 then return jsonb_build_object('ok', false, 'alasan', 'kosong'); end if;
  if char_length(t) > 400 then return jsonb_build_object('ok', false, 'alasan', 'panjang'); end if;
  if (select count(*) from public.lp_rencana where lower(sales) = lower(nm) and created_at > now() - interval '1 hour') >= 30 then
    return jsonb_build_object('ok', false, 'alasan', 'sering');
  end if;
  insert into public.lp_rencana(sales, teks) values (nm, t) returning id into r_id;
  return jsonb_build_object('ok', true, 'id', r_id);
end $$;

create or replace function public.lp_rencana_delete(p_name text, p_pass text, p_id uuid) returns boolean language plpgsql security definer set search_path = 'public' as $$
begin
  if not public.lp_sales_ok(trim(coalesce(p_name,'')), p_pass) then perform pg_sleep(0.5); return false; end if;
  delete from public.lp_rencana where id = p_id and lower(sales) = lower(trim(p_name));
  return found;
end $$;

revoke all on function public.lp_rencana_publik() from public;
revoke all on function public.lp_rencana_add(text,text,text) from public;
revoke all on function public.lp_rencana_delete(text,text,uuid) from public;
grant execute on function public.lp_rencana_publik() to anon, authenticated;
grant execute on function public.lp_rencana_add(text,text,text) to anon, authenticated;
grant execute on function public.lp_rencana_delete(text,text,uuid) to anon, authenticated;

-- v1.38: satu pesan per sales (migrasi lp_rencana_satu_pesan)
create unique index if not exists lp_rencana_satu_per_sales on public.lp_rencana (lower(btrim(sales)));
-- lp_rencana_add diganti: sebelum insert, jika sales itu sudah punya pesan -> {ok:false, alasan:'sudah'}
-- (insert dibungkus exception when unique_violation -> 'sudah'; batas 30 pesan/jam dihapus karena tidak lagi relevan)
-- Definisi terbaru: lihat pg_get_functiondef('public.lp_rencana_add(text,text,text)'::regprocedure).

-- v1.39: admin menulis/mengubah pesan Toni (migrasi lp_rencana_admin_toni)
-- public.lp_rencana_toni_simpan(p_teks text) returns jsonb: wajib lp_is_admin(); sales bernama 'Toni' di deck;
-- update pesan yang ada (posisi tetap) atau insert; alasan: izin | tidak_ada | kosong | panjang. Execute hanya untuk authenticated.
-- Definisi: pg_get_functiondef('public.lp_rencana_toni_simpan(text)'::regprocedure).

-- v1.44: batas pesan 100 huruf (migrasi lp_rencana_batas_100) agar 14 sales muat di separuh slide.
-- lp_rencana_add dan lp_rencana_toni_simpan: char_length(t) > 100 -> alasan 'panjang'. Constraint tabel tetap 400 (pesan lama utuh).
