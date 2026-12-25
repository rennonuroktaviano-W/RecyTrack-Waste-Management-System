import type { Metadata } from "next";
import { Baloo_2, Plus_Jakarta_Sans } from "next/font/google";

import { AdminProvider } from "@/hooks/use-admin";

import "./globals.css";

const display = Baloo_2({ variable: "--font-display", subsets: ["latin"] });
const body = Plus_Jakarta_Sans({
  variable: "--font-body",
  subsets: ["latin"],
});

export const metadata: Metadata = {
  title: { default: "RecyTrack Admin", template: "%s | RecyTrack Admin" },
  description:
    "Kelola pengangkutan sampah, data warga, jadwal, dan iuran RecyTrack.",
  robots: { index: false, follow: false },
};

export default function RootLayout({ children }: LayoutProps<"/">) {
  return (
    <html lang="id" className={`${display.variable} ${body.variable}`}>
      <body>
        <AdminProvider>{children}</AdminProvider>
      </body>
    </html>
  );
}
