import "server-only";
import { cookies } from "next/headers";
import { apiOr } from "./api/server";
import type { Branch } from "./api/types";
import { decodeBranchCookie, type SelectedBranch } from "./branch";
import { COOKIE_BRANCH, DEFAULT_BRANCH_CODE } from "./constants";

export async function getBranches(): Promise<Branch[]> {
  const r = await apiOr<{ items: Branch[] }>("/branches", { items: [] }, { revalidate: 300 });
  return r.items;
}

/** Joriy filial: cookie bo‘lsa — o‘sha; bo‘lmasa DG-01 (birinchi tashrif, «Filialni tanlang»). */
export async function getCurrentBranch(): Promise<SelectedBranch | null> {
  const jar = await cookies();
  const fromCookie = decodeBranchCookie(jar.get(COOKIE_BRANCH)?.value);
  if (fromCookie) return fromCookie;
  const items = await getBranches();
  const def = items.find((b) => b.code === DEFAULT_BRANCH_CODE && b.status === "active") ?? items.find((b) => b.status === "active");
  if (!def) return null;
  return { id: def.id, name: def.name, is247: def.is_24_7, chosen: false, mode: "pickup" };
}
