-- Uji hak akses. Jalankan di SQL Editor setelah rancangan.sql.
-- Skrip ini SENGAJA berakhir dengan error agar semua data uji dibatalkan.
-- Hasil yang benar: "HASIL UJI: 38 lolos, 0 gagal".
do $uji$
declare
  a uuid := gen_random_uuid(); -- warga
  b uuid := gen_random_uuid(); -- warga lain
  o uuid := gen_random_uuid(); -- petugas
  p uuid := gen_random_uuid(); -- petugas lain
  m uuid := gen_random_uuid(); -- admin
  area uuid := gen_random_uuid();
  hari date := (now() at time zone 'Asia/Jakarta')::date;
  ha uuid; hb uuid; pk uuid; pay uuid;
  uji record; n bigint; hasil text; lolos int := 0; gagal text[] := '{}';
begin
  insert into auth.users (id, raw_user_meta_data)
  select x, '{"full_name":"Uji","role":"admin"}'::jsonb from unnest(array[a, b, o, p, m]) x;
  update public.profiles set role = 'officer' where id in (o, p);
  update public.profiles set role = 'admin' where id = m;
  insert into public.areas values (area, 'Wilayah uji ' || area, '07:00', '09:00', 10000);
  insert into public.houses (resident_id, area_id, address, latitude, longitude, verified_at)
  values (a, area, 'Uji A', -6, 106, now()) returning id into ha;
  insert into public.houses (resident_id, area_id, address, latitude, longitude, verified_at)
  values (b, area, 'Uji B', -6, 106, now()) returning id into hb;
  insert into public.schedules values (area, extract(isodow from hari), o);
  perform public.create_daily_pickups(hari);
  perform public.create_weekly_bills(hari);
  select id into pk from public.pickups where house_id = ha;
  pay := public.create_payment(hb, 1, 'cash');
  insert into public.messages (resident_id, sender_id, body) values (a, m, 'Uji');

  for uji in
    select * from (values
      -- nama, akun, peran database, perintah, jumlah baris atau 'tolak'
      ('metadata tidak memberi peran', a, 'authenticated', format('select 1 from public.profiles where id = %L and role = ''resident''', a), '1'),
      ('tanpa login: rumah', null, 'anon', 'select 1 from public.houses', 'tolak'),
      ('tanpa login: profil', null, 'anon', 'select 1 from public.profiles', 'tolak'),
      ('tanpa login: fungsi', null, 'anon', 'select public.request_cash_payment(1)', 'tolak'),
      ('warga: rumah sendiri', a, 'authenticated', 'select 1 from public.houses', '1'),
      ('warga: diri dan petugas', a, 'authenticated', 'select 1 from public.profiles', '2'),
      ('warga: iuran sendiri', a, 'authenticated', 'select 1 from public.bills', '1'),
      ('warga: bayaran tetangga', a, 'authenticated', 'select 1 from public.payments', '0'),
      ('warga: pengangkutan sendiri', a, 'authenticated', 'select 1 from public.pickups', '1'),
      ('warga lain: pesan', b, 'authenticated', 'select 1 from public.messages', '0'),
      ('warga: jadi admin', a, 'authenticated', 'update public.profiles set role = ''admin''', 'tolak'),
      ('warga: isi verified_at', a, 'authenticated', 'update public.houses set verified_at = now()', 'tolak'),
      ('warga: verifikasi rumah', a, 'authenticated', format('select public.verify_house(%L, %L)', ha, area), 'tolak'),
      ('warga: jalankan tugas server', a, 'authenticated', format('select public.create_daily_pickups(%L)', hari), 'tolak'),
      ('warga: buat pembayaran QRIS', a, 'authenticated', format('select public.create_payment(%L, 1, ''qris'')', ha), 'tolak'),
      ('warga: isi tabel pembayaran', a, 'authenticated', format('insert into public.payments (house_id, method, amount) values (%L, ''cash'', 0)', ha), 'tolak'),
      ('warga: konfirmasi tunai', b, 'authenticated', format('select public.finish_cash_payment(%L, true)', pay), 'tolak'),
      ('warga: selesaikan bayaran', b, 'authenticated', format('select public.finish_payment(%L, true)', pay), 'tolak'),
      ('warga: tulis atas nama orang lain', a, 'authenticated', format('insert into public.messages (resident_id, body) values (%L, ''x'')', b), 'tolak'),
      ('warga: kirim pesan', a, 'authenticated', format('insert into public.messages (resident_id, body) values (%L, ''x'')', a), '1'),
      ('warga: ubah isi pesan', a, 'authenticated', 'update public.messages set body = ''x''', 'tolak'),
      ('warga: ubah wilayah', a, 'authenticated', 'update public.areas set weekly_fee = 0', '0'),
      ('warga: unggah foto', a, 'authenticated', format('insert into storage.objects (bucket_id, name) values (''pickup-proofs'', %L)', pk || '/a.jpg'), 'tolak'),
      ('petugas: rute hari ini', o, 'authenticated', 'select 1 from public.houses', '2'),
      ('petugas lain: rute', p, 'authenticated', 'select 1 from public.houses', '0'),
      ('petugas: iuran', o, 'authenticated', 'select 1 from public.bills', '0'),
      ('petugas: pesan', o, 'authenticated', 'select 1 from public.messages', '0'),
      ('petugas: selesai tanpa foto', o, 'authenticated', format('update public.pickups set status = ''done'' where id = %L', pk), 'tolak'),
      ('petugas lain: unggah foto', p, 'authenticated', format('insert into storage.objects (bucket_id, name) values (''pickup-proofs'', %L)', pk || '/a.jpg'), 'tolak'),
      ('petugas: unggah foto', o, 'authenticated', format('insert into storage.objects (bucket_id, name) values (''pickup-proofs'', %L)', pk || '/a.jpg'), '1'),
      ('petugas lain: tandai selesai', p, 'authenticated', format('update public.pickups set status = ''done'', photo_path = %L where id = %L', pk || '/a.jpg', pk), '0'),
      ('petugas: tandai selesai', o, 'authenticated', format('update public.pickups set status = ''done'', photo_path = %L where id = %L', pk || '/a.jpg', pk), '1'),
      ('warga: lihat foto sendiri', a, 'authenticated', 'select 1 from storage.objects', '1'),
      ('warga lain: lihat foto', b, 'authenticated', 'select 1 from storage.objects', '0'),
      ('admin: semua rumah uji', m, 'authenticated', format('select 1 from public.houses where area_id = %L', area), '2'),
      ('admin: verifikasi', m, 'authenticated', format('select public.verify_house(%L, %L)', ha, area), '1'),
      ('admin: konfirmasi tunai', m, 'authenticated', format('select public.finish_cash_payment(%L, true)', pay), '1'),
      ('admin: hapus pembayaran', m, 'authenticated', 'delete from public.payments', 'tolak')
    ) t (nama, akun, peran, perintah, harapan)
  loop
    begin
      perform set_config('request.jwt.claim.sub', coalesce(uji.akun::text, ''), true);
      perform set_config('request.jwt.claims', coalesce(json_build_object('sub', uji.akun, 'role', uji.peran)::text, ''), true);
      execute format('set local role %I', uji.peran);
      execute uji.perintah;
      get diagnostics n = row_count;
      hasil := n::text;
    exception when insufficient_privilege or check_violation then
      hasil := 'tolak';
    when others then
      hasil := sqlerrm;
    end;
    reset role;
    if hasil = uji.harapan then lolos := lolos + 1;
    else gagal := gagal || format('%s (dapat %s, harusnya %s)', uji.nama, hasil, uji.harapan);
    end if;
  end loop;

  raise exception 'HASIL UJI: % lolos, % gagal. %', lolos, cardinality(gagal), array_to_string(gagal, '; ');
end $uji$;
