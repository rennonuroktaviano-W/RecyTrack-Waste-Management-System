"use client";

import Link from "next/link";
import { useState } from "react";

import { useAdmin } from "@/hooks/use-admin";
import { verifyHouse } from "@/services/admin-service";
import type { Resident } from "@/types/admin";

import { PageHeader } from "./page-header";

export function ResidentTable() {
  const { state } = useAdmin();
  const [query, setQuery] = useState("");
  const keyword = query.trim().toLowerCase();
  const residents = state.residents.filter((resident) =>
    `${resident.name} ${resident.address}`.toLowerCase().includes(keyword),
  );

  return (
    <>
      <PageHeader
        title="Data warga"
        description="Periksa titik rumah sebelum masuk rute petugas."
        color="green"
        illustration="bin_pink"
      >
        <label className="field">
          Cari nama atau alamat
          <input
            className="input"
            type="search"
            value={query}
            onChange={(event) => setQuery(event.target.value)}
          />
        </label>
      </PageHeader>
      {residents.length === 0 ? (
        <p>
          {state.residents.length === 0
            ? "Belum ada warga yang mendaftarkan rumah."
            : "Tidak ada warga yang cocok. Coba kata lain."}
        </p>
      ) : (
        <div className="card table-wrap">
          <table className="table">
            <thead>
              <tr>
                <th scope="col">Nama</th>
                <th scope="col">Alamat</th>
                <th scope="col">Titik rumah</th>
                <th scope="col">Status</th>
                <th scope="col">Tindakan</th>
              </tr>
            </thead>
            <tbody>
              {residents.map((resident) => (
                <tr key={resident.id}>
                  <th scope="row">{resident.name}</th>
                  <td>
                    {resident.address}
                    {resident.area && `, ${resident.area}`}
                  </td>
                  <td>
                    <a
                      className="link"
                      href={`https://www.openstreetmap.org/?mlat=${resident.latitude}&mlon=${resident.longitude}#map=19/${resident.latitude}/${resident.longitude}`}
                      target="_blank"
                      rel="noreferrer"
                    >
                      Lihat di peta
                    </a>
                  </td>
                  <td>
                    <span
                      key={String(resident.verified)}
                      className="chip"
                      style={{
                        background: resident.verified ? "#b5f5d3" : "#ffe27a",
                      }}
                    >
                      {resident.verified ? "Terverifikasi" : "Menunggu"}
                    </span>
                  </td>
                  <td>
                    {resident.verified ? (
                      <Link
                        className="button"
                        href={`/pesan?warga=${resident.id}`}
                      >
                        Kirim pesan
                      </Link>
                    ) : (
                      <VerifyForm resident={resident} />
                    )}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </>
  );
}

function VerifyForm({ resident }: { resident: Resident }) {
  const { state, busy, run } = useAdmin();
  const [areaId, setAreaId] = useState("");
  if (state.schedules.length === 0)
    return (
      <Link className="link" href="/jadwal">
        Tambah wilayah dulu
      </Link>
    );
  return (
    <form
      className="button-row"
      action={async () => {
        await run(() => verifyHouse(resident.houseId, areaId));
      }}
    >
      <select
        className="button"
        aria-label={`Wilayah untuk ${resident.name}`}
        required
        value={areaId}
        onChange={(event) => setAreaId(event.target.value)}
      >
        <option value="">Pilih wilayah</option>
        {state.schedules.map((schedule) => (
          <option key={schedule.areaId} value={schedule.areaId}>
            {schedule.area}
          </option>
        ))}
      </select>
      <button
        type="submit"
        className="button button-primary"
        disabled={busy || !areaId}
      >
        Verifikasi
      </button>
    </form>
  );
}
