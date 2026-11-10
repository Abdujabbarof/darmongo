"use client";

import { useTranslations } from "next-intl";
import { useState } from "react";
import { Link, useRouter } from "@/i18n/navigation";
import { apiFetch } from "@/lib/api/client";
import type { Prescription, Product } from "@/lib/api/types";
import { cart } from "@/lib/cart";
import { writeDraft } from "@/lib/checkout";
import { Button, buttonClass } from "@/components/ui/Button";
import { Icon } from "@/components/ui/Icon";

/** S25 «Hammasini savatga»: mavjud (sotuvdagi) mahsulotlar — 1 qadoqdan. */
export function AddAllFavorites({ items }: { items: Product[] }) {
  const t = useTranslations("account");
  const [added, setAdded] = useState<number | null>(null);
  const available = items.filter((p) => p.in_stock);
  return (
    <div className="flex flex-wrap items-center gap-x-4 gap-y-2">
      <Button
        kind="outline"
        className="w-full tab:w-60"
        disabled={available.length === 0}
        onClick={() => {
          for (const p of available) cart.add({ product_id: p.id, mode: "pack", qty: 1 });
          setAdded(available.length);
        }}
        data-testid="fav-add-all"
      >
        <Icon name="cart" size={18} />
        {t("addAllToCart")}
      </Button>
      {added !== null && (
        <p role="status" className="text-[13px] text-ink2" data-testid="fav-added">
          {t("addedToCart", { count: added })}{" "}
          <Link href="/savat" className="font-semibold text-primary-d underline underline-offset-2">
            {t("toCart")}
          </Link>
        </p>
      )}
    </div>
  );
}

/**
 * S26 «Dorini savatga qo‘shish»: har bir retsept qatoridan eng arzon sotuvdagi dori (`products[0]`) — `packs` qadoq.
 * E-retsept raqami rasmiylashtirish qoralamasiga yoziladi (S18 da maydon to‘ldirilgan bo‘ladi).
 */
export function PrescriptionToCart({ rx }: { rx: Prescription }) {
  const t = useTranslations("account");
  const router = useRouter();
  const lines = rx.items.map((it) => ({ it, p: it.products.find((p) => p.in_stock) ?? it.products[0] })).filter((x) => x.p);
  const first = lines[0]?.p;
  return (
    <div className="mt-4 flex flex-col gap-2.5 tab:flex-row tab:gap-3">
      <Button
        className="tab:w-[230px]"
        disabled={lines.length === 0}
        onClick={() => {
          for (const { it, p } of lines) cart.add({ product_id: p!.id, mode: "pack", qty: Math.max(1, it.packs) });
          writeDraft({ erx_id: rx.number });
          router.push("/savat");
        }}
        data-testid="rx-to-cart"
      >
        {t("rxToCart")}
      </Button>
      {first && (
        <Link href={`/mahsulot/${first.id}/filiallar`} className={buttonClass("outline", "md", "tab:w-[210px]")}>
          {t("rxWhere")}
        </Link>
      )}
    </div>
  );
}

/** S27b — bitta bildirishnomani o‘qilgan deb belgilash (bosilganda) va buyurtmaga o‘tish. */
export function useMarkRead() {
  const router = useRouter();
  return async (id: number, href?: string) => {
    await apiFetch(`/notifications/${id}/read`, { method: "POST" }).catch(() => undefined);
    if (href) router.push(href);
    else router.refresh();
  };
}
