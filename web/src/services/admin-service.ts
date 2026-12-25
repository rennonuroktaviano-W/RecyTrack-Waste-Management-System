import { toAdminState } from "@/lib/admin-state";
import type {
  AdminRows,
  AdminState,
  AreaDetails,
  NoticeKind,
  ReportRow,
} from "@/types/admin";
import { addDays, today } from "@/utils/format";

import { getSupabase } from "./supabase";

const BILL_HISTORY_DAYS = 56;
const PAGE_SIZE = 1000;

interface Result {
  data: unknown;
  error: Error | null;
}

async function check(request: PromiseLike<Result>) {
  const { data, error } = await request;
  if (error) throw error;
  return data;
}

/** Supabase mengirim paling banyak 1.000 baris sekali minta. */
async function checkAll(
  request: (from: number, to: number) => PromiseLike<Result>,
) {
  const rows: unknown[] = [];
  for (let from = 0; ; from += PAGE_SIZE) {
    const page = (await check(
      request(from, from + PAGE_SIZE - 1),
    )) as unknown[];
    rows.push(...page);
    if (page.length < PAGE_SIZE) return rows;
  }
}

export async function signIn(email: string, password: string) {
  await check(getSupabase().auth.signInWithPassword({ email, password }));
}

export async function signOut() {
  // Cukup di perangkat ini, dan tetap keluar walau server tidak terjangkau.
  await getSupabase().auth.signOut({ scope: "local" });
}

export type Session =
  | { status: "signedOut" }
  | { status: "denied" }
  | { status: "ready"; state: AdminState };

/** Hak akses tetap dijaga database. Pemeriksaan peran di sini hanya untuk tampilan. */
export async function loadSession(): Promise<Session> {
  const db = getSupabase();
  const { data } = await db.auth.getSession();
  const userId = data.session?.user.id;
  if (!userId) return { status: "signedOut" };

  const me = (await check(
    db.from("profiles").select("role").eq("id", userId).maybeSingle(),
  )) as { role: string } | null;
  if (me?.role !== "admin") return { status: "denied" };

  const day = today();
  const [
    profiles,
    areas,
    houses,
    schedules,
    pickups,
    bills,
    payments,
    messages,
    notifications,
    settings,
  ] = await Promise.all([
    checkAll((from, to) =>
      db
        .from("profiles")
        .select("id, role, full_name, title")
        .order("id")
        .range(from, to),
    ),
    check(
      db
        .from("areas")
        .select("id, name, pickup_start, pickup_end, weekly_fee"),
    ),
    checkAll((from, to) =>
      db
        .from("houses")
        .select(
          "id, resident_id, area_id, address, latitude, longitude, route_order, verified_at",
        )
        .order("id")
        .range(from, to),
    ),
    check(db.from("schedules").select("area_id, weekday, officer_id")),
    checkAll((from, to) =>
      db
        .from("pickups")
        .select("id, house_id, status, problem")
        .eq("service_date", day)
        .order("id")
        .range(from, to),
    ),
    checkAll((from, to) =>
      db
        .from("bills")
        .select("id, house_id, week_start, amount, payment_id, reminded_at")
        .gte("week_start", addDays(day, -BILL_HISTORY_DAYS))
        .lte("week_start", day)
        .order("id")
        .range(from, to),
    ),
    checkAll((from, to) =>
      db
        .from("payments")
        .select("id, method, status")
        .order("id")
        .range(from, to),
    ),
    check(
      db
        .from("messages")
        .select("id, resident_id, sender_id, body")
        .order("created_at", { ascending: false })
        .limit(500),
    ),
    check(
      db
        .from("notifications")
        .select("id, kind, title, body, target_id, read_at, created_at")
        .order("created_at", { ascending: false })
        .limit(50),
    ),
    check(db.from("notification_settings").select("kind, enabled")),
  ]);

  const rows = {
    profiles,
    areas,
    houses,
    schedules,
    pickups,
    bills,
    payments,
    messages: (messages as AdminRows["messages"]).toReversed(),
    notifications,
    settings,
  } as AdminRows;
  return { status: "ready", state: toAdminState(rows, userId) };
}

export const verifyHouse = (houseId: string, areaId: string) =>
  check(
    getSupabase().rpc("verify_house", {
      p_house_id: houseId,
      p_area_id: areaId,
    }),
  );

export const remindBill = (billId: string) =>
  check(getSupabase().rpc("remind_bill", { p_bill_id: billId }));

export const finishCashPayment = (paymentId: string, paid: boolean) =>
  check(
    getSupabase().rpc("finish_cash_payment", {
      p_payment_id: paymentId,
      p_paid: paid,
    }),
  );

const toAreaRow = ({ name, start, end, weeklyFee }: AreaDetails) => ({
  name,
  pickup_start: start,
  pickup_end: end,
  weekly_fee: weeklyFee,
});

export const addArea = (details: AreaDetails) =>
  check(getSupabase().from("areas").insert(toAreaRow(details)));

/** Iuran baru berlaku untuk tagihan berikutnya, bukan yang sudah dibuat. */
export const updateArea = (id: string, details: AreaDetails) =>
  check(getSupabase().from("areas").update(toAreaRow(details)).eq("id", id));

export const addPickupDay = (
  areaId: string,
  weekday: number,
  officerId: string,
) =>
  check(
    getSupabase()
      .from("schedules")
      .insert({ area_id: areaId, weekday, officer_id: officerId }),
  );

export const removePickupDay = (areaId: string, weekday: number) =>
  check(
    getSupabase()
      .from("schedules")
      .delete()
      .eq("area_id", areaId)
      .eq("weekday", weekday),
  );

export const assignOfficer = (areaId: string, officerId: string) =>
  check(
    getSupabase()
      .from("schedules")
      .update({ officer_id: officerId })
      .eq("area_id", areaId),
  );

export const sendMessage = (residentId: string, body: string) =>
  check(
    getSupabase().from("messages").insert({ resident_id: residentId, body }),
  );

export const markNoticesRead = (ids: string[]) =>
  check(
    getSupabase()
      .from("notifications")
      .update({ read_at: new Date().toISOString() })
      .in("id", ids),
  );

export const saveAccount = (id: string, name: string, title: string) =>
  check(
    getSupabase()
      .from("profiles")
      .update({ full_name: name, title })
      .eq("id", id),
  );

export const setNoticeEnabled = (
  profileId: string,
  kind: NoticeKind,
  enabled: boolean,
) =>
  check(
    getSupabase()
      .from("notification_settings")
      .upsert({ profile_id: profileId, kind, enabled }),
  );

/** Bulan dalam format YYYY-MM. */
export async function loadReport(month: string): Promise<ReportRow[]> {
  const rows = (await checkAll((from, to) =>
    getSupabase()
      .rpc("monthly_report", { p_month: `${month}-01` })
      .range(from, to),
  )) as (Omit<ReportRow, "houseId"> & { house_id: string })[];
  return rows.map(({ house_id: houseId, ...row }) => ({ houseId, ...row }));
}
