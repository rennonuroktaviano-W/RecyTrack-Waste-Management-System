"use client";

import { useRouter } from "next/navigation";
import { useState, type FormEvent } from "react";

import { signIn } from "@/services/admin-service";

import styles from "./login-form.module.css";

const messages: Record<string, string> = {
  invalid_credentials: "Email atau kata sandi salah.",
  email_not_confirmed: "Email ini belum dikonfirmasi.",
  over_request_rate_limit: "Terlalu banyak percobaan. Tunggu sebentar.",
};

export function LoginForm() {
  const router = useRouter();
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const form = event.currentTarget;
    const data = new FormData(form);
    setBusy(true);
    setError("");
    try {
      await signIn(String(data.get("email")), String(data.get("password")));
      form.reset();
      router.replace("/");
    } catch (cause) {
      const { code } = cause as { code?: string };
      setError(
        messages[code ?? ""] ?? "Belum bisa masuk. Periksa koneksi internet.",
      );
    } finally {
      setBusy(false);
    }
  }

  return (
    // method post: jika JavaScript belum siap, kata sandi tidak masuk ke URL.
    <form className={`stagger ${styles.form}`} method="post" onSubmit={submit}>
      <h1>Masuk sebagai admin</h1>
      <label className="field">
        Email
        <input
          className="input"
          name="email"
          type="email"
          autoComplete="username"
          placeholder="nama@contoh.id"
          required
        />
      </label>
      <label className="field">
        Kata sandi
        <input
          className="input"
          name="password"
          type="password"
          autoComplete="current-password"
          required
        />
      </label>
      {error && (
        <p className={`shake ${styles.error}`} role="alert">
          {error}
        </p>
      )}
      <button
        type="submit"
        className="button button-primary"
        disabled={busy}
      >
        {busy ? "Memeriksa..." : "Masuk"}
      </button>
    </form>
  );
}
