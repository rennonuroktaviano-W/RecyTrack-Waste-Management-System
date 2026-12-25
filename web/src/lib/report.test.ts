import assert from "node:assert/strict";
import { test } from "node:test";

import { sumReport, toCsv } from "./report.ts";

const row = {
  houseId: "h",
  resident: 'Sari "Ibu" W',
  address: "=HYPERLINK(1)",
  area: null,
  done: 8,
  problem: 1,
  paid: 30000,
  unpaid: 10000,
};

test("jumlah laporan", () => {
  assert.deepEqual(sumReport([row, row]), {
    done: 16,
    problem: 2,
    paid: 60000,
    unpaid: 20000,
  });
});

test("isi CSV aman dibuka di Excel", () => {
  const [, line] = toCsv([row]).split("\r\n");
  assert.equal(line, `"Sari ""Ibu"" W";"'=HYPERLINK(1)";"";8;1;30000;10000`);
});
