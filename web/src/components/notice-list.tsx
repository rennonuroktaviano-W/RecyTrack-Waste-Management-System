"use client";

import Link from "next/link";

import { useAdmin } from "@/hooks/use-admin";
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
  const { state, dispatch } = useAdmin();
  const unread = state.notices.filter((notice) => !notice.read).length;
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
            onClick={() => dispatch({ type: "readAllNotices" })}
          >
            Tandai semua dibaca
          </button>
        )}
      </PageHeader>
      <ul className={styles.list}>
        {state.notices.map((notice) => (
          <li key={notice.id}>
            <Link
              href={notice.href}
              className={styles.notice}
              style={{ background: looks[notice.kind].color }}
              onClick={() => dispatch({ type: "readNotice", id: notice.id })}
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
