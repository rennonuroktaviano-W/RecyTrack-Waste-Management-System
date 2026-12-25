export type StopStatus = "done" | "pending" | "problem";
export type BillStatus = "late" | "cash" | "paid";
export type PaymentMethod = "QRIS" | "Transfer" | "Tunai";

export interface Resident {
  id: string;
  name: string;
  address: string;
  area: string;
  verified: boolean;
}

export interface Stop {
  residentId: string;
  /** Posisi pada peta contoh berukuran 760 x 430. */
  x: number;
  y: number;
  status: StopStatus;
  problem?: string;
}

export interface Bill {
  residentId: string;
  method: PaymentMethod | null;
  status: BillStatus;
  reminded: boolean;
}

export interface AreaSchedule {
  area: string;
  officer: string;
  /** Senin sampai Sabtu. */
  days: boolean[];
}

export interface Message {
  from: "resident" | "admin";
  text: string;
}

export type NoticeKind = "problem" | "resident" | "bill" | "message";

export interface Notice {
  id: string;
  kind: NoticeKind;
  title: string;
  body: string;
  when: string;
  href: string;
  read: boolean;
}

export type AlertSetting = "problem" | "resident" | "cash";

export interface Account {
  name: string;
  role: string;
}

export interface AdminState {
  residents: Resident[];
  stops: Stop[];
  bills: Bill[];
  schedules: AreaSchedule[];
  messages: Record<string, Message[]>;
  notices: Notice[];
  alerts: Record<AlertSetting, boolean>;
  account: Account;
}
