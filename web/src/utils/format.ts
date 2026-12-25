const timeZone = "Asia/Jakarta";
const rupiah = new Intl.NumberFormat("id-ID");
const isoDate = new Intl.DateTimeFormat("en-CA", { timeZone });
const longDate = new Intl.DateTimeFormat("id-ID", {
  timeZone: "UTC",
  weekday: "long",
  day: "numeric",
  month: "long",
});
const shortDate = new Intl.DateTimeFormat("id-ID", {
  timeZone: "UTC",
  day: "numeric",
  month: "short",
});
const monthYear = new Intl.DateTimeFormat("id-ID", {
  timeZone: "UTC",
  month: "long",
  year: "numeric",
});
const dateTime = new Intl.DateTimeFormat("id-ID", {
  timeZone,
  day: "numeric",
  month: "short",
  hour: "2-digit",
  minute: "2-digit",
});

export const formatRupiah = (amount: number) => `Rp${rupiah.format(amount)}`;

/** Tanggal hari ini di Jakarta, format YYYY-MM-DD. */
export const today = (now = new Date()) => isoDate.format(now);

export const formatLongDate = (date: string) => longDate.format(new Date(date));
export const formatShortDate = (date: string) =>
  shortDate.format(new Date(date));
/** Bulan dalam format YYYY-MM. */
export const formatMonth = (month: string) =>
  monthYear.format(new Date(`${month}-01`));
export const formatDateTime = (time: string) => dateTime.format(new Date(time));

export function addDays(date: string, days: number) {
  const value = new Date(date);
  value.setUTCDate(value.getUTCDate() + days);
  return value.toISOString().slice(0, 10);
}
