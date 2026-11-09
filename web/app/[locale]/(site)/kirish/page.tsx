import type { Metadata } from "next";
import { cookies } from "next/headers";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { redirect } from "@/i18n/navigation";
import { COOKIE_CUSTOMER } from "@/lib/constants";
import { safeNext } from "@/lib/next-path";
import { LoginFlow } from "@/components/auth/LoginFlow";
import { Icon, type IconName } from "@/components/ui/Icon";
import { Logo } from "@/components/ui/Logo";

// S21 / S21b / S21c — kirish yoki ro‘yxatdan o‘tish (bitta oqim). Kirgan mijoz — darhol `next` ga.
type P = { params: Promise<{ locale: string }>; searchParams: Promise<Record<string, string | string[] | undefined>> };

export async function generateMetadata({ params }: P): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale, namespace: "login" });
  return { title: t("metaTitle"), robots: { index: false, follow: false } };
}

export default async function LoginPage({ params, searchParams }: P) {
  const { locale } = await params;
  setRequestLocale(locale);
  const next = safeNext((await searchParams).next);
  if ((await cookies()).has(COOKIE_CUSTOMER)) redirect({ href: next, locale });
  const t = await getTranslations("login");
  const perks: { icon: IconName; text: string }[] = [
    { icon: "pin", text: t("perk1") },
    { icon: "clock", text: t("perk2") },
    { icon: "doc", text: t("perk3") },
  ];
  return (
    <div className="tab:bg-neutral">
      <div className="container-dg flex justify-center gap-8 py-7 tab:py-16">
        <aside className="bg-banner hidden w-[480px] shrink-0 flex-col rounded-[28px] p-10 desk:flex">
          <Logo variant="ink" height={30} />
          <p className="mt-14 text-[44px] font-extrabold leading-[50px]">{t("brandTitle")}</p>
          <p className="mt-3 text-base leading-[22px]">{t("brandText")}</p>
          <ul className="mt-8 space-y-4">
            {perks.map((p) => (
              <li key={p.icon} className="flex items-center gap-3.5 text-[15px] font-medium">
                <span className="flex size-11 items-center justify-center rounded-full bg-white text-primary-d">
                  <Icon name={p.icon} size={20} />
                </span>
                {p.text}
              </li>
            ))}
          </ul>
        </aside>
        <div className="w-full max-w-[440px] rounded-[28px] bg-white tab:min-h-[560px] tab:p-9">
          <LoginFlow next={next} />
        </div>
      </div>
    </div>
  );
}
