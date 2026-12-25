"use client";

import { useRouter } from "next/navigation";
import { useState, type FormEvent } from "react";

import { useAdmin } from "@/hooks/use-admin";
import { sampleState } from "@/services/sample-data";
import type { AlertSetting } from "@/types/admin";

import { Icon } from "./icon";
import { PageHeader } from "./page-header";
import { SwitchRow } from "./switch-row";

const alerts: [AlertSetting, string][] = [
  ["problem", "Petugas melapor masalah"],
  ["resident", "Warga baru mendaftar"],
  ["cash", "Pembayaran tunai masuk"],
];

export function ProfileForm() {
  const { state, dispatch } = useAdmin();
  const router = useRouter();
  const [account, setAccount] = useState(state.account);
  const [saved, setSaved] = useState(false);

  function change(field: "name" | "role", value: string) {
    setAccount({ ...account, [field]: value });
    setSaved(false);
  }

  function save(event: FormEvent) {
    event.preventDefault();
    dispatch({ type: "saveAccount", account });
    setSaved(true);
  }

  function signOut() {
    dispatch({ type: "reset", state: sampleState });
    router.push("/masuk");
  }

  return (
    <>
      <PageHeader
        title="Profil"
        description={`${state.account.name}, ${state.account.role}`}
        color="green"
        illustration="bin_yellow"
      />
      <div className="columns">
        <form className="card card-body" onSubmit={save}>
          <h2>Data akun</h2>
          <label className="field">
            Nama
            <input
              className="input"
              required
              value={account.name}
              onChange={(event) => change("name", event.target.value)}
            />
          </label>
          <label className="field">
            Jabatan
            <input
              className="input"
              required
              value={account.role}
              onChange={(event) => change("role", event.target.value)}
            />
          </label>
          <button type="submit" className="button button-primary">
            Simpan
          </button>
          <p role="status">{saved && "Perubahan tersimpan."}</p>
        </form>
        <section className="card card-body">
          <h2>Kabari saya</h2>
          <div>
            {alerts.map(([alert, label]) => (
              <SwitchRow
                key={alert}
                label={label}
                checked={state.alerts[alert]}
                onChange={() => dispatch({ type: "toggleAlert", alert })}
              />
            ))}
          </div>
          <button
            type="button"
            className="button button-danger"
            onClick={signOut}
          >
            <Icon name="logout" size={20} />
            Keluar
          </button>
        </section>
      </div>
    </>
  );
}
