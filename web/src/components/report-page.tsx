"use client";

import { useEffect, useState } from "react";

import { sumReport, toCsv } from "@/lib/report";
import { loadReport } from "@/services/admin-service";
import type { ReportRow } from "@/types/admin";
import { formatMonth, formatRupiah, today } from "@/utils/format";

import { CountUp } from "./count-up";
import { PageHeader } from "./page-header";
import styles from "./report-page.module.css";

interface Result {
  month: string;
  rows: ReportRow[] | null;
}

function download(month: string, rows: ReportRow[]) {
  const url = URL.createObjectURL(
    new Blob([toCsv(rows)], { type: "text/csv;charset=utf-8" }),
  );
  const link = document.createElement("a");
  link.href = url;
  link.download = `laporan-recytrack-${month}.csv`;
  link.click();
  URL.revokeObjectURL(url);
}

export function ReportPage() {
  const currentMonth = today().slice(0, 7);
  const [month, setMonth] = useState(currentMonth);
  const [result, setResult] = useState<Result | null>(null);

  useEffect(() => {
    let cancelled = false;
    loadReport(month)
      .catch((cause) => {
        console.error(cause);
        return null;
      })
      .then((rows) => {
        if (!cancelled) setResult({ month, rows });
      });
    return () => {
      cancelled = true;
    };
  }, [month]);

  const isLoading = result?.month !== month;
  const rows = isLoading ? null : result.rows;
  const total = sumReport(rows ?? []);

  return (
    <>
      <PageHeader
        title="Laporan bulanan"
        description={formatMonth(month)}
        color="yellow"
        illustration="bin_green"
      >
        <label className="field">
          Bulan
          <input
            className="input"
            type="month"
            required
            max={currentMonth}
            value={month}
            onChange={(event) => {
              if (event.target.value) setMonth(event.target.value);
            }}
          />
        </label>
      </PageHeader>
      {isLoading ? (
        <p role="status">Memuat laporan...</p>
      ) : !rows ? (
        <p role="alert">Laporan belum bisa dimuat. Periksa koneksi internet.</p>
      ) : rows.length === 0 ? (
        <p>Belum ada warga yang mendaftarkan rumah.</p>
      ) : (
        <>
          <dl className={`stagger ${styles.totals}`}>
            <div>
              <dt>Diangkut</dt>
              <dd><CountUp value={total.done} /> kali</dd>
            </div>
            <div>
              <dt>Bermasalah</dt>
              <dd><CountUp value={total.problem} /> kali</dd>
            </div>
            <div>
              <dt>Iuran lunas</dt>
              <dd>
                <CountUp value={total.paid} format={formatRupiah} />
              </dd>
            </div>
            <div>
              <dt>Belum lunas</dt>
              <dd>
                <CountUp value={total.unpaid} format={formatRupiah} />
              </dd>
            </div>
          </dl>
          <div className="button-row">
            <button
              type="button"
              className="button button-primary"
              onClick={() => download(month, rows)}
            >
              Unduh untuk Excel
            </button>
          </div>
          <div className="card table-wrap">
            <table className="table">
              <thead>
                <tr>
                  <th scope="col">Warga</th>
                  <th scope="col">Alamat</th>
                  <th scope="col">Diangkut</th>
                  <th scope="col">Bermasalah</th>
                  <th scope="col">Iuran lunas</th>
                  <th scope="col">Belum lunas</th>
                </tr>
              </thead>
              <tbody>
                {rows.map((row) => (
                  <tr key={row.houseId}>
                    <th scope="row">{row.resident}</th>
                    <td>
                      {row.address}
                      {row.area && `, ${row.area}`}
                    </td>
                    <td>{row.done}</td>
                    <td>{row.problem}</td>
                    <td>{formatRupiah(row.paid)}</td>
                    <td>{formatRupiah(row.unpaid)}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </>
      )}
    </>
  );
}
