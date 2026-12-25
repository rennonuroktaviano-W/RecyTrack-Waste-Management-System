import { toAdminState } from "@/lib/admin-state";
import type {
  AdminRows,
  AdminState,
  NewArea,
  NoticeKind,
} from "@/types/admin";
import { addDays, today } from "@/utils/format";

import { getSupabase } from "./supabase";

const BILL_HISTORY_DAYS = 56;

interface Result {
  data: unknown;
  error: Error | null;
}

async function check(request: PromiseLike<Result>) {
  const { data, error } = await request;
  if (error) throw error;
  return data;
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
    check(db.from("profiles").select("id, role, full_name, title")),
    check(
      db
        .from("areas")
        .select("id, name, pickup_start, pickup_end, weekly_fee"),
    ),
    check(
      db
        .from("houses")
        .select(
          "id, resident_id, area_id, address, latitude, longitude, route_order, verified_at",
        ),
    ),
    check(db.from("schedules").select("area_id, weekday, officer_id")),
    check(
      db
        .from("pickups")
        .select("id, house_id, status, problem")
        .eq("service_date", day),
    ),
    check(
      db
        .from("bills")
        .select("id, house_id, week_start, amount, payment_id, reminded_at")
        .gte("week_start", addDays(day, -BILL_HISTORY_DAYS))
        .lte("week_start", day),
    ),
    check(
      db
        .from("payments")
        .select("id, method, status")
        .order("created_at", { ascending: false }),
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

export const addArea = ({ name, start, end, weeklyFee }: NewArea) =>
  check(
    getSupabase().from("areas").insert({
      name,
      pickup_start: start,
      pickup_end: end,
      weekly_fee: weeklyFee,
    }),
  );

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
