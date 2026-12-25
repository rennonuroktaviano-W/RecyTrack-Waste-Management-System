import type { Metadata } from "next";

import { ProfileForm } from "@/components/profile-form";

export const metadata: Metadata = { title: "Profil" };

export default function Page() {
  return <ProfileForm />;
}
