import type { Metadata } from "next";
import { Suspense } from "react";

import { BillTable } from "@/components/bill-table";

export const metadata: Metadata = { title: "Iuran" };

export default function Page() {
  return (
    <Suspense>
      <BillTable />
    </Suspense>
  );
}
