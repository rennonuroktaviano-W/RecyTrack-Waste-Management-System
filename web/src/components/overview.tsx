"use client";

import Link from "next/link";

import { useAdmin } from "@/hooks/use-admin";
import { countStops } from "@/lib/admin-state";

import styles from "./overview.module.css";
import { PageHeader } from "./page-header";
import { RouteMap } from "./route-map";

export function Overview() {
  const { state } = useAdmin();
  const count = countStops(state);
  const waiting = state.residents.filter((item) => !item.verified).length;
  const late = state.bills.filter((bill) => bill.status === "late").length;
  const residentOf = new Map(state.residents.map((item) => [item.id, item]));
  const [active, ...others] = state.schedules;

  const tasks = [
    ...state.stops
      .filter((stop) => stop.status === "problem")
      .map((stop) => ({
        key: stop.residentId,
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
        description={`${active.area}, ${active.officer}`}
        color="yellow"
        illustration="truck"
      />
      <div className={styles.grid}>
        <section className={`card ${styles.map}`} aria-label="Peta rute">
          <RouteMap
            stops={state.stops}
            residents={state.residents}
            officer={active.officer}
          />
          <ul className={styles.legend}>
            <li data-status="done">{count.done} selesai</li>
            <li data-status="pending">{count.pending} belum</li>
            <li data-status="problem">{count.problem} bermasalah</li>
          </ul>
        </section>
        <section className="card card-body">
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
      <div className="card table-wrap">
        <table className="table">
          <thead>
            <tr>
              <th scope="col">Petugas</th>
              <th scope="col">Wilayah</th>
              <th scope="col">Ditangani</th>
              <th scope="col">Status</th>
            </tr>
          </thead>
          <tbody>
            <tr>
              <th scope="row">{active.officer}</th>
              <td>{active.area}</td>
              <td>
                {count.done + count.problem} dari {state.stops.length} rumah
              </td>
              <td>Sedang jalan</td>
            </tr>
            {others.map((schedule) => (
              <tr key={schedule.area}>
                <th scope="row">{schedule.officer}</th>
                <td>{schedule.area}</td>
                <td>-</td>
                <td>Tidak ada jadwal hari ini</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </>
  );
}
