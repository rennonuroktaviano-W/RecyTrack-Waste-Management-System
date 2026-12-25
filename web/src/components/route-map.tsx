import type { Resident, Stop } from "@/types/admin";

import styles from "./route-map.module.css";

const WIDTH = 760;
const HEIGHT = 430;
const verticalRoads = [125, 396, 632];
const horizontalRoads = [
  { name: "Jl. Melati", y: 100, labelX: 230 },
  { name: "Jl. Kenanga", y: 230, labelX: 90 },
  { name: "Jl. Mawar", y: 360, labelX: 330 },
];
const roofs = ["#ffb59e", "#ffe27a", "#9edbff", "#ddbbff"];

const houses = horizontalRoads.flatMap(({ y }) =>
  Array.from({ length: 22 }, (_, column) => 6 + column * 34)
    .filter((x) => !verticalRoads.some((road) => Math.abs(x + 12 - road) < 24))
    .flatMap((x) => [
      { x, y: y - 42 },
      { x, y: y + 16 },
    ]),
);

const statusLabel = { done: "selesai", pending: "belum", problem: "bermasalah" };

interface RouteMapProps {
  stops: Stop[];
  residents: Resident[];
  officer: string;
}

/** Peta contoh. Nanti diganti peta sungguhan. */
export function RouteMap({ stops, residents, officer }: RouteMapProps) {
  const addressOf = new Map(residents.map((item) => [item.id, item.address]));
  return (
    <div className={styles.map}>
      <svg aria-hidden="true" viewBox={`0 0 ${WIDTH} ${HEIGHT}`}>
        <rect width={WIDTH} height={HEIGHT} fill="#bff3cf" />
        {houses.map(({ x, y }, index) => (
          <rect
            key={`${x}-${y}`}
            x={x}
            y={y}
            width="24"
            height="26"
            fill={roofs[index % roofs.length]}
          />
        ))}
        <path
          d={[
            ...verticalRoads.map((x) => `M${x} 0V${HEIGHT}`),
            ...horizontalRoads.map(({ y }) => `M0 ${y}H${WIDTH}`),
          ].join("")}
          stroke="#fff"
          strokeWidth="18"
        />
        {horizontalRoads.map(({ name, y, labelX }) => (
          <text key={name} x={labelX} y={y + 4} className={styles.road}>
            {name}
          </text>
        ))}
      </svg>
      <ol className={styles.pins}>
        {stops.map((stop, index) => (
          <li
            key={stop.residentId}
            data-status={stop.status}
            title={`${addressOf.get(stop.residentId)}, ${statusLabel[stop.status]}`}
            style={{
              left: `${(stop.x / WIDTH) * 100}%`,
              top: `${(stop.y / HEIGHT) * 100}%`,
            }}
          >
            <span aria-hidden="true">
              {{ done: "✓", problem: "!", pending: index + 1 }[stop.status]}
            </span>
            <span className="sr-only">
              {addressOf.get(stop.residentId)}, {statusLabel[stop.status]}
            </span>
          </li>
        ))}
      </ol>
      <p className={styles.officer} style={{ left: "52.1%", top: "53.5%" }}>
        {officer}
      </p>
    </div>
  );
}
