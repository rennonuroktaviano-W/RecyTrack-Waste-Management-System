"use client";

import Link from "next/link";

import { useAdmin } from "@/hooks/use-admin";
import { markNoticesRead } from "@/services/admin-service";
import type { NoticeKind } from "@/types/admin";

import { Icon, type IconName } from "./icon";
import styles from "./notice-list.module.css";
import { PageHeader } from "./page-header";

const looks: Record<NoticeKind, { icon: IconName; color: string }> = {
  problem: { icon: "warning", color: "var(--yellow)" },
  resident: { icon: "user", color: "var(--sky)" },
  bill: { icon: "card", color: "var(--pink)" },
  message: { icon: "chat", color: "var(--green)" },
};

export function NoticeList() {
  const { state, busy, run } = useAdmin();
  const unreadIds = state.notices
    .filter((notice) => !notice.read)
    .map((notice) => notice.id);
  const unread = unreadIds.length;
  return (
    <>
      <PageHeader
        title="Notifikasi"
        description={unread ? `${unread} belum dibaca` : "Semua sudah dibaca"}
        color="yellow"
        illustration="bin_pink"
      >
        {unread > 0 && (
          <button
            type="button"
            className="button"
            disabled={busy}
            onClick={() => run(() => markNoticesRead(unreadIds))}
          >
            Tandai semua dibaca
          </button>
        )}
      </PageHeader>
      <ul className={`stagger ${styles.list}`}>
        {state.notices.map((notice) => (
          <li key={notice.id}>
            <Link
              href={notice.href}
              className={styles.notice}
              style={{ background: looks[notice.kind].color }}
              onClick={() => {
                if (!notice.read) void run(() => markNoticesRead([notice.id]));
              }}
            >
              <span className={styles.icon}>
                <Icon name={looks[notice.kind].icon} />
              </span>
              <span className={styles.text}>
                <strong>{notice.title}</strong>
                <span>{notice.body}</span>
                <small>{notice.when}</small>
              </span>
              {!notice.read && (
                <span className={styles.dot}>
                  <span className="sr-only">Belum dibaca</span>
                </span>
              )}
            </Link>
          </li>
        ))}
      </ul>
    </>
  );
}
