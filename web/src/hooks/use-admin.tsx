"use client";

import { useRouter } from "next/navigation";
import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useState,
  type ReactNode,
} from "react";

import { StatusScreen } from "@/components/status-screen";
import { loadSession, signOut, type Session } from "@/services/admin-service";
import type { AdminState } from "@/types/admin";

const REFRESH_MS = 30_000;

interface AdminContextValue {
  state: AdminState;
  busy: boolean;
  /** Menjalankan perubahan lalu memuat ulang data. Hasilnya false jika gagal. */
  run: (action: () => Promise<unknown>) => Promise<boolean>;
  leave: () => Promise<void>;
}

const AdminContext = createContext<AdminContextValue | null>(null);

export function AdminProvider({ children }: { children: ReactNode }) {
  const router = useRouter();
  const [session, setSession] = useState<Session | null>(null);
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);

  const reload = useCallback(async () => {
    try {
      const next = await loadSession();
      setSession(next);
      setError("");
      if (next.status === "signedOut") router.replace("/masuk");
    } catch (cause) {
      console.error(cause);
      setError("Data belum bisa dimuat. Periksa koneksi internet.");
    }
  }, [router]);

  useEffect(() => {
    const refresh = () => {
      if (document.visibilityState === "visible") void reload();
    };
    const first = setTimeout(refresh);
    const timer = setInterval(refresh, REFRESH_MS);
    document.addEventListener("visibilitychange", refresh);
    return () => {
      clearTimeout(first);
      clearInterval(timer);
      document.removeEventListener("visibilitychange", refresh);
    };
  }, [reload]);

  const run = useCallback(
    async (action: () => Promise<unknown>) => {
      setBusy(true);
      try {
        await action();
        await reload();
        return true;
      } catch (cause) {
        console.error(cause);
        setError("Perubahan belum tersimpan. Coba lagi.");
        return false;
      } finally {
        setBusy(false);
      }
    },
    [reload],
  );

  const leave = useCallback(async () => {
    await signOut();
    setSession(null);
    router.replace("/masuk");
  }, [router]);

  const state = session?.status === "ready" ? session.state : null;
  const value = useMemo(
    () => state && { state, busy, run, leave },
    [state, busy, run, leave],
  );

  if (session?.status === "denied")
    return (
      <StatusScreen
        message="Akun ini bukan akun admin."
        action="Keluar"
        onAction={leave}
      />
    );
  if (!value)
    return error ? (
      <StatusScreen message={error} action="Coba lagi" onAction={reload} />
    ) : (
      <StatusScreen message="Memuat data..." />
    );
  return (
    <AdminContext value={value}>
      {busy && <div className="progress" aria-hidden="true" />}
      {error && (
        <p className="error-bar" role="alert">
          {error}
        </p>
      )}
      {children}
    </AdminContext>
  );
}

export function useAdmin() {
  const value = useContext(AdminContext);
  if (!value) throw new Error("useAdmin harus dipakai di dalam AdminProvider");
  return value;
}
