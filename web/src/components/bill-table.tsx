"use client";

import Link from "next/link";
import { useSearchParams } from "next/navigation";

import { useAdmin } from "@/hooks/use-admin";
import { finishCashPayment, remindBill } from "@/services/admin-service";
import type { Bill, BillStatus } from "@/types/admin";
import { formatRupiah, formatShortDate } from "@/utils/format";

import { PageHeader } from "./page-header";

const statuses: Record<BillStatus, { label: string; color: string }> = {
  late: { label: "Belum bayar", color: "#ffbfd0" },
  cash: { label: "Cek tunai", color: "#ffe27a" },
  waiting: { label: "Diproses", color: "#cdefff" },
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
        title="Iuran warga"
        description="Delapan minggu terakhir, jatuh tempo tiap hari Minggu."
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
        <p>
          {isStatus
            ? "Tidak ada iuran dengan status ini."
            : "Belum ada iuran. Iuran dibuat otomatis untuk rumah terverifikasi."}
        </p>
      ) : (
        <div className="card table-wrap">
          <table className="table">
            <thead>
              <tr>
                <th scope="col">Nama</th>
                <th scope="col">Minggu</th>
                <th scope="col">Jumlah</th>
                <th scope="col">Cara bayar</th>
                <th scope="col">Status</th>
                <th scope="col">Tindakan</th>
              </tr>
            </thead>
            <tbody>
              {bills.map((bill) => (
                <tr key={bill.id}>
                  <th scope="row">{residentOf.get(bill.residentId)?.name}</th>
                  <td>{formatShortDate(bill.weekStart)}</td>
                  <td>{formatRupiah(bill.amount)}</td>
                  <td>{bill.method ?? "-"}</td>
                  <td>
                    <span
                      key={bill.status}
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
  const { busy, run } = useAdmin();
  const { paymentId } = bill;
  if (bill.status === "cash" && paymentId)
    return (
      <div className="button-row">
        <button
          type="button"
          className="button button-primary"
          disabled={busy}
          onClick={() => run(() => finishCashPayment(paymentId, true))}
        >
          Diterima
        </button>
        <button
          type="button"
          className="button"
          disabled={busy}
          onClick={() => run(() => finishCashPayment(paymentId, false))}
        >
          Batalkan
        </button>
      </div>
    );
  if (bill.status === "late" && !bill.reminded)
    return (
      <button
        type="button"
        className="button"
        disabled={busy}
        onClick={() => run(() => remindBill(bill.id))}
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
