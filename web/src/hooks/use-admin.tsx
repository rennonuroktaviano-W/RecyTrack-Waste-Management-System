"use client";

import {
  createContext,
  useContext,
  useMemo,
  useReducer,
  type Dispatch,
  type ReactNode,
} from "react";

import { adminReducer, type AdminAction } from "@/lib/admin-state";
import { sampleState } from "@/services/sample-data";
import type { AdminState } from "@/types/admin";

interface AdminContextValue {
  state: AdminState;
  dispatch: Dispatch<AdminAction>;
}

const AdminContext = createContext<AdminContextValue | null>(null);

export function AdminProvider({ children }: { children: ReactNode }) {
  const [state, dispatch] = useReducer(adminReducer, sampleState);
  const value = useMemo(() => ({ state, dispatch }), [state]);
  return <AdminContext value={value}>{children}</AdminContext>;
}

export function useAdmin() {
  const value = useContext(AdminContext);
  if (!value) throw new Error("useAdmin harus dipakai di dalam AdminProvider");
  return value;
}
