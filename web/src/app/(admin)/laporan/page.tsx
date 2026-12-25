import type { Metadata } from "next";

import { ReportPage } from "@/components/report-page";

export const metadata: Metadata = { title: "Laporan" };

export default function Page() {
  return <ReportPage />;
}
