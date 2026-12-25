-- Notifikasi otomatis. Jalankan sekali setelah rancangan.sql.
-- Jenis untuk admin: problem, resident, bill, message (target_id = warga).
-- Jenis untuk warga: done, message, billing.

create function private.notify(
  p_recipients uuid[], p_kind text, p_title text, p_body text, p_target uuid
) returns void
language sql security definer set search_path = ''
as $$
  insert into public.notifications (recipient_id, kind, title, body, target_id)
  select r, p_kind, p_title, p_body, p_target
  from unnest(p_recipients) r
  where not exists (
    select 1 from public.notification_settings s
    where s.profile_id = r and s.kind = p_kind and not s.enabled
  )
$$;

create function private.admin_ids() returns uuid[]
language sql stable security definer set search_path = ''
as $$ select coalesce(array_agg(id), '{}') from public.profiles where role = 'admin' $$;

create function private.notify_house() returns trigger
language plpgsql security definer set search_path = ''
as $$
begin
  perform private.notify(
    private.admin_ids(), 'resident', 'Titik rumah perlu diverifikasi',
    (select full_name from public.profiles where id = new.resident_id)
      || ', ' || new.address || '.',
    new.resident_id);
  return null;
end $$;
create trigger notify_new_house after insert on public.houses
  for each row when (new.verified_at is null)
  execute function private.notify_house();
create trigger notify_moved_house after update on public.houses
  for each row when (old.verified_at is not null and new.verified_at is null)
  execute function private.notify_house();

create function private.notify_pickup() returns trigger
language plpgsql security definer set search_path = ''
as $$
declare v_house public.houses;
begin
  select * into v_house from public.houses where id = new.house_id;
  if new.status = 'done' then
    perform private.notify(array[v_house.resident_id], 'done',
      'Sampah sudah diangkut', 'Foto bukti ada di riwayat.', new.id);
  else
    perform private.notify(private.admin_ids(), 'problem', new.problem,
      v_house.address || ' belum bisa diangkut.', v_house.resident_id);
  end if;
  return null;
end $$;
create trigger notify_pickup after update on public.pickups
  for each row when (new.status is distinct from old.status and new.status <> 'pending')
  execute function private.notify_pickup();

create function private.notify_cash() returns trigger
language plpgsql security definer set search_path = ''
as $$
declare v_house public.houses;
begin
  select * into v_house from public.houses where id = new.house_id;
  perform private.notify(private.admin_ids(), 'bill', 'Bayar tunai perlu dicek',
    (select full_name from public.profiles where id = v_house.resident_id)
      || ', ' || v_house.address || '.',
    v_house.resident_id);
  return null;
end $$;
create trigger notify_cash after insert on public.payments
  for each row when (new.method = 'cash')
  execute function private.notify_cash();

create function private.notify_message() returns trigger
language plpgsql security definer set search_path = ''
as $$
begin
  if new.sender_id = new.resident_id then
    perform private.notify(private.admin_ids(), 'message',
      'Pesan baru dari ' || (select full_name from public.profiles where id = new.resident_id),
      left(new.body, 120), new.resident_id);
  else
    perform private.notify(array[new.resident_id], 'message',
      'Balasan dari admin', left(new.body, 120), new.id);
  end if;
  return null;
end $$;
create trigger notify_message after insert on public.messages
  for each row execute function private.notify_message();

-- Fungsi di atas hanya dipakai trigger, bukan oleh pengguna.
revoke all on function
  private.notify, private.admin_ids, private.notify_house,
  private.notify_pickup, private.notify_cash, private.notify_message
  from public, anon, authenticated;
