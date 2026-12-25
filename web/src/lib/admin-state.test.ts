import assert from "node:assert/strict";
import { test } from "node:test";

import type { AdminRows } from "@/types/admin";
import { addDays, today } from "../utils/format.ts";
import { countStops, toAdminState } from "./admin-state.ts";

const house = (id: string, extra = {}) => ({
  id: `h-${id}`,
  resident_id: id,
  area_id: "rt4",
  address: `Jl. Melati No. ${id}`,
  latitude: -6,
  longitude: 106,
  route_order: null,
  verified_at: "2026-12-01T00:00:00Z",
  ...extra,
});
const bill = (id: string, payment_id: string | null) => ({
  id,
  house_id: "h-2",
  week_start: "2026-12-21",
  amount: 10000,
  payment_id,
  reminded_at: null,
});

const rows: AdminRows = {
  profiles: [
    { id: "me", role: "admin", full_name: "Ratna", title: "Bendahara" },
    { id: "joko", role: "officer", full_name: "Joko", title: null },
    { id: "2", role: "resident", full_name: "Budi", title: null },
    { id: "10", role: "resident", full_name: "Ani", title: null },
    { id: "3", role: "resident", full_name: "", title: null },
  ],
  areas: [
    {
      id: "rt4",
      name: "RT 04",
      pickup_start: "07:00:00",
      pickup_end: "09:00:00",
      weekly_fee: 10000,
    },
  ],
  houses: [
    house("2"),
    house("10"),
    house("3", { area_id: null, verified_at: null }),
  ],
  schedules: [
    { area_id: "rt4", weekday: 1, officer_id: "joko" },
    { area_id: "rt4", weekday: 7, officer_id: "joko" },
  ],
  pickups: [
    { id: "p10", house_id: "h-10", status: "done", problem: null },
    { id: "p2", house_id: "h-2", status: "problem", problem: "Pagar terkunci" },
  ],
  bills: [
    bill("a", null),
    bill("b", "cash"),
    bill("c", "qris"),
    bill("d", "paid"),
  ],
  payments: [
    { id: "cash", method: "cash", status: "pending" },
    { id: "qris", method: "qris", status: "pending" },
    { id: "paid", method: "transfer", status: "paid" },
  ],
  messages: [
    { id: "1", resident_id: "2", sender_id: "2", body: "Halo" },
    { id: "2", resident_id: "2", sender_id: "me", body: "Ya" },
  ],
  notifications: [
    {
      id: "n",
      kind: "message",
      title: "Pesan",
      body: "Halo",
      target_id: "2",
      read_at: null,
      created_at: "2026-12-25T01:00:00Z",
    },
  ],
  settings: [
    { kind: "bill", enabled: false },
    { kind: "problem", enabled: true },
  ],
};
const state = toAdminState(rows, "me");

test("warga yang belum diverifikasi tampil paling atas", () => {
  assert.deepEqual(
    state.residents.map(({ name, area }) => [name, area]),
    [
      ["Tanpa nama", null],
      ["Ani", "RT 04"],
      ["Budi", "RT 04"],
    ],
  );
});

test("rute diurutkan menurut nomor rumah", () => {
  assert.deepEqual(
    state.stops.map((stop) => stop.residentId),
    ["2", "10"],
  );
  assert.deepEqual(countStops(state.stops), { done: 1, pending: 0, problem: 1 });
});

test("status iuran mengikuti pembayarannya", () => {
  assert.deepEqual(
    state.bills.map(({ status, method }) => [status, method]),
    [
      ["late", null],
      ["cash", "Tunai"],
      ["waiting", "QRIS"],
      ["paid", "Transfer"],
    ],
  );
});

test("jadwal memuat Senin sampai Minggu dan nama petugas", () => {
  const [schedule] = state.schedules;
  assert.equal(schedule.officer, "Joko");
  assert.equal(schedule.hours, "07:00–09:00");
  assert.deepEqual(schedule.days, [
    true,
    false,
    false,
    false,
    false,
    false,
    true,
  ]);
});

test("pesan, notifikasi, dan pengaturan dipetakan", () => {
  assert.deepEqual(
    state.messages["2"].map((message) => message.from),
    ["resident", "admin"],
  );
  assert.equal(state.notices[0].href, "/pesan?warga=2");
  assert.deepEqual(state.mutedKinds, ["bill"]);
});

test("tanggal memakai waktu Jakarta", () => {
  assert.equal(today(new Date("2026-12-24T17:30:00Z")), "2026-12-25");
  assert.equal(addDays("2026-12-31", 1), "2027-01-01");
});
