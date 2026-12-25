-- Fitur tambahan. Jalankan sekali setelah notifikasi.sql.

-- Warga memberi tahu petugas bahwa rumahnya sekarang sudah bisa diangkut.
create function public.request_repickup() returns void
language plpgsql security definer set search_path = ''
as $$
declare v_pickup public.pickups; v_address text;
begin
  select * into v_pickup from public.pickups
  where house_id = private.my_house_id()
    and service_date = private.today() and status = 'problem'
  for update; -- dua ketukan bersamaan harus antre
  if not found then
    raise exception 'Tidak ada pengangkutan bermasalah hari ini.';
  end if;
  if exists (
    select 1 from public.notifications
    where recipient_id = v_pickup.officer_id and kind = 'repickup'
      and target_id = v_pickup.id and created_at > v_pickup.handled_at
  ) then
    raise exception 'Petugas sudah diberi tahu.';
  end if;
  select address into v_address from public.houses where id = v_pickup.house_id;
  perform private.notify(array[v_pickup.officer_id], 'repickup',
    'Sudah bisa diangkut', v_address || '. Tadi: ' || v_pickup.problem || '.',
    v_pickup.id);
end $$;

-- Rekap per rumah dalam satu bulan. Iuran dihitung menurut hari Seninnya.
create function public.monthly_report(p_month date)
returns table (
  house_id uuid, resident text, address text, area text,
  done bigint, problem bigint, paid bigint, unpaid bigint
)
language sql stable security invoker set search_path = ''
as $$
  select h.id, p.full_name, h.address, a.name,
    coalesce(k.done, 0), coalesce(k.problem, 0),
    coalesce(i.paid, 0), coalesce(i.unpaid, 0)
  from public.houses h
  join public.profiles p on p.id = h.resident_id
  left join public.areas a on a.id = h.area_id
  left join (
    select x.house_id,
      count(*) filter (where x.status = 'done') as done,
      count(*) filter (where x.status = 'problem') as problem
    from public.pickups x
    where x.service_date >= date_trunc('month', p_month::timestamp)
      and x.service_date < date_trunc('month', p_month::timestamp) + interval '1 month'
    group by x.house_id
  ) k on k.house_id = h.id
  left join (
    select b.house_id,
      sum(b.amount) filter (where y.status = 'paid') as paid,
      sum(b.amount) filter (where y.status is distinct from 'paid') as unpaid
    from public.bills b left join public.payments y on y.id = b.payment_id
    where b.week_start >= date_trunc('month', p_month::timestamp)
      and b.week_start < date_trunc('month', p_month::timestamp) + interval '1 month'
    group by b.house_id
  ) i on i.house_id = h.id
  where private.has_role('admin')
  order by a.name nulls last, h.address
$$;

revoke all on function public.request_repickup, public.monthly_report
  from public, anon;
grant execute on function public.request_repickup, public.monthly_report
  to authenticated;
