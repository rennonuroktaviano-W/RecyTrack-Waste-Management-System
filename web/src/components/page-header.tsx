import type { ReactNode } from "react";

import { Illustration, type IllustrationName } from "./illustration";

interface PageHeaderProps {
  title: string;
  description: string;
  color: "yellow" | "green" | "sky" | "pink" | "orange";
  illustration: IllustrationName;
  children?: ReactNode;
}

export function PageHeader({
  title,
  description,
  color,
  illustration,
  children,
}: PageHeaderProps) {
  return (
    <header
      className="page-header"
      style={{ background: `var(--${color})` }}
    >
      <Illustration
        name={illustration}
        width={illustration === "truck" ? 120 : 62}
      />
      <div className="page-header-text">
        <h1>{title}</h1>
        <p>{description}</p>
      </div>
      {children}
    </header>
  );
}
