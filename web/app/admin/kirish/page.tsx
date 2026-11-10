import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";
import { Logo } from "@/components/ui/Logo";
import { StaffLogin } from "@/components/admin/StaffLogin";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("admin");
  return { title: t("loginTitle") };
}

// A01 — Xodimlar uchun kirish (admin.py a01): siyoh fon, markazda oq karta 440 px.
export default async function AdminLoginPage() {
  return (
    <main id="main" className="relative flex min-h-dvh flex-col items-center justify-center bg-ink px-4 py-10">
      <div aria-hidden className="bg-banner pointer-events-none absolute inset-0 opacity-[0.12]" />
      <div className="relative flex w-full max-w-[440px] flex-col items-center gap-[18px]">
        <Logo variant="white" height={26} />
        <StaffLogin />
      </div>
    </main>
  );
}
