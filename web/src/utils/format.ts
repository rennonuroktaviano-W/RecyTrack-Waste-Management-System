const rupiah = new Intl.NumberFormat("id-ID");

export const formatRupiah = (amount: number) => `Rp${rupiah.format(amount)}`;
