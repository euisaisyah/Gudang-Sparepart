-- UPDATE V2: jalankan SEKALI di Supabase > SQL Editor (aman dijalankan ulang)
-- Menambah saldo awal di master item + tabel transaksi & stock opname

-- 1) Master item: kolom saldo awal, lokasi boleh kosong
alter table public.items add column if not exists saldo_awal_qty   numeric default 0;
alter table public.items add column if not exists saldo_awal_price numeric default 0;
alter table public.items add column if not exists jurnal_awal      text;
alter table public.items add column if not exists satuan           text default 'PCS';
alter table public.items add column if not exists kode_lama        text;
alter table public.items add column if not exists gudang           text default 'Utama';
alter table public.items add column if not exists lokasi_lain      text;
alter table public.items alter column lokasi drop not null;
update public.items set kategori = 'Sparepart' where kategori is null or kategori not in ('Sparepart','ATK');

-- 2) Transaksi barang masuk (IN) & keluar (OUT)
create table if not exists public.transaksi (
  id          uuid primary key default gen_random_uuid(),
  jenis       text not null check (jenis in ('IN','OUT')),
  no_bukti    text,
  tanggal     date not null,
  supplier    text,          -- untuk IN
  kepada      text,          -- untuk OUT
  kode        text not null,
  nama        text,
  qty         numeric not null default 0,
  price       numeric default 0,
  total       numeric default 0,
  kategori    text,
  jurnal      text,          -- untuk IN
  keterangan  text,          -- untuk OUT
  created_at  timestamptz default now(),
  created_by  uuid default auth.uid()
);
create index if not exists transaksi_kode_idx    on public.transaksi (kode);
create index if not exists transaksi_tanggal_idx on public.transaksi (tanggal);

-- 3) Hasil stock opname
create table if not exists public.stock_opname (
  id          uuid primary key default gen_random_uuid(),
  batch       text,
  tanggal     date not null,
  kode        text not null,
  nama        text,
  qty         numeric not null default 0,
  created_at  timestamptz default now(),
  created_by  uuid default auth.uid()
);
create index if not exists so_kode_idx on public.stock_opname (kode);

-- 4) Akses: hanya user login
alter table public.transaksi    enable row level security;
alter table public.stock_opname enable row level security;
do $$
declare t text;
begin
  foreach t in array array['transaksi','stock_opname'] loop
    execute format('drop policy if exists "login boleh semua" on public.%I', t);
    execute format('create policy "login boleh semua" on public.%I for all to authenticated using (true) with check (true)', t);
  end loop;
end $$;

-- 5) Realtime
do $$
begin
  begin alter publication supabase_realtime add table public.transaksi;    exception when duplicate_object then null; end;
  begin alter publication supabase_realtime add table public.stock_opname; exception when duplicate_object then null; end;
end $$;
