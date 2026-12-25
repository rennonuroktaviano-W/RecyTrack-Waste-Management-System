"use client";

import Link from "next/link";
import { useSearchParams } from "next/navigation";
import { useState, type FormEvent } from "react";

import { useAdmin } from "@/hooks/use-admin";
import { sendMessage } from "@/services/admin-service";

import styles from "./inbox.module.css";
import { PageHeader } from "./page-header";

export function Inbox() {
  const { state } = useAdmin();
  const requested = useSearchParams().get("warga");
  const threads = state.residents.filter(
    ({ id }) => id === requested || state.messages[id]?.length,
  );
  const active = threads.find(({ id }) => id === requested) ?? threads[0];

  return (
    <>
      <PageHeader
        title="Pesan warga"
        description="Balas pertanyaan dan laporan dari warga."
        color="orange"
        illustration="bin_blue"
      />
      {active ? (
        <div className={`card ${styles.inbox}`}>
          <nav className={styles.threads} aria-label="Percakapan">
            {threads.map(({ id, name }) => (
              <Link
                key={id}
                href={`/pesan?warga=${id}`}
                aria-current={id === active.id ? "true" : undefined}
              >
                <strong>{name}</strong>
                <span>{state.messages[id]?.at(-1)?.text ?? "Pesan baru"}</span>
              </Link>
            ))}
          </nav>
          <section className={styles.conversation}>
            <header>
              <h2>{active.name}</h2>
              <p className="muted">
                {active.address}
                {active.area && `, ${active.area}`}
              </p>
            </header>
            <ol
              key={active.id}
              className={styles.messages}
              aria-live="polite"
            >
              {(state.messages[active.id] ?? []).map((message) => (
                <li key={message.id} data-from={message.from}>
                  <span className="sr-only">
                    {message.from === "admin" ? "Admin: " : `${active.name}: `}
                  </span>
                  {message.text}
                </li>
              ))}
            </ol>
            <ReplyForm key={active.id} residentId={active.id} />
          </section>
        </div>
      ) : (
        <p>Belum ada pesan.</p>
      )}
    </>
  );
}

function ReplyForm({ residentId }: { residentId: string }) {
  const { busy, run } = useAdmin();
  const [text, setText] = useState("");

  async function send(event: FormEvent) {
    event.preventDefault();
    const body = text.trim();
    if (body && (await run(() => sendMessage(residentId, body)))) setText("");
  }

  return (
    <form className={styles.reply} onSubmit={send}>
      <input
        className="input"
        aria-label="Tulis balasan"
        placeholder="Tulis balasan"
        maxLength={2000}
        value={text}
        onChange={(event) => setText(event.target.value)}
      />
      <button
        type="submit"
        className="button button-primary"
        disabled={busy}
      >
        Kirim
      </button>
    </form>
  );
}
