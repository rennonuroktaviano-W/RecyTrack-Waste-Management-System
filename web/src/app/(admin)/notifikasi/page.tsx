import type { Metadata } from "next";

import { NoticeList } from "@/components/notice-list";

export const metadata: Metadata = { title: "Notifikasi" };

export default function Page() {
  return <NoticeList />;
}
