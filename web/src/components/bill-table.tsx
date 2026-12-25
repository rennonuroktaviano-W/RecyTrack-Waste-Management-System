"use client";

import Link from "next/link";
import { useSearchParams } from "next/navigation";

import { useAdmin } from "@/hooks/use-admin";
import { WEEKLY_FEE } from "@/services/sample-data";
import type { Bill, BillStatus } from "@/types/admin";
import { formatRupiah } from "@/utils/format";

import { PageHeader } from "./page-header";

const statuses: Record<BillStatus, { label: string; color: string }> = {
  late: { label: "Belum bayar", color: "#ffbfd0" },
  cash: { label: "Cek tunai", color: "#ffe27a" },
  paid: { label: "Lunas", color: "#b5f5d3" },
};

export function BillTable() {
  const { state } = useAdmin();
  const selected = useSearchParams().get("status");
  const isStatus = selected !== null && Object.hasOwn(statuses, selected);
  const bills = isStatus
    ? state.bills.filter((bill) => bill.status === selected)
    : state.bills;
  const residentOf = new Map(state.residents.map((item) => [item.id, item]));

  return (
    <>
      <PageHeader
        title="Iuran minggu ini"
        description={`${formatRupiah(WEEKLY_FEE)} per rumah, jatuh tempo hari Minggu.`}
        color="pink"
        illustration="bin_green"
      >
        <nav className="button-row" aria-label="Saring status iuran">
          <FilterLink href="/iuran" label="Semua" active={!isStatus} />
          {Object.entries(statuses).map(([status, { label }]) => (
            <FilterLink
              key={status}
              href={`/iuran?status=${status}`}
              label={label}
              active={selected === status}
            />
          ))}
        </nav>
      </PageHeader>
      {bills.length === 0 ? (
        <p>Tidak ada iuran dengan status ini.</p>
      ) : (
        <div className="card table-wrap">
          <table className="table">
            <thead>
              <tr>
                <th scope="col">Nama</th>
                <th scope="col">Alamat</th>
                <th scope="col">Cara bayar</th>
                <th scope="col">Status</th>
                <th scope="col">Tindakan</th>
              </tr>
            </thead>
            <tbody>
              {bills.map((bill) => (
                <tr key={bill.residentId}>
                  <th scope="row">{residentOf.get(bill.residentId)?.name}</th>
                  <td>{residentOf.get(bill.residentId)?.address}</td>
                  <td>{bill.method ?? "-"}</td>
                  <td>
                    <span
                      className="chip"
                      style={{ background: statuses[bill.status].color }}
                    >
                      {statuses[bill.status].label}
                    </span>
                  </td>
                  <td>
                    <BillAction bill={bill} />
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </>
  );
}

function FilterLink({
  href,
  label,
  active,
}: {
  href: string;
  label: string;
  active: boolean;
}) {
  return (
    <Link
      className={`button${active ? " button-primary" : ""}`}
      href={href}
      aria-current={active ? "true" : undefined}
    >
      {label}
    </Link>
  );
}

function BillAction({ bill }: { bill: Bill }) {
  const { dispatch } = useAdmin();
  const { residentId } = bill;
  if (bill.status === "cash")
    return (
      <button
        type="button"
        className="button"
        onClick={() => dispatch({ type: "confirmCash", residentId })}
      >
        Konfirmasi
      </button>
    );
  if (bill.status === "late" && !bill.reminded)
    return (
      <button
        type="button"
        className="button"
        onClick={() => dispatch({ type: "remind", residentId })}
      >
        Ingatkan
      </button>
    );
  return (
    <span className="muted">
      {bill.status === "late" ? "Pengingat terkirim" : "Tidak ada"}
    </span>
  );
}
