import type { AdminState, Bill, Resident, Stop } from "@/types/admin";

/** Data contoh. Nanti diganti pemanggilan API. */
export const WEEKLY_FEE = 10_000;

const residentRows: [id: string, name: string, address: string][] = [
  ["nina", "Nina Kartika", "Jl. Melati No. 14"],
  ["bayu", "Bayu Pratama", "Jl. Kenanga No. 14"],
  ["hadi", "Hadi", "Jl. Melati No. 3"],
  ["rina", "Rina", "Jl. Melati No. 5"],
  ["dedi", "Dedi", "Jl. Melati No. 9"],
  ["sari", "Sari Wulandari", "Jl. Melati No. 12"],
  ["yanto", "Yanto", "Jl. Melati No. 6"],
  ["lina", "Lina", "Jl. Melati No. 4"],
  ["agus", "Agus", "Jl. Kenanga No. 8"],
  ["wati", "Wati", "Jl. Kenanga No. 11"],
  ["rudi", "Rudi", "Jl. Kenanga No. 6"],
  ["ani", "Ani", "Jl. Kenanga No. 2"],
  ["eko", "Eko", "Jl. Mawar No. 4"],
  ["maya", "Maya", "Jl. Mawar No. 9"],
];

const residents: Resident[] = residentRows.map(([id, name, address]) => ({
  id,
  name,
  address,
  area: "RT 04",
  verified: id !== "nina" && id !== "bayu",
}));

const stopRows: [id: string, x: number, y: number, status: Stop["status"]][] = [
  ["hadi", 195, 71, "done"],
  ["rina", 314, 71, "done"],
  ["dedi", 478, 71, "done"],
  ["sari", 552, 129, "done"],
  ["yanto", 314, 129, "problem"],
  ["lina", 195, 129, "done"],
  ["agus", 478, 259, "pending"],
  ["wati", 552, 201, "pending"],
  ["rudi", 314, 259, "pending"],
  ["ani", 195, 259, "pending"],
  ["eko", 240, 331, "pending"],
  ["maya", 478, 331, "pending"],
];

const stops: Stop[] = stopRows.map(([residentId, x, y, status]) => ({
  residentId,
  x,
  y,
  status,
  ...(status === "problem" && { problem: "Pagar terkunci" }),
}));

const unpaid = new Set(["yanto", "rudi", "maya"]);

const bills: Bill[] = stopRows.map(([residentId], index) => {
  if (unpaid.has(residentId))
    return { residentId, method: null, status: "late", reminded: false };
  if (residentId === "wati")
    return { residentId, method: "Tunai", status: "cash", reminded: false };
  return {
    residentId,
    method: index % 2 ? "Transfer" : "QRIS",
    status: "paid",
    reminded: false,
  };
});

export const sampleState: AdminState = {
  residents,
  stops,
  bills,
  schedules: [
    {
      area: "RT 04",
      officer: "Pak Joko",
      days: [true, false, false, true, false, false],
    },
    {
      area: "RT 05",
      officer: "Pak Rahmat",
      days: [false, true, false, false, true, false],
    },
    {
      area: "RT 06",
      officer: "Pak Joko",
      days: [false, false, true, false, false, true],
    },
  ],
  messages: {
    yanto: [
      {
        from: "resident",
        text: "Maaf Pak, tadi pagar saya terkunci. Bisa diangkut lagi?",
      },
    ],
    sari: [
      {
        from: "resident",
        text: "Pak, kalau sampahnya lebih dari dua kantong bisa diangkut?",
      },
      {
        from: "admin",
        text: "Bisa, Bu. Ditaruh jadi satu di depan pagar ya.",
      },
      { from: "resident", text: "Siap, terima kasih." },
    ],
    maya: [{ from: "resident", text: "Iuran bisa dibayar tunai?" }],
  },
  notices: [
    {
      id: "n1",
      kind: "problem",
      title: "Pagar terkunci",
      body: "Pak Joko tidak bisa mengangkut di Jl. Melati No. 6.",
      when: "Hari ini, 07.40",
      href: "/pesan?warga=yanto",
      read: false,
    },
    {
      id: "n2",
      kind: "resident",
      title: "2 warga baru mendaftar",
      body: "Nina Kartika dan Bayu Pratama menunggu verifikasi.",
      when: "Hari ini, 06.10",
      href: "/warga",
      read: false,
    },
    {
      id: "n3",
      kind: "bill",
      title: "Bayar tunai perlu dicek",
      body: "Wati, Jl. Kenanga No. 11, Rp10.000.",
      when: "Kemarin, 16.20",
      href: "/iuran?status=cash",
      read: false,
    },
    {
      id: "n4",
      kind: "message",
      title: "Pesan baru dari Maya",
      body: "Iuran bisa dibayar tunai?",
      when: "Kemarin, 15.05",
      href: "/pesan?warga=maya",
      read: true,
    },
  ],
  alerts: { problem: true, resident: true, cash: true },
  account: { name: "Ibu Ratna", role: "Bendahara RT 04" },
};
