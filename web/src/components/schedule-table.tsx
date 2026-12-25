"use client";

import { useState, type FormEvent } from "react";

import { useAdmin } from "@/hooks/use-admin";
import {
  addArea,
  addPickupDay,
  assignOfficer,
  removePickupDay,
  updateArea,
} from "@/services/admin-service";
import type { AreaSchedule } from "@/types/admin";
import { formatRupiah } from "@/utils/format";

import { PageHeader } from "./page-header";
import styles from "./schedule-table.module.css";

const days = ["Sen", "Sel", "Rab", "Kam", "Jum", "Sab", "Min"];
const colors = ["var(--yellow)", "var(--pink)", "var(--green)"];

export function ScheduleTable() {
  const { state } = useAdmin();
  const [editingId, setEditingId] = useState("");
  const editing = state.schedules.find((item) => item.areaId === editingId);
  return (
    <>
      <PageHeader
        title="Jadwal angkut"
        description="Pilih petugas, lalu klik hari untuk menambah atau menghapus jadwal."
        color="sky"
        illustration="bin_yellow"
      />
      {state.officers.length === 0 && (
        <p className="card card-body">
          Belum ada petugas. Jadwal bisa diisi setelah akun petugas dibuat.
        </p>
      )}
      {state.schedules.length > 0 && (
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
                <ScheduleRow
                  key={schedule.areaId}
                  schedule={schedule}
                  color={colors[row % colors.length]}
                  onEdit={() => setEditingId(schedule.areaId)}
                />
              ))}
            </tbody>
          </table>
        </div>
      )}
      <AreaForm
        key={editingId}
        area={editing}
        onClose={() => setEditingId("")}
      />
    </>
  );
}

function ScheduleRow({
  schedule,
  color,
  onEdit,
}: {
  schedule: AreaSchedule;
  color: string;
  onEdit: () => void;
}) {
  const { state, busy, run } = useAdmin();
  // Sebelum ada hari angkut, pilihan petugas belum punya tempat di database.
  const [choice, setChoice] = useState("");
  const { areaId, area } = schedule;
  const officerId = schedule.officerId ?? choice;

  function changeOfficer(id: string) {
    if (schedule.officerId) void run(() => assignOfficer(areaId, id));
    else setChoice(id);
  }

  return (
    <tr>
      <th scope="row">
        {area}
        <span className={styles.detail}>
          {schedule.start}–{schedule.end}, {formatRupiah(schedule.weeklyFee)}
        </span>
        <button
          type="button"
          className={styles.edit}
          aria-label={`Ubah ${area}`}
          onClick={onEdit}
        >
          Ubah
        </button>
      </th>
      <td>
        <select
          className="button"
          aria-label={`Petugas ${area}`}
          value={officerId}
          disabled={busy || state.officers.length === 0}
          onChange={(event) => changeOfficer(event.target.value)}
        >
          <option value="" disabled>
            Pilih petugas
          </option>
          {state.officers.map(({ id, name }) => (
            <option key={id} value={id}>
              {name}
            </option>
          ))}
        </select>
      </td>
      {schedule.days.map((on, day) => (
        <td key={days[day]}>
          <button
            type="button"
            className={styles.day}
            aria-pressed={on}
            aria-label={`${area}, ${days[day]}`}
            style={on ? { background: color } : undefined}
            disabled={busy || !officerId}
            onClick={() =>
              run(() =>
                on
                  ? removePickupDay(areaId, day + 1)
                  : addPickupDay(areaId, day + 1, officerId),
              )
            }
          >
            {on ? "Ya" : "–"}
          </button>
        </td>
      ))}
    </tr>
  );
}

interface AreaFormProps {
  /** Kosong berarti menambah wilayah baru. */
  area?: AreaSchedule;
  onClose: () => void;
}

function AreaForm({ area, onClose }: AreaFormProps) {
  const { busy, run } = useAdmin();

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const form = event.currentTarget;
    const data = new FormData(form);
    const details = {
      name: String(data.get("name")).trim(),
      start: String(data.get("start")),
      end: String(data.get("end")),
      weeklyFee: Number(data.get("fee")),
    };
    const saved = await run(() =>
      area ? updateArea(area.areaId, details) : addArea(details),
    );
    if (!saved) return;
    form.reset();
    onClose();
  }

  return (
    <form className="card card-body" onSubmit={submit}>
      <h2>{area ? `Ubah ${area.area}` : "Tambah wilayah"}</h2>
      <div className="form-row">
        <label className="field">
          Nama
          <input
            className="input"
            name="name"
            placeholder="RT 04"
            defaultValue={area?.area}
            autoFocus={area !== undefined}
            required
            pattern=".*\S.*"
          />
        </label>
        <label className="field">
          Mulai
          <input
            className="input"
            name="start"
            type="time"
            defaultValue={area?.start ?? "07:00"}
            required
          />
        </label>
        <label className="field">
          Selesai
          <input
            className="input"
            name="end"
            type="time"
            defaultValue={area?.end ?? "09:00"}
            required
          />
        </label>
        <label className="field">
          Iuran per minggu (Rp)
          <input
            className="input"
            name="fee"
            type="number"
            min="0"
            step="500"
            defaultValue={area?.weeklyFee ?? 10000}
            required
          />
        </label>
        <button
          type="submit"
          className="button button-primary"
          disabled={busy}
        >
          {area ? "Simpan" : "Tambah"}
        </button>
        {area && (
          <button type="button" className="button" onClick={onClose}>
            Batal
          </button>
        )}
      </div>
      {area && <p>Iuran baru berlaku mulai tagihan minggu berikutnya.</p>}
    </form>
  );
}
