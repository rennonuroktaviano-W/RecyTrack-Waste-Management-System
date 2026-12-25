"use client";

import { useEffect, useRef, useState } from "react";

const DURATION_MS = 700;

interface CountUpProps {
  value: number;
  format?: (value: number) => string;
}

/** Angka yang bergerak ke nilai barunya. Pembaca layar langsung dapat hasilnya. */
export function CountUp({ value, format = String }: CountUpProps) {
  const [shown, setShown] = useState(0);
  const current = useRef(0);

  useEffect(() => {
    const from = current.current;
    const still = matchMedia("(prefers-reduced-motion: reduce)").matches;
    const began = performance.now();
    let frame = requestAnimationFrame(function step(now) {
      const progress = still
        ? 1
        : Math.min(1, Math.max(0, (now - began) / DURATION_MS));
      const eased = 1 - (1 - progress) ** 3;
      current.current = Math.round(from + (value - from) * eased);
      setShown(current.current);
      if (progress < 1) frame = requestAnimationFrame(step);
    });
    return () => cancelAnimationFrame(frame);
  }, [value]);

  return (
    <>
      <span aria-hidden="true">{format(shown)}</span>
      <span className="sr-only">{format(value)}</span>
    </>
  );
}
