export type StopStatus = "done" | "pending" | "problem";
export type BillStatus = "late" | "waiting" | "cash" | "paid";

export interface Resident {
  id: string;
  houseId: string;
  name: string;
  address: string;
  /** Null sampai admin memverifikasi rumah. */
  area: string | null;
  verified: boolean;
  latitude: number;
  longitude: number;
}

export interface Stop {
  id: string;
  residentId: string;
  areaId: string;
  latitude: number;
  longitude: number;
  status: StopStatus;
  problem: string | null;
}

export interface Bill {
  id: string;
  residentId: string;
  weekStart: string;
  amount: number;
  method: string | null;
  status: BillStatus;
  reminded: boolean;
  paymentId: string | null;
}

export interface Officer {
  id: string;
  name: string;
}

export interface AreaSchedule {
  areaId: string;
  area: string;
  /** Jam dalam format HH:MM. */
  start: string;
  end: string;
  weeklyFee: number;
  officerId: string | null;
  officer: string | null;
  /** Senin sampai Minggu. */
  days: boolean[];
}

export interface AreaDetails {
  name: string;
  start: string;
  end: string;
  weeklyFee: number;
}

export interface ReportRow {
  houseId: string;
  resident: string;
  address: string;
  area: string | null;
  done: number;
  problem: number;
  paid: number;
  unpaid: number;
}

export interface Message {
  id: string;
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

export interface Account {
  id: string;
  name: string;
  role: string;
}

export interface AdminState {
  account: Account;
  residents: Resident[];
  officers: Officer[];
  stops: Stop[];
  bills: Bill[];
  schedules: AreaSchedule[];
  messages: Record<string, Message[]>;
  notices: Notice[];
  /** Jenis notifikasi yang dimatikan admin. */
  mutedKinds: NoticeKind[];
}

/** Bentuk baris yang dibaca dari database. */
export interface AdminRows {
  profiles: {
    id: string;
    role: "resident" | "officer" | "admin";
    full_name: string;
    title: string | null;
  }[];
  areas: {
    id: string;
    name: string;
    pickup_start: string;
    pickup_end: string;
    weekly_fee: number;
  }[];
  houses: {
    id: string;
    resident_id: string;
    area_id: string | null;
    address: string;
    latitude: number;
    longitude: number;
    route_order: number | null;
    verified_at: string | null;
  }[];
  schedules: { area_id: string; weekday: number; officer_id: string }[];
  pickups: {
    id: string;
    house_id: string;
    status: StopStatus;
    problem: string | null;
  }[];
  bills: {
    id: string;
    house_id: string;
    week_start: string;
    amount: number;
    payment_id: string | null;
    reminded_at: string | null;
  }[];
  payments: {
    id: string;
    method: "qris" | "transfer" | "cash";
    status: "pending" | "paid" | "cancelled";
  }[];
  messages: {
    id: string;
    resident_id: string;
    sender_id: string;
    body: string;
  }[];
  notifications: {
    id: string;
    kind: string;
    title: string;
    body: string;
    target_id: string | null;
    read_at: string | null;
    created_at: string;
  }[];
  settings: { kind: string; enabled: boolean }[];
}
