import { getTranslations } from "next-intl/server";
import { Link } from "@/i18n/navigation";
import { telHref } from "@/lib/format";
import { Icon } from "@/components/ui/Icon";
import { Logo } from "@/components/ui/Logo";

// Rasmiylashtirish header’i (S16–S19): chalg‘ituvchi menyular yo‘q — logotip, sarlavha va yordam telefoni.
export async function CheckoutHeader({ phone, backHref = "/savat" }: { phone?: string; backHref?: string }) {
  const t = await getTranslations("checkoutHeader");
  const tc = await getTranslations("common");
  return (
    <header className="border-b border-line bg-white">
      <div className="container-dg flex h-14 items-center tab:hidden">
        <Link href={backHref} aria-label={tc("back")} className="-ml-2.5 flex size-11 items-center justify-center rounded-full hover:bg-neutral">
          <Icon name="chev-l" size={20} />
        </Link>
        <p className="flex-1 text-center text-base font-bold">{t("title")}</p>
        {phone ? (
          <a href={telHref(phone)} aria-label={t("help", { phone })} className="-mr-2.5 flex size-11 items-center justify-center rounded-full hover:bg-neutral">
            <Icon name="phone" size={20} />
          </a>
        ) : (
          <span className="size-11" />
        )}
      </div>
      <div className="container-dg hidden h-[72px] items-center tab:grid tab:grid-cols-[1fr_auto_1fr]">
        <Link href="/" aria-label="DarmonGo — bosh sahifa" className="flex items-center justify-self-start">
          <Logo height={24} />
        </Link>
        <p className="text-[13px] text-ink2">{t("secure")}</p>
        {phone && (
          <a href={telHref(phone)} className="justify-self-end text-sm font-bold">
            {t("help", { phone })}
          </a>
        )}
      </div>
    </header>
  );
}
