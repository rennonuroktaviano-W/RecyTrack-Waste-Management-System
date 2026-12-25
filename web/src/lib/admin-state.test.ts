import assert from "node:assert/strict";
import { test } from "node:test";

import { sampleState } from "../services/sample-data.ts";
import { adminReducer, countStops } from "./admin-state.ts";

const bill = (state: typeof sampleState, id: string) =>
  state.bills.find((item) => item.residentId === id);

test("data contoh konsisten", () => {
  assert.deepEqual(countStops(sampleState), { done: 5, pending: 6, problem: 1 });
  const ids = new Set(sampleState.residents.map((item) => item.id));
  for (const item of [...sampleState.stops, ...sampleState.bills])
    assert.ok(ids.has(item.residentId));
  for (const id of Object.keys(sampleState.messages)) assert.ok(ids.has(id));
});

test("verifikasi hanya mengubah warga yang dipilih", () => {
  const next = adminReducer(sampleState, { type: "verifyResident", id: "nina" });
  const waiting = next.residents.filter((item) => !item.verified);
  assert.deepEqual(
    waiting.map((item) => item.id),
    ["bayu"],
  );
  assert.equal(sampleState.residents[0].verified, false);
});

test("hari jadwal bisa ditambah dan dihapus", () => {
  const action = { type: "toggleDay", area: "RT 04", day: 1 } as const;
  const on = adminReducer(sampleState, action);
  assert.equal(on.schedules[0].days[1], true);
  assert.equal(adminReducer(on, action).schedules[0].days[1], false);
});

test("pengingat dan konfirmasi tunai mengikuti status iuran", () => {
  let state = adminReducer(sampleState, { type: "remind", residentId: "yanto" });
  assert.equal(bill(state, "yanto")?.reminded, true);
  state = adminReducer(state, { type: "confirmCash", residentId: "yanto" });
  assert.equal(bill(state, "yanto")?.status, "late");
  state = adminReducer(state, { type: "confirmCash", residentId: "wati" });
  assert.equal(bill(state, "wati")?.status, "paid");
});

test("pesan kosong diabaikan dan percakapan baru bisa dimulai", () => {
  const send = (text: string) =>
    adminReducer(sampleState, { type: "sendMessage", residentId: "agus", text });
  assert.equal(send("   "), sampleState);
  assert.deepEqual(send(" Halo ").messages.agus, [
    { from: "admin", text: "Halo" },
  ]);
});

test("notifikasi bisa dibaca satu atau semua", () => {
  const one = adminReducer(sampleState, { type: "readNotice", id: "n1" });
  assert.equal(one.notices.filter((item) => !item.read).length, 2);
  const all = adminReducer(one, { type: "readAllNotices" });
  assert.ok(all.notices.every((item) => item.read));
});
