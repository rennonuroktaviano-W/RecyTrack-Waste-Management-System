"use client";

import { useAdmin } from "@/hooks/use-admin";

import { PageHeader } from "./page-header";
import styles from "./schedule-table.module.css";

const days = ["Senin", "Selasa", "Rabu", "Kamis", "Jumat", "Sabtu"];
const colors = ["var(--yellow)", "var(--pink)", "var(--green)"];

export function ScheduleTable() {
  const { state, dispatch } = useAdmin();
  return (
    <>
      <PageHeader
        title="Jadwal angkut"
        description="Pukul 07.00–09.00. Klik hari untuk menambah atau menghapus jadwal."
        color="sky"
        illustration="bin_yellow"
      />
      <div className="card table-wrap">
        <table className="table">
          <thead>
            <tr>
              <th scope="col">Wilayah</th>
              <th scope="col">Petugas</th>
              {days.map((day) => (
                <th key={day} scope="col">
                  {day}
                </th>
              ))}
            </tr>
          </thead>
          <tbody>
            {state.schedules.map((schedule, row) => (
              <tr key={schedule.area}>
                <th scope="row">{schedule.area}</th>
                <td>{schedule.officer}</td>
                {schedule.days.map((on, day) => (
                  <td key={days[day]}>
                    <button
                      type="button"
                      className={styles.day}
                      aria-pressed={on}
                      aria-label={`${schedule.area}, ${days[day]}`}
                      style={
                        on
                          ? { background: colors[row % colors.length] }
                          : undefined
                      }
                      onClick={() =>
                        dispatch({ type: "toggleDay", area: schedule.area, day })
                      }
                    >
                      {on ? "Angkut" : "–"}
                    </button>
                  </td>
                ))}
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </>
  );
}
