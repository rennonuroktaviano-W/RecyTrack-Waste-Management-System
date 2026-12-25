import type { Metadata } from "next";

import { Illustration } from "@/components/illustration";
import { LoginForm } from "@/components/login-form";

import styles from "./page.module.css";

export const metadata: Metadata = { title: "Masuk" };

export default function LoginPage() {
  return (
    <main className={styles.page}>
      <section className={styles.intro}>
        <div>
          <p className={styles.brand}>RecyTrack</p>
          <p className={styles.tagline}>
            Pantau pengangkutan, warga, dan iuran
          </p>
        </div>
        <Illustration name="truck" width={380} />
      </section>
      <section className={styles.panel}>
        <LoginForm />
      </section>
    </main>
  );
}
