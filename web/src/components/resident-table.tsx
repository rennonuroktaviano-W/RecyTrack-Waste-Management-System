"use client";

import Link from "next/link";
import { useState } from "react";

import { useAdmin } from "@/hooks/use-admin";

import { PageHeader } from "./page-header";

export function ResidentTable() {
  const { state, dispatch } = useAdmin();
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
        <p>Tidak ada warga yang cocok. Coba kata lain.</p>
      ) : (
        <div className="card table-wrap">
          <table className="table">
            <thead>
              <tr>
                <th scope="col">Nama</th>
                <th scope="col">Alamat</th>
                <th scope="col">Wilayah</th>
                <th scope="col">Titik rumah</th>
                <th scope="col">Tindakan</th>
              </tr>
            </thead>
            <tbody>
              {residents.map((resident) => (
                <tr key={resident.id}>
                  <th scope="row">{resident.name}</th>
                  <td>{resident.address}</td>
                  <td>{resident.area}</td>
                  <td>
                    <span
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
                      <button
                        type="button"
                        className="button button-primary"
                        onClick={() =>
                          dispatch({ type: "verifyResident", id: resident.id })
                        }
                      >
                        Verifikasi
                      </button>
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
