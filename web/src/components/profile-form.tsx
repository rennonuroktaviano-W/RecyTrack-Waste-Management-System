"use client";

import { useState, type FormEvent } from "react";

import { useAdmin } from "@/hooks/use-admin";
import { noticeKinds } from "@/lib/admin-state";
import { saveAccount, setNoticeEnabled } from "@/services/admin-service";
import type { NoticeKind } from "@/types/admin";

import { Icon } from "./icon";
import { PageHeader } from "./page-header";
import { SwitchRow } from "./switch-row";

const kinds = Object.entries(noticeKinds) as [NoticeKind, string][];

export function ProfileForm() {
  const { state, busy, run, leave } = useAdmin();
  const [account, setAccount] = useState(state.account);
  const [saved, setSaved] = useState(false);

  function change(field: "name" | "role", value: string) {
    setAccount({ ...account, [field]: value });
    setSaved(false);
  }

  async function save(event: FormEvent) {
    event.preventDefault();
    const { id, name, role } = account;
    setSaved(await run(() => saveAccount(id, name.trim(), role.trim())));
  }

  return (
    <>
      <PageHeader
        title="Profil"
        description={[state.account.name, state.account.role]
          .filter(Boolean)
          .join(", ")}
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
              maxLength={100}
              value={account.name}
              onChange={(event) => change("name", event.target.value)}
            />
          </label>
          <label className="field">
            Jabatan
            <input
              className="input"
              required
              maxLength={100}
              value={account.role}
              onChange={(event) => change("role", event.target.value)}
            />
          </label>
          <button
            type="submit"
            className="button button-primary"
            disabled={busy}
          >
            Simpan
          </button>
          <p role="status">
            {saved && <span className="pop">Perubahan tersimpan.</span>}
          </p>
        </form>
        <section className="card card-body">
          <h2>Kabari saya</h2>
          <div>
            {kinds.map(([kind, label]) => (
              <SwitchRow
                key={kind}
                label={label}
                checked={!state.mutedKinds.includes(kind)}
                onChange={(enabled) =>
                  run(() => setNoticeEnabled(state.account.id, kind, enabled))
                }
              />
            ))}
          </div>
          <button
            type="button"
            className="button button-danger"
            onClick={leave}
          >
            <Icon name="logout" size={20} />
            Keluar
          </button>
        </section>
      </div>
    </>
  );
}
