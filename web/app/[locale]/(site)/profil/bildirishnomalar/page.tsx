import type { Metadata } from "next";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { accountApi, requireMe } from "@/lib/account-server";
import type { AppNotification } from "@/lib/api/types";
import { AccountFrame } from "@/components/account/AccountFrame";
import { NotificationList, ReadAll } from "@/components/account/Notifications";
import { EmptyState } from "@/components/catalog/States";

// S27b — Bildirishnomalar: GET /notifications (oxirgi 50 ta), o‘qilgan deb belgilash (tasdiq oynasi bilan; mobilda — sarlavha yonida ✓✓).
type P = { params: Promise<{ locale: string }> };

export async function generateMetadata({ params }: P): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale, namespace: "account" });
  return { title: t("notifications"), robots: { index: false, follow: false } };
}

export default async function NotificationsPage({ params }: P) {
  const { locale } = await params;
  setRequestLocale(locale);
  const here = "/profil/bildirishnomalar";
  const me = await requireMe(locale, here);
  const [t, data] = await Promise.all([
    getTranslations("account"),
    accountApi<{ items: AppNotification[]; unread_count: number }>("/notifications", locale, here),
  ]);
  const items = data?.items ?? [];
  const unread = data?.unread_count ?? 0;
  return (
    <AccountFrame
      me={me}
      active="notifications"
      title={t("notifications")}
      note={unread ? t("newCount", { count: unread }) : undefined}
      actions={unread ? <ReadAll variant="link" /> : undefined}
      titleAction={unread ? <ReadAll variant="icon" /> : undefined}
      testId="s27b"
    >
      {items.length ? (
        <NotificationList items={items} />
      ) : (
        <EmptyState kind="bell" title={t("noNotifications")} text={t("noNotificationsText")} />
      )}
    </AccountFrame>
  );
}
