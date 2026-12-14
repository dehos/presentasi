-- Tampilan publik (tanpa login): siapa saja bisa melihat slide dan presentasi, hanya baca.
-- Sudah diterapkan ke Supabase (migrasi "lp_deck_publik"). Disimpan di sini sebagai catatan dan untuk memulihkan database.
-- Hanya isi deck untuk slide sampul, sales, dan penutup. Canvasing (lp_canvas) dan catatan anonim (lp_notes) tidak ikut,
-- dan temuan internal admin (kunci "dismissed") dibuang.
create or replace function public.lp_deck_publik()
returns jsonb
language sql
stable
security definer
set search_path to 'public'
as $$
  select data - 'dismissed' from public.lp_deck where id = 'utama'
$$;
revoke all on function public.lp_deck_publik() from public;
grant execute on function public.lp_deck_publik() to anon, authenticated;

-- Untuk menutup tampilan publik (halaman publik akan menampilkan "belum bisa dimuat"):
--   revoke execute on function public.lp_deck_publik() from anon, authenticated;
-- Untuk menghapusnya sama sekali:
--   drop function public.lp_deck_publik();
