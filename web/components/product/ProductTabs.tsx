"use client";

import { useTranslations } from "next-intl";
import { useState } from "react";
import { Link } from "@/i18n/navigation";
import { cn } from "@/lib/cn";
import { Icon } from "@/components/ui/Icon";

export type InfoSection = { id: string; title: string; body: string };

/**
 * S13 tablar: Tavsif / Yo‘riqnoma / Analoglar N / Filiallarda N (Sharhlar — D-56, yashirin).
 * ≥ 600 px — tablar (yo‘riqnomada chap mundarija, ≥ 1024), < 600 px — yig‘iladigan bo‘limlar.
 * Bo‘sh matnli bo‘limlar ko‘rsatilmaydi (soxta matn yo‘q).
 */
export function ProductTabs({
  description,
  instruction,
  analogs,
  branchesHref,
  branches,
}: {
  description: string;
  instruction: InfoSection[];
  analogs: number;
  branchesHref: string;
  branches: number;
}) {
  const t = useTranslations("pdp");
  const panels = [
    ...(description ? [{ id: "description", label: t("tabDescription") }] : []),
    ...(instruction.length ? [{ id: "instruction", label: t("tabInstruction") }] : []),
  ];
  const [active, setActive] = useState(panels[0]?.id ?? "");
  const [toc, setToc] = useState(instruction[0]?.id ?? "");

  const tabLink = "flex h-11 items-center whitespace-nowrap border-b-2 border-transparent text-base text-ink2 hover:text-ink";

  const instructionBody = (withToc: boolean) => (
    <div className={cn(withToc && "desk:grid desk:grid-cols-[250px_1fr] desk:gap-10")}>
      {withToc && (
        <nav aria-label={t("toc")} className="hidden self-start rounded-[18px] bg-neutral px-5 py-4 desk:sticky desk:top-24 desk:block">
          <ul className="space-y-1">
            {instruction.map((s) => (
              <li key={s.id}>
                <a
                  href={`#${s.id}`}
                  onClick={() => setToc(s.id)}
                  aria-current={toc === s.id ? "true" : undefined}
                  className={cn("flex min-h-9 items-center text-sm", toc === s.id ? "font-bold text-primary-d" : "text-ink2 hover:text-ink")}
                >
                  {s.title}
                </a>
              </li>
            ))}
          </ul>
        </nav>
      )}
      <div className="max-w-[820px] space-y-7">
        {instruction.map((s) => (
          <section key={s.id} id={withToc ? s.id : undefined} className="scroll-mt-24">
            <h3 className="text-lg font-bold">{s.title}</h3>
            <p className="mt-2 whitespace-pre-line text-sm leading-[22px] text-ink2">{s.body}</p>
          </section>
        ))}
      </div>
    </div>
  );

  return (
    <div id="info" className="scroll-mt-24">
      {/* ≥ 600 px — tablar */}
      <div className="hidden tab:block">
        <div className="no-scrollbar flex gap-8 overflow-x-auto border-b border-line">
          <div role="tablist" aria-label={t("tabsAria")} className="flex gap-8">
            {panels.map((p) => (
              <button
                key={p.id}
                type="button"
                role="tab"
                id={`tab-${p.id}`}
                aria-selected={active === p.id}
                aria-controls={`panel-${p.id}`}
                onClick={() => setActive(p.id)}
                className={cn(tabLink, active === p.id && "border-primary font-bold text-ink")}
              >
                {p.label}
              </button>
            ))}
          </div>
          {analogs > 0 && (
            <a href="#analogs" className={tabLink}>
              {t("tabAnalogs")}&nbsp;<span className="text-ink3">{analogs}</span>
            </a>
          )}
          {branches > 0 && (
            <Link href={branchesHref} className={tabLink}>
              {t("tabBranches")}&nbsp;<span className="text-ink3">{branches}</span>
            </Link>
          )}
        </div>
        {panels.map((p) => (
          <div key={p.id} role="tabpanel" id={`panel-${p.id}`} aria-labelledby={`tab-${p.id}`} hidden={active !== p.id} className="pt-6">
            {p.id === "description" ? (
              <p className="max-w-[820px] whitespace-pre-line text-sm leading-[22px] text-ink2">{description}</p>
            ) : (
              instructionBody(true)
            )}
          </div>
        ))}
      </div>

      {/* < 600 px — yig‘iladigan bo‘limlar */}
      <div className="border-t border-line tab:hidden">
        {panels.map((p) => (
          <details key={p.id} className="group border-b border-line">
            <summary className="flex min-h-14 cursor-pointer list-none items-center justify-between text-base font-bold [&::-webkit-details-marker]:hidden">
              {p.label}
              <Icon name="chev-d" size={16} className="text-ink2 transition-transform group-open:rotate-180" />
            </summary>
            <div className="pb-5">
              {p.id === "description" ? <p className="whitespace-pre-line text-sm leading-[22px] text-ink2">{description}</p> : instructionBody(false)}
            </div>
          </details>
        ))}
        {analogs > 0 && (
          <a href="#analogs" className="flex min-h-14 items-center justify-between border-b border-line text-base font-bold">
            {t("tabAnalogs")} {analogs}
            <Icon name="chev-r" size={16} className="text-ink2" />
          </a>
        )}
        {branches > 0 && (
          <Link href={branchesHref} className="flex min-h-14 items-center justify-between border-b border-line text-base font-bold">
            {t("tabBranches")} {branches}
            <Icon name="chev-r" size={16} className="text-ink2" />
          </Link>
        )}
      </div>
    </div>
  );
}
