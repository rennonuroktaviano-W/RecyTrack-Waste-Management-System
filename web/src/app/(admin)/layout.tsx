import type { ReactNode } from "react";

import { Sidebar } from "@/components/sidebar";

export default function AdminLayout({ children }: { children: ReactNode }) {
  return (
    <div className="shell">
      <Sidebar />
      <main className="content">{children}</main>
    </div>
  );
}
