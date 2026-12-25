import type {
  AdminRows,
  AdminState,
  BillStatus,
  Message,
  Notice,
  NoticeKind,
} from "@/types/admin";
import { formatDateTime } from "../utils/format.ts";

export const noticeKinds: Record<NoticeKind, string> = {
  problem: "Petugas melapor masalah",
  resident: "Rumah perlu diverifikasi",
  bill: "Pembayaran tunai masuk",
  message: "Pesan dari warga",
};

const methods = { qris: "QRIS", transfer: "Transfer", cash: "Tunai" };

const isNoticeKind = (kind: string): kind is NoticeKind =>
  Object.hasOwn(noticeKinds, kind);

const noticeHref = (kind: NoticeKind, target: string | null) =>
  ({
    problem: `/pesan?warga=${target}`,
    message: `/pesan?warga=${target}`,
    resident: "/warga",
    bill: "/iuran?status=cash",
  })[kind];

function billStatus(payment?: AdminRows["payments"][number]): BillStatus {
  if (!payment) return "late";
  if (payment.status === "paid") return "paid";
  return payment.method === "cash" ? "cash" : "waiting";
}

/** Mengubah baris database menjadi data siap tampil. */
export function toAdminState(rows: AdminRows, userId: string): AdminState {
  const profiles = new Map(rows.profiles.map((row) => [row.id, row]));
  const areas = new Map(rows.areas.map((row) => [row.id, row]));
  const houses = new Map(rows.houses.map((row) => [row.id, row]));
  const payments = new Map(rows.payments.map((row) => [row.id, row]));
  const nameOf = (id: string) => profiles.get(id)?.full_name || "Tanpa nama";
  const me = profiles.get(userId);

  const residents = rows.houses
    .map((house) => ({
      id: house.resident_id,
      houseId: house.id,
      name: nameOf(house.resident_id),
      address: house.address,
      area: areas.get(house.area_id ?? "")?.name ?? null,
      verified: house.verified_at !== null,
      latitude: house.latitude,
      longitude: house.longitude,
    }))
    .sort(
      (a, b) =>
        Number(a.verified) - Number(b.verified) || a.name.localeCompare(b.name),
    );

  const stops = rows.pickups
    .flatMap((pickup) => {
      const house = houses.get(pickup.house_id);
      return house ? [{ pickup, house }] : [];
    })
    .sort(
      (a, b) =>
        (a.house.route_order ?? Infinity) - (b.house.route_order ?? Infinity) ||
        a.house.address.localeCompare(b.house.address, "id", { numeric: true }),
    )
    .map(({ pickup, house }) => ({
      id: pickup.id,
      residentId: house.resident_id,
      areaId: house.area_id ?? "",
      latitude: house.latitude,
      longitude: house.longitude,
      status: pickup.status,
      problem: pickup.problem,
    }));

  const bills = rows.bills
    .map((bill) => {
      const payment = payments.get(bill.payment_id ?? "");
      return {
        id: bill.id,
        residentId: houses.get(bill.house_id)?.resident_id ?? "",
        weekStart: bill.week_start,
        amount: bill.amount,
        method: payment ? methods[payment.method] : null,
        status: billStatus(payment),
        reminded: bill.reminded_at !== null,
        paymentId: bill.payment_id,
      };
    })
    .sort((a, b) => b.weekStart.localeCompare(a.weekStart));

  const schedules = rows.areas
    .map((area) => {
      const own = rows.schedules.filter((row) => row.area_id === area.id);
      const officerId = own[0]?.officer_id ?? null;
      return {
        areaId: area.id,
        area: area.name,
        start: area.pickup_start.slice(0, 5),
        end: area.pickup_end.slice(0, 5),
        weeklyFee: area.weekly_fee,
        officerId,
        officer: officerId && nameOf(officerId),
        days: Array.from({ length: 7 }, (_, day) =>
          own.some((row) => row.weekday === day + 1),
        ),
      };
    })
    .sort((a, b) => a.area.localeCompare(b.area, "id", { numeric: true }));

  const messages: Record<string, Message[]> = {};
  for (const row of rows.messages) {
    (messages[row.resident_id] ??= []).push({
      id: row.id,
      from: row.sender_id === row.resident_id ? "resident" : "admin",
      text: row.body,
    });
  }

  const notices = rows.notifications.flatMap((row): Notice[] =>
    isNoticeKind(row.kind)
      ? [
          {
            id: row.id,
            kind: row.kind,
            title: row.title,
            body: row.body,
            when: formatDateTime(row.created_at),
            href: noticeHref(row.kind, row.target_id),
            read: row.read_at !== null,
          },
        ]
      : [],
  );

  return {
    account: {
      id: userId,
      name: me?.full_name ?? "",
      role: me?.title ?? "",
    },
    residents,
    officers: rows.profiles
      .filter((row) => row.role === "officer")
      .map((row) => ({ id: row.id, name: nameOf(row.id) })),
    stops,
    bills,
    schedules,
    messages,
    notices,
    mutedKinds: rows.settings
      .filter((row) => !row.enabled)
      .map((row) => row.kind)
      .filter(isNoticeKind),
  };
}

export function countStops(stops: AdminState["stops"]) {
  const count = { done: 0, pending: 0, problem: 0 };
  for (const stop of stops) count[stop.status] += 1;
  return count;
}
