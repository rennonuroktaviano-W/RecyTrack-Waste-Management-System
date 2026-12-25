"use client";

import { useRouter } from "next/navigation";
import type { FormEvent } from "react";

import styles from "./login-form.module.css";

/** Belum ada autentikasi. Isian hanya diperiksa formatnya dan tidak dikirim. */
export function LoginForm() {
  const router = useRouter();

  function signIn(event: FormEvent) {
    event.preventDefault();
    router.push("/");
  }

  return (
    <form className={styles.form} onSubmit={signIn}>
      <h1>Masuk sebagai admin</h1>
      <label className="field">
        Email
        <input
          className="input"
          type="email"
          autoComplete="off"
          placeholder="nama@contoh.id"
          required
        />
      </label>
      <label className="field">
        Kata sandi
        <input
          className="input"
          type="password"
          autoComplete="off"
          required
        />
      </label>
      <button type="submit" className="button button-primary">
        Masuk
      </button>
      <p className="muted">
        Mode contoh: isi apa saja, jangan pakai kata sandi asli.
      </p>
    </form>
  );
}
