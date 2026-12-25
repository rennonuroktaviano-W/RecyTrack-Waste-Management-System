"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import type { CSSProperties } from "react";

import { useAdmin } from "@/hooks/use-admin";

import { Icon, type IconName } from "./icon";
import styles from "./sidebar.module.css";

const items: { href: string; label: string; icon: IconName }[] = [
  { href: "/", label: "Ringkasan", icon: "map" },
  { href: "/warga", label: "Warga", icon: "user" },
  { href: "/jadwal", label: "Jadwal", icon: "calendar" },
  { href: "/iuran", label: "Iuran", icon: "card" },
  { href: "/laporan", label: "Laporan", icon: "chart" },
  { href: "/pesan", label: "Pesan", icon: "chat" },
  { href: "/notifikasi", label: "Notifikasi", icon: "bell" },
  { href: "/profil", label: "Profil", icon: "user" },
];

export function Sidebar() {
  const pathname = usePathname();
  const { state } = useAdmin();
  const unread = state.notices.filter((notice) => !notice.read).length;

  return (
    <aside className={styles.sidebar}>
      <p className={styles.brand}>RecyTrack</p>
      <nav
        aria-label="Menu admin"
        className={styles.nav}
        style={
          {
            "--active": items.findIndex(({ href }) => href === pathname),
          } as CSSProperties
        }
      >
        {items.map(({ href, label, icon }) => (
          <Link
            key={href}
            href={href}
            className={styles.link}
            aria-current={pathname === href ? "page" : undefined}
          >
            <Icon name={icon} />
            {label}
            {href === "/notifikasi" && unread > 0 && (
              <span key={unread} className={styles.badge}>
                {unread}
                <span className="sr-only"> belum dibaca</span>
              </span>
            )}
          </Link>
        ))}
      </nav>
    </aside>
  );
}
