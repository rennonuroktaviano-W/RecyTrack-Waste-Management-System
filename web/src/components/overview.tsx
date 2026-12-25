"use client";

import Link from "next/link";

import { useAdmin } from "@/hooks/use-admin";
import { countStops } from "@/lib/admin-state";
import { formatLongDate, today } from "@/utils/format";

import { CountUp } from "./count-up";
import styles from "./overview.module.css";
import { PageHeader } from "./page-header";
import { RouteMap } from "./route-map";

export function Overview() {
  const { state } = useAdmin();
  const count = countStops(state.stops);
  const waiting = state.residents.filter((item) => !item.verified).length;
  const late = state.bills.filter((bill) => bill.status === "late").length;
  const cash = state.bills.filter((bill) => bill.status === "cash").length;
  const residentOf = new Map(state.residents.map((item) => [item.id, item]));

  const tasks = [
    state.schedules.length === 0 && {
      key: "area",
      title: "Belum ada wilayah",
      body: "Tambahkan RT dan jam angkutnya",
      action: "Tambah",
      href: "/jadwal",
      color: "#b5f5d3",
    },
    ...state.stops
      .filter((stop) => stop.status === "problem")
      .map((stop) => ({
        key: stop.id,
        title: stop.problem ?? "Bermasalah",
        body: `${residentOf.get(stop.residentId)?.address}, ${residentOf.get(stop.residentId)?.name}`,
        action: "Hubungi",
        href: `/pesan?warga=${stop.residentId}`,
        color: "#ffd3e7",
      })),
    waiting > 0 && {
      key: "waiting",
      title: `${waiting} warga menunggu verifikasi`,
      body: "Titik rumah perlu dicek",
      action: "Periksa",
      href: "/warga",
      color: "#ffefa3",
    },
    cash > 0 && {
      key: "cash",
      title: `${cash} iuran tunai perlu dicek`,
      body: "Konfirmasi setelah uangnya diterima",
      action: "Cek",
      href: "/iuran?status=cash",
      color: "#ffe3c7",
    },
    late > 0 && {
      key: "late",
      title: `${late} iuran belum dibayar`,
      body: "Jatuh tempo hari Minggu",
      action: "Lihat",
      href: "/iuran?status=late",
      color: "#cdefff",
    },
  ].filter((task) => task !== false);

  return (
    <>
      <PageHeader
        title="Pengangkutan hari ini"
        description={formatLongDate(today())}
        color="yellow"
        illustration="truck"
      />
      <div className={styles.grid}>
        <section className={`card ${styles.map}`} aria-label="Peta rute">
          {state.stops.length > 0 ? (
            <>
              <RouteMap stops={state.stops} residents={state.residents} />
              <ul className={styles.legend}>
                <li data-status="done">
                  <CountUp value={count.done} /> selesai
                </li>
                <li data-status="pending">
                  <CountUp value={count.pending} /> belum
                </li>
                <li data-status="problem">
                  <CountUp value={count.problem} /> bermasalah
                </li>
              </ul>
            </>
          ) : (
            <p className="card-body">Tidak ada pengangkutan hari ini.</p>
          )}
        </section>
        <section className="card card-body stagger">
          <h2>Perlu ditangani</h2>
          {tasks.length === 0 && <p>Semua sudah beres.</p>}
          {tasks.map((task) => (
            <div
              key={task.key}
              className={styles.task}
              style={{ background: task.color }}
            >
              <div>
                <strong>{task.title}</strong>
                <p>{task.body}</p>
              </div>
              <Link className="button" href={task.href}>
                {task.action}
              </Link>
            </div>
          ))}
        </section>
      </div>
      {state.schedules.length > 0 && (
        <div className="card table-wrap">
          <table className="table">
            <thead>
              <tr>
                <th scope="col">Wilayah</th>
                <th scope="col">Petugas</th>
                <th scope="col">Jam</th>
                <th scope="col">Hari ini</th>
              </tr>
            </thead>
            <tbody>
              {state.schedules.map((schedule) => {
                const stops = state.stops.filter(
                  (stop) => stop.areaId === schedule.areaId,
                );
                const handled = stops.length - countStops(stops).pending;
                return (
                  <tr key={schedule.areaId}>
                    <th scope="row">{schedule.area}</th>
                    <td>{schedule.officer ?? "Belum dipilih"}</td>
                    <td>
                      {schedule.start}–{schedule.end}
                    </td>
                    <td>
                      {stops.length > 0
                        ? `${handled} dari ${stops.length} rumah ditangani`
                        : "Tidak ada pengangkutan"}
                    </td>
                  </tr>
                );
              })}
            </tbody>
          </table>
        </div>
      )}
    </>
  );
}
