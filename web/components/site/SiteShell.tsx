import { cookies } from "next/headers";
import type { ReactNode } from "react";
import { apiOr } from "@/lib/api/server";
import type { Category, PublicSettings } from "@/lib/api/types";
import { getCurrentBranch } from "@/lib/branch-server";
import { COOKIE_CUSTOMER } from "@/lib/constants";
import { BranchModal } from "./BranchModal";
import { CartToast } from "./CartToast";
import { SiteProvider } from "./SiteProvider";

/** Sayt holati (filial, toifalar, sozlamalar, kirganlik) — sayt va rasmiylashtirish qobiqlari uchun umumiy. */
export async function getShellData() {
  const [cats, settings, branch, jar] = await Promise.all([
    apiOr<{ items: Category[] }>("/categories", { items: [] }, { revalidate: 300 }),
    apiOr<PublicSettings | null>("/settings/public", null, { revalidate: 300 }),
    getCurrentBranch(),
    cookies(),
  ]);
  return { categories: cats.items, settings, branch, loggedIn: jar.has(COOKIE_CUSTOMER) };
}

export function SiteShell({ data, children }: { data: Awaited<ReturnType<typeof getShellData>>; children: ReactNode }) {
  return (
    <SiteProvider branch={data.branch} categories={data.categories} settings={data.settings} loggedIn={data.loggedIn}>
      {children}
      <BranchModal />
      <CartToast />
    </SiteProvider>
  );
}
