"use client";

import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { useRouter } from "next/navigation";
import { createContext, useCallback, useContext, useMemo, useState, type ReactNode } from "react";
import type { AdminBranch, Staff } from "@/lib/api/admin-types";
import { writeAdminBranch } from "@/lib/admin";

type AdminCtx = {
  me: Staff;
  isSuper: boolean;
  /** Filiallar (filial xodimi uchun — faqat o‘zi). */
  branches: AdminBranch[];
  /** Tepada tanlangan filial: 0 — barcha filiallar (faqat Super Admin). */
  branchId: number;
  setBranchId: (id: number) => void;
};

const Ctx = createContext<AdminCtx | null>(null);

export function useAdmin(): AdminCtx {
  const v = useContext(Ctx);
  if (!v) throw new Error("useAdmin — AdminProvider ichida ishlatilishi kerak");
  return v;
}

export function AdminProvider({ me, branches, branchId: initial, children }: { me: Staff; branches: AdminBranch[]; branchId: number; children: ReactNode }) {
  const router = useRouter();
  const [queryClient] = useState(() => new QueryClient({ defaultOptions: { queries: { staleTime: 15_000, retry: 1, refetchOnWindowFocus: false } } }));
  const [branchId, setState] = useState(initial);

  const setBranchId = useCallback(
    (id: number) => {
      writeAdminBranch(id);
      setState(id);
      queryClient.invalidateQueries();
      router.refresh();
    },
    [queryClient, router],
  );

  const value = useMemo<AdminCtx>(
    () => ({ me, isSuper: me.role === "super_admin", branches, branchId: me.role === "super_admin" ? branchId : (me.branch_id ?? 0), setBranchId }),
    [me, branches, branchId, setBranchId],
  );

  return (
    <QueryClientProvider client={queryClient}>
      <Ctx.Provider value={value}>{children}</Ctx.Provider>
    </QueryClientProvider>
  );
}
