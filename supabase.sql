-- SETUP AWAL (project baru): jalankan file ini, lalu jalankan update-v2.sql

create table if not exists public.items (
  id          uuid primary key default gen_random_uuid(),
  kode        text not null unique,          -- contoh: B7-003, B01-001
  nama        text not null,
  spek        text,                          -- part no / spesifikasi
  kategori    text,
  lokasi      text not null,                 -- contoh: B7, B01, A0, C25
  qty         numeric default 0,
  satuan      text default 'PCS',
  catatan     text,
  kode_lama   text,                          -- riwayat kode kalau item dipindah
  updated_at  timestamptz default now(),
  updated_by  uuid default auth.uid()
);

create index if not exists items_lokasi_idx on public.items (lokasi);

-- Hanya user yang sudah login yang bisa baca & ubah data
alter table public.items enable row level security;

drop policy if exists "login boleh baca"  on public.items;
drop policy if exists "login boleh tambah" on public.items;
drop policy if exists "login boleh ubah"  on public.items;
drop policy if exists "login boleh hapus" on public.items;

create policy "login boleh baca"   on public.items for select to authenticated using (true);
create policy "login boleh tambah" on public.items for insert to authenticated with check (true);
create policy "login boleh ubah"   on public.items for update to authenticated using (true) with check (true);
create policy "login boleh hapus"  on public.items for delete to authenticated using (true);

-- Supaya perubahan langsung muncul di layar user lain (realtime)
do $$ begin alter publication supabase_realtime add table public.items; exception when duplicate_object then null; end $$;
