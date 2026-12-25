import type { ReactNode } from "react";

import { Sidebar } from "@/components/sidebar";
import { AdminProvider } from "@/hooks/use-admin";

export default function AdminLayout({ children }: { children: ReactNode }) {
  return (
    <AdminProvider>
      <div className="shell">
        <Sidebar />
        <main className="content">{children}</main>
      </div>
    </AdminProvider>
  );
}
