-- RANCANGAN database RecyTrack untuk Supabase. Belum dijalankan di project mana pun.
-- Penjelasan dan keputusan yang masih terbuka ada di README.md di folder ini.

-- ---------------------------------------------------------------- Tipe data
create type public.user_role as enum ('resident', 'officer', 'admin');
create type public.pickup_status as enum ('pending', 'done', 'problem');
create type public.payment_method as enum ('qris', 'transfer', 'cash');
create type public.payment_status as enum ('pending', 'paid', 'cancelled');

-- -------------------------------------------------------------------- Tabel
create table public.profiles (
  id uuid primary key references auth.users on delete cascade,
  role public.user_role not null default 'resident',
  full_name text not null default '' check (length(full_name) <= 100),
  title text check (length(title) <= 100),
  officer_code text unique,
  created_at timestamptz not null default now()
);

create table public.areas (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  pickup_start time not null,
  pickup_end time not null,
  weekly_fee integer not null check (weekly_fee >= 0),
  check (pickup_end > pickup_start)
);

create table public.houses (
  id uuid primary key default gen_random_uuid(),
  resident_id uuid not null unique references public.profiles,
  area_id uuid references public.areas,
  address text not null check (length(trim(address)) between 1 and 300),
  landmark text not null default '' check (length(landmark) <= 300),
  latitude double precision not null check (latitude between -90 and 90),
  longitude double precision not null check (longitude between -180 and 180),
  route_order integer,
  verified_at timestamptz,
  verified_by uuid references public.profiles,
  created_at timestamptz not null default now(),
  check (verified_at is null or area_id is not null)
);

create table public.schedules (
  area_id uuid not null references public.areas on delete cascade,
  weekday smallint not null check (weekday between 1 and 7), -- 1 = Senin
  officer_id uuid not null references public.profiles,
  primary key (area_id, weekday)
);

create table public.pickups (
  id uuid primary key default gen_random_uuid(),
  house_id uuid not null references public.houses,
  officer_id uuid not null references public.profiles,
  service_date date not null,
  status public.pickup_status not null default 'pending',
  problem text check (length(problem) <= 200),
  photo_path text,
  handled_at timestamptz,
  unique (house_id, service_date),
  check (
    case status
      when 'pending' then problem is null and photo_path is null
      when 'done' then problem is null and photo_path is not null
      when 'problem' then problem is not null and photo_path is null
    end
  ),
  check (photo_path is null or starts_with(photo_path, id::text || '/'))
);

create table public.payments (
  id uuid primary key default gen_random_uuid(),
  house_id uuid not null references public.houses,
  method public.payment_method not null,
  status public.payment_status not null default 'pending',
  amount integer not null check (amount >= 0),
  confirmed_by uuid references public.profiles,
  finished_at timestamptz,
  created_at timestamptz not null default now()
);
create unique index one_pending_payment_per_house
  on public.payments (house_id) where status = 'pending';

-- Status iuran dibaca dari pembayarannya:
-- tanpa payment_id = belum bayar, pending = menunggu, paid = lunas.
create table public.bills (
  id uuid primary key default gen_random_uuid(),
  house_id uuid not null references public.houses,
  week_start date not null check (extract(isodow from week_start) = 1),
  due_date date generated always as (week_start + 6) stored,
  amount integer not null check (amount >= 0),
  payment_id uuid references public.payments,
  reminded_at timestamptz,
  unique (house_id, week_start)
);

create table public.messages (
  id uuid primary key default gen_random_uuid(),
  resident_id uuid not null references public.profiles, -- satu percakapan per warga
  sender_id uuid not null default auth.uid() references public.profiles,
  body text not null check (length(trim(body)) between 1 and 2000),
  read_at timestamptz,
  created_at timestamptz not null default now()
);

create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  recipient_id uuid not null references public.profiles on delete cascade,
  kind text not null,
  title text not null,
  body text not null,
  target_id uuid, -- rumah, iuran, atau warga yang dibuka saat diketuk
  read_at timestamptz,
  created_at timestamptz not null default now()
);

create table public.notification_settings (
  profile_id uuid not null references public.profiles on delete cascade,
  kind text not null,
  enabled boolean not null,
  primary key (profile_id, kind)
);

create index on public.houses (area_id);
create index on public.schedules (officer_id);
create index on public.pickups (officer_id, service_date);
create index on public.payments (house_id);
create index on public.bills (payment_id);
create index on public.messages (resident_id, created_at);
create index on public.notifications (recipient_id, created_at desc);

-- ------------------------------------------------------------ Fungsi bantuan
-- Skema private tidak dibuka lewat API.
create schema private;

create function private.today() returns date
language sql stable set search_path = ''
as $$ select (now() at time zone 'Asia/Jakarta')::date $$;

create function private.has_role(wanted public.user_role) returns boolean
language sql stable security definer set search_path = ''
as $$
  select exists (
    select 1 from public.profiles
    where id = (select auth.uid()) and role = wanted
  )
$$;

-- Rumah milik saya.
create function private.my_house_id() returns uuid
language sql stable security definer set search_path = ''
as $$ select id from public.houses where resident_id = (select auth.uid()) $$;

-- Rumah yang harus saya angkut hari ini.
create function private.my_stops_today() returns setof uuid
language sql stable security definer set search_path = ''
as $$
  select house_id from public.pickups
  where officer_id = (select auth.uid())
    and service_date = private.today()
    and private.has_role('officer')
$$;

-- Orang selain diri sendiri yang namanya boleh saya lihat:
-- petugas melihat warga di rute hari ini, warga melihat petugas wilayahnya.
create function private.visible_profile_ids() returns setof uuid
language sql stable security definer set search_path = ''
as $$
  select resident_id from public.houses
  where id in (select private.my_stops_today())
  union
  select s.officer_id
  from public.schedules s join public.houses h on h.area_id = s.area_id
  where h.resident_id = (select auth.uid()) and h.verified_at is not null
$$;

-- ------------------------------------------------------------------ Trigger
-- Semua akun baru selalu menjadi warga. Peran tidak pernah diambil dari aplikasi.
create function private.create_profile() returns trigger
language plpgsql security definer set search_path = ''
as $$
begin
  insert into public.profiles (id, full_name)
  values (new.id, left(coalesce(new.raw_user_meta_data ->> 'full_name', ''), 100));
  return new;
end $$;
create trigger create_profile after insert on auth.users
  for each row execute function private.create_profile();

-- Pindah titik atau alamat berarti harus diverifikasi ulang.
create function private.reset_verification() returns trigger
language plpgsql set search_path = ''
as $$
begin
  if (new.address, new.latitude, new.longitude)
     is distinct from (old.address, old.latitude, old.longitude) then
    new.verified_at := null;
    new.verified_by := null;
  end if;
  return new;
end $$;
create trigger reset_verification before update on public.houses
  for each row execute function private.reset_verification();

create function private.stamp_pickup() returns trigger
language plpgsql set search_path = ''
as $$
begin
  new.handled_at := case when new.status = 'pending' then null else now() end;
  return new;
end $$;
create trigger stamp_pickup before update on public.pickups
  for each row execute function private.stamp_pickup();

-- ------------------------------------------------------- Tindakan admin/warga
create function public.verify_house(
  p_house_id uuid, p_area_id uuid, p_route_order integer default null
) returns void
language plpgsql security definer set search_path = ''
as $$
begin
  if not private.has_role('admin') then
    raise exception 'Hanya admin' using errcode = '42501';
  end if;
  update public.houses
  set area_id = p_area_id, route_order = p_route_order,
      verified_at = now(), verified_by = (select auth.uid())
  where id = p_house_id;
  if not found then raise exception 'Rumah tidak ditemukan'; end if;
end $$;

create function public.remind_bill(p_bill_id uuid) returns void
language plpgsql security definer set search_path = ''
as $$
declare v_resident uuid; v_amount integer;
begin
  if not private.has_role('admin') then
    raise exception 'Hanya admin' using errcode = '42501';
  end if;
  update public.bills b set reminded_at = now()
  from public.houses h
  where b.id = p_bill_id and h.id = b.house_id and b.payment_id is null
  returning h.resident_id, b.amount into v_resident, v_amount;
  if not found then raise exception 'Iuran tidak ada atau sudah dibayar'; end if;
  insert into public.notifications (recipient_id, kind, title, body, target_id)
  values (v_resident, 'billing', 'Iuran belum dibayar',
          'Iuran minggu ini Rp' || v_amount || '.', p_bill_id);
end $$;

-- Membuat pembayaran untuk iuran terlama yang belum dibayar, lalu minggu berikutnya.
-- Nominal dihitung di sini, tidak pernah dikirim dari aplikasi.
create function public.create_payment(
  p_house_id uuid, p_weeks integer, p_method public.payment_method
) returns uuid
language plpgsql security definer set search_path = ''
as $$
declare v_payment uuid; v_fee integer; v_week date;
begin
  if p_weeks is null or p_weeks not between 1 and 52 then
    raise exception 'Jumlah minggu tidak valid';
  end if;
  select a.weekly_fee into v_fee
  from public.houses h join public.areas a on a.id = h.area_id
  where h.id = p_house_id and h.verified_at is not null
  for update of h; -- dua permintaan bersamaan harus antre
  if not found then raise exception 'Rumah belum diverifikasi'; end if;

  insert into public.payments (house_id, method, amount)
  values (p_house_id, p_method, 0) returning id into v_payment;

  v_week := date_trunc('week', private.today())::date;
  while (select count(*) from public.bills
         where house_id = p_house_id and payment_id is null) < p_weeks loop
    insert into public.bills (house_id, week_start, amount)
    values (p_house_id, v_week, v_fee)
    on conflict (house_id, week_start) do nothing;
    v_week := v_week + 7;
  end loop;

  update public.bills set payment_id = v_payment
  where id in (
    select id from public.bills
    where house_id = p_house_id and payment_id is null
    order by week_start limit p_weeks
  );
  update public.payments
  set amount = (select sum(amount) from public.bills where payment_id = v_payment)
  where id = v_payment;
  return v_payment;
end $$;

-- Dipanggil server setelah penyedia pembayaran memberi hasil.
create function public.finish_payment(p_payment_id uuid, p_paid boolean) returns void
language plpgsql security definer set search_path = ''
as $$
begin
  update public.payments
  set status = (case when p_paid then 'paid' else 'cancelled' end)::public.payment_status,
      finished_at = now(), confirmed_by = (select auth.uid())
  where id = p_payment_id and status = 'pending';
  if not found then raise exception 'Pembayaran tidak ada atau sudah selesai'; end if;
  if not p_paid then
    update public.bills set payment_id = null where payment_id = p_payment_id;
  end if;
end $$;

create function public.request_cash_payment(p_weeks integer) returns uuid
language sql security definer set search_path = ''
as $$ select public.create_payment(private.my_house_id(), p_weeks, 'cash') $$;

create function public.finish_cash_payment(p_payment_id uuid, p_paid boolean) returns void
language plpgsql security definer set search_path = ''
as $$
begin
  if not private.has_role('admin') then
    raise exception 'Hanya admin' using errcode = '42501';
  end if;
  if not exists (
    select 1 from public.payments where id = p_payment_id and method = 'cash'
  ) then raise exception 'Bukan pembayaran tunai'; end if;
  perform public.finish_payment(p_payment_id, p_paid);
end $$;

-- ------------------------------------------------------------- Tugas terjadwal
create function public.create_daily_pickups(p_day date) returns void
language sql security definer set search_path = ''
as $$
  insert into public.pickups (house_id, officer_id, service_date)
  select h.id, s.officer_id, p_day
  from public.houses h join public.schedules s on s.area_id = h.area_id
  where h.verified_at is not null and s.weekday = extract(isodow from p_day)
  on conflict (house_id, service_date) do nothing
$$;

create function public.create_weekly_bills(p_day date) returns void
language sql security definer set search_path = ''
as $$
  insert into public.bills (house_id, week_start, amount)
  select h.id, date_trunc('week', p_day)::date, a.weekly_fee
  from public.houses h join public.areas a on a.id = h.area_id
  where h.verified_at is not null
  on conflict (house_id, week_start) do nothing
$$;

-- ---------------------------------------------------------------- Hak operasi
-- Cabut semua hak bawaan Supabase, lalu buka seperlunya.
revoke all on all tables in schema public from anon, authenticated;
revoke all on all functions in schema public from public, anon, authenticated;
revoke all on all functions in schema private from public;

grant usage on schema private to authenticated;
grant execute on all functions in schema private to authenticated;
grant all on all tables in schema public to service_role;
grant execute on all functions in schema public to service_role;

grant select on all tables in schema public to authenticated;
grant update (full_name, title) on public.profiles to authenticated;
grant insert (resident_id, address, landmark, latitude, longitude),
      update (address, landmark, latitude, longitude)
  on public.houses to authenticated;
grant insert, update, delete on public.areas, public.schedules to authenticated;
grant update (status, problem, photo_path) on public.pickups to authenticated;
grant insert (resident_id, body), update (read_at) on public.messages to authenticated;
grant update (read_at) on public.notifications to authenticated;
grant insert, update on public.notification_settings to authenticated;
grant execute on function
  public.verify_house, public.remind_bill,
  public.request_cash_payment, public.finish_cash_payment
  to authenticated;

-- ----------------------------------------------------------- Hak per baris (RLS)
alter table public.profiles enable row level security;
alter table public.areas enable row level security;
alter table public.houses enable row level security;
alter table public.schedules enable row level security;
alter table public.pickups enable row level security;
alter table public.payments enable row level security;
alter table public.bills enable row level security;
alter table public.messages enable row level security;
alter table public.notifications enable row level security;
alter table public.notification_settings enable row level security;

create policy "baca profil" on public.profiles for select to authenticated using (
  id = (select auth.uid())
  or (select private.has_role('admin'))
  or id in (select private.visible_profile_ids())
);
create policy "ubah profil sendiri" on public.profiles for update to authenticated
  using (id = (select auth.uid())) with check (id = (select auth.uid()));

create policy "baca wilayah" on public.areas for select to authenticated using (true);
create policy "admin tambah wilayah" on public.areas for insert to authenticated
  with check ((select private.has_role('admin')));
create policy "admin ubah wilayah" on public.areas for update to authenticated
  using ((select private.has_role('admin')));
create policy "admin hapus wilayah" on public.areas for delete to authenticated
  using ((select private.has_role('admin')));

create policy "baca jadwal" on public.schedules for select to authenticated using (true);
create policy "admin tambah jadwal" on public.schedules for insert to authenticated
  with check ((select private.has_role('admin')));
create policy "admin ubah jadwal" on public.schedules for update to authenticated
  using ((select private.has_role('admin')));
create policy "admin hapus jadwal" on public.schedules for delete to authenticated
  using ((select private.has_role('admin')));

create policy "baca rumah" on public.houses for select to authenticated using (
  resident_id = (select auth.uid())
  or (select private.has_role('admin'))
  or id in (select private.my_stops_today())
);
create policy "warga daftar rumah" on public.houses for insert to authenticated
  with check (
    resident_id = (select auth.uid()) and (select private.has_role('resident'))
  );
create policy "warga ubah rumah" on public.houses for update to authenticated
  using (resident_id = (select auth.uid()))
  with check (resident_id = (select auth.uid()));

create policy "baca pengangkutan" on public.pickups for select to authenticated using (
  house_id = (select private.my_house_id())
  or (select private.has_role('admin'))
  or (officer_id = (select auth.uid()) and (select private.has_role('officer')))
);
create policy "petugas isi hasil hari ini" on public.pickups for update to authenticated
  using (
    officer_id = (select auth.uid())
    and service_date = (select private.today())
    and (select private.has_role('officer'))
  );

create policy "baca iuran" on public.bills for select to authenticated using (
  house_id = (select private.my_house_id()) or (select private.has_role('admin'))
);
create policy "baca pembayaran" on public.payments for select to authenticated using (
  house_id = (select private.my_house_id()) or (select private.has_role('admin'))
);

create policy "baca pesan" on public.messages for select to authenticated using (
  resident_id = (select auth.uid()) or (select private.has_role('admin'))
);
create policy "kirim pesan" on public.messages for insert to authenticated with check (
  sender_id = (select auth.uid())
  and (
    (resident_id = (select auth.uid()) and (select private.has_role('resident')))
    or (
      (select private.has_role('admin'))
      and exists (
        select 1 from public.profiles p
        where p.id = resident_id and p.role = 'resident'
      )
    )
  )
);
create policy "penerima tandai dibaca" on public.messages for update to authenticated
  using (
    (resident_id = (select auth.uid()) and sender_id <> (select auth.uid()))
    or ((select private.has_role('admin')) and sender_id = resident_id)
  );

create policy "baca notifikasi" on public.notifications for select to authenticated
  using (recipient_id = (select auth.uid()));
create policy "tandai notifikasi" on public.notifications for update to authenticated
  using (recipient_id = (select auth.uid()));

create policy "baca pengaturan" on public.notification_settings for select to authenticated
  using (profile_id = (select auth.uid()));
create policy "tambah pengaturan" on public.notification_settings for insert to authenticated
  with check (profile_id = (select auth.uid()));
create policy "ubah pengaturan" on public.notification_settings for update to authenticated
  using (profile_id = (select auth.uid()));

-- ---------------------------------------------------------------- Foto bukti
-- Bucket privat. Nama berkas: <id pengangkutan>/<nama>.jpg, maksimal 5 MB.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('pickup-proofs', 'pickup-proofs', false, 5242880, array['image/jpeg']);

create policy "petugas unggah bukti hari ini" on storage.objects for insert to authenticated
  with check (
    bucket_id = 'pickup-proofs'
    and exists (
      select 1 from public.pickups p
      where p.id::text = (storage.foldername(objects.name))[1]
        and p.officer_id = (select auth.uid())
        and p.service_date = (select private.today())
        and (select private.has_role('officer'))
    )
  );
-- Aturan baca tabel pickups ikut berlaku di sini.
create policy "baca bukti" on storage.objects for select to authenticated using (
  bucket_id = 'pickup-proofs'
  and exists (select 1 from public.pickups p where p.photo_path = objects.name)
);
