import type { Metadata } from "next";

import { ResidentTable } from "@/components/resident-table";

export const metadata: Metadata = { title: "Warga" };

export default function Page() {
  return <ResidentTable />;
}
