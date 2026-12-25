import type { ReportRow } from "@/types/admin";

const columns: [string, (row: ReportRow) => string | number][] = [
  ["Warga", (row) => row.resident],
  ["Alamat", (row) => row.address],
  ["Wilayah", (row) => row.area ?? ""],
  ["Diangkut", (row) => row.done],
  ["Bermasalah", (row) => row.problem],
  ["Iuran lunas", (row) => row.paid],
  ["Belum lunas", (row) => row.unpaid],
];

export function sumReport(rows: ReportRow[]) {
  const total = { done: 0, problem: 0, paid: 0, unpaid: 0 };
  for (const row of rows) {
    total.done += row.done;
    total.problem += row.problem;
    total.paid += row.paid;
    total.unpaid += row.unpaid;
  }
  return total;
}

function toCell(value: string | number) {
  if (typeof value === "number") return `${value}`;
  // Teks dari warga yang diawali tanda ini akan dibaca Excel sebagai rumus.
  const text = /^[=+\-@\t\r]/.test(value) ? `'${value}` : value;
  return `"${text.replaceAll('"', '""')}"`;
}

/** Pemisah titik koma dan BOM, supaya langsung rapi di Excel Indonesia. */
export function toCsv(rows: ReportRow[]) {
  const lines = [
    columns.map(([title]) => toCell(title)),
    ...rows.map((row) => columns.map(([, value]) => toCell(value(row)))),
  ];
  return `\uFEFF${lines.map((line) => line.join(";")).join("\r\n")}`;
}
