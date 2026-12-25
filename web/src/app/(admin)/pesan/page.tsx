import type { Metadata } from "next";
import { Suspense } from "react";

import { Inbox } from "@/components/inbox";

export const metadata: Metadata = { title: "Pesan" };

export default function Page() {
  return (
    <Suspense>
      <Inbox />
    </Suspense>
  );
}
