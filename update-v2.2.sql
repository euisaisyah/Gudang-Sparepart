-- UPDATE V2.2: gudang & lokasi lain di master item
-- Jalankan SEKALI di Supabase > SQL Editor (aman dijalankan ulang)
alter table public.items add column if not exists gudang      text default 'Utama';
alter table public.items add column if not exists lokasi_lain text;
update public.items set gudang = 'Utama' where gudang is null;
