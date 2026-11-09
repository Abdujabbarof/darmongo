"use client";

import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { useRouter } from "next/navigation";
import { createContext, useCallback, useContext, useMemo, useState, type ReactNode } from "react";
import type { Category, PublicSettings } from "@/lib/api/types";
import { writeBranchCookie, type SelectedBranch } from "@/lib/branch";

type SiteCtx = {
  branch: SelectedBranch | null;
  setBranch: (b: Omit<SelectedBranch, "chosen">) => void;
  categories: Category[];
  settings: PublicSettings | null;
  loggedIn: boolean;
  branchOpen: boolean;
  openBranch: () => void;
  closeBranch: () => void;
  catalogOpen: boolean;
  setCatalogOpen: (v: boolean) => void;
};

const Ctx = createContext<SiteCtx | null>(null);

export function useSite(): SiteCtx {
  const v = useContext(Ctx);
  if (!v) throw new Error("useSite — SiteProvider ichida ishlatilishi kerak");
  return v;
}

export function SiteProvider({
  children,
  branch: initialBranch,
  categories,
  settings,
  loggedIn,
}: {
  children: ReactNode;
  branch: SelectedBranch | null;
  categories: Category[];
  settings: PublicSettings | null;
  loggedIn: boolean;
}) {
  const router = useRouter();
  const [queryClient] = useState(
    () => new QueryClient({ defaultOptions: { queries: { staleTime: 60_000, retry: 1, refetchOnWindowFocus: false } } }),
  );
  const [override, setOverride] = useState<SelectedBranch | null>(null);
  const [branchOpen, setBranchOpen] = useState(false);
  const [catalogOpen, setCatalogOpen] = useState(false);

  // Tanlangan filial darhol ko‘rinsin (server yangi cookie bilan qayta chizguncha kutmaymiz).
  const branch = override ?? initialBranch;

  const setBranch = useCallback(
    (b: Omit<SelectedBranch, "chosen">) => {
      writeBranchCookie(b);
      setOverride({ ...b, chosen: true });
      queryClient.invalidateQueries();
      router.refresh();
    },
    [queryClient, router],
  );

  const value = useMemo<SiteCtx>(
    () => ({
      branch,
      setBranch,
      categories,
      settings,
      loggedIn,
      branchOpen,
      openBranch: () => setBranchOpen(true),
      closeBranch: () => setBranchOpen(false),
      catalogOpen,
      setCatalogOpen,
    }),
    [branch, setBranch, categories, settings, loggedIn, branchOpen, catalogOpen],
  );

  return (
    <QueryClientProvider client={queryClient}>
      <Ctx.Provider value={value}>{children}</Ctx.Provider>
    </QueryClientProvider>
  );
}
