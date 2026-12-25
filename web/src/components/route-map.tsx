"use client";

import "leaflet/dist/leaflet.css";

import type { Map as LeafletMap } from "leaflet";
import { useEffect, useRef } from "react";

import type { Resident, Stop } from "@/types/admin";

import styles from "./route-map.module.css";

const statusLabel = { done: "selesai", pending: "belum", problem: "bermasalah" };

interface RouteMapProps {
  stops: Stop[];
  residents: Resident[];
}

export function RouteMap({ stops, residents }: RouteMapProps) {
  const container = useRef<HTMLDivElement>(null);
  const map = useRef<LeafletMap>(null);
  const framed = useRef("");
  const drawn = useRef(new Map<string, string>());

  useEffect(
    () => () => {
      map.current?.remove();
      map.current = null;
      framed.current = "";
      drawn.current = new Map();
    },
    [],
  );

  useEffect(() => {
    let cancelled = false;
    let clear = () => {};
    void import("leaflet").then(({ default: L }) => {
      if (cancelled || !container.current) return;
      map.current ??= L.map(container.current, { scrollWheelZoom: false });
      const target = map.current;
      if (!framed.current)
        L.tileLayer("https://tile.openstreetmap.org/{z}/{x}/{y}.png", {
          maxZoom: 19,
          attribution:
            '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>',
        }).addTo(target);

      const points = stops.map(
        ({ latitude, longitude }) => [latitude, longitude] as [number, number],
      );
      // Bingkai ulang hanya saat titiknya berubah, bukan tiap data disegarkan.
      const frame = JSON.stringify(points);
      if (framed.current !== frame) {
        target.fitBounds(L.latLngBounds(points), {
          padding: [36, 36],
          maxZoom: 18,
        });
        framed.current = frame;
      }

      const addressOf = new Map(residents.map((item) => [item.id, item.address]));
      const layer = L.layerGroup().addTo(target);
      stops.forEach((stop, index) => {
        const text = `${addressOf.get(stop.residentId)}, ${statusLabel[stop.status]}`;
        // Elemen teks, supaya alamat dari warga tidak pernah dibaca sebagai HTML.
        const tooltip = document.createElement("span");
        tooltip.textContent = text;
        const pin = document.createElement("span");
        pin.className = `${styles.pin} ${styles[stop.status]}`;
        pin.textContent = { done: "✓", problem: "!", pending: `${index + 1}` }[
          stop.status
        ];
        if (drawn.current.get(stop.id) !== stop.status) {
          pin.classList.add(styles.changed);
          pin.style.animationDelay = `${Math.min(index, 10) * 60}ms`;
          drawn.current.set(stop.id, stop.status);
        }
        L.marker([stop.latitude, stop.longitude], {
          alt: text,
          icon: L.divIcon({
            className: "",
            html: pin,
            iconSize: [30, 30],
          }),
        })
          .bindTooltip(tooltip)
          .addTo(layer);
      });
      clear = () => layer.remove();
    });
    return () => {
      cancelled = true;
      clear();
    };
  }, [stops, residents]);

  return <div ref={container} className={styles.map} />;
}
