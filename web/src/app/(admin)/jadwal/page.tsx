import type { Metadata } from "next";

import { ScheduleTable } from "@/components/schedule-table";

export const metadata: Metadata = { title: "Jadwal" };

export default function Page() {
  return <ScheduleTable />;
}
