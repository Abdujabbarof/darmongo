import { requireStaff, scopeBranchId } from "@/lib/admin-server";
import { apiOr } from "@/lib/api/server";
import type { AdminBranch } from "@/lib/api/admin-types";
import { AdminProvider } from "@/components/admin/AdminProvider";
import { AdminShell } from "@/components/admin/AdminShell";

// Admin qobig‘i: kirgan xodim (GET /admin/me), filiallar ro‘yxati (filial xodimiga — faqat o‘zi) va tanlangan filial.
export default async function PanelLayout({ children }: { children: React.ReactNode }) {
  const me = await requireStaff();
  const [branchId, list] = await Promise.all([scopeBranchId(me), apiOr<{ items: AdminBranch[] }>("/admin/branches", { items: [] }, { auth: "staff" })]);
  return (
    <AdminProvider me={me} branches={list.items} branchId={branchId}>
      <AdminShell>{children}</AdminShell>
    </AdminProvider>
  );
}
