import Image from "next/image";

const sizes = {
  truck: [180, 124],
  bin_yellow: [80, 96],
  bin_green: [80, 96],
  bin_pink: [80, 96],
  bin_blue: [80, 96],
} as const;

export type IllustrationName = keyof typeof sizes;

export function Illustration({
  name,
  width,
}: {
  name: IllustrationName;
  width: number;
}) {
  const [w, h] = sizes[name];
  return (
    <Image
      src={`/illustrations/${name}.svg`}
      alt=""
      width={width}
      height={Math.round((width * h) / w)}
      unoptimized
      loading="eager"
    />
  );
}
