"use client";

import { useLocale, useTranslations } from "next-intl";
import { useState } from "react";
import { apiFetch } from "@/lib/api/client";
import type { Me } from "@/lib/api/types";
import { cn } from "@/lib/cn";
import { Segment } from "@/components/ui/Controls";
import { LogoutButton } from "./LogoutButton";
import { goLocale } from "./ProfileForm";

type Key = keyof Me["settings"];

/** Almashtirgich (core.py `toggle`): 40×24, yoqilganda firuza. */
export function Toggle({ on, onChange, label, describedBy, testId }: { on: boolean; onChange: (v: boolean) => void; label: string; describedBy?: string; testId?: string }) {
  return (
    <button
      type="button"
      role="switch"
      aria-checked={on}
      aria-label={label}
      aria-describedby={describedBy}
      onClick={() => onChange(!on)}
      data-testid={testId}
      className="flex size-11 shrink-0 items-center justify-center rounded-full"
    >
      <span className={cn("relative h-6 w-10 rounded-full transition-colors", on ? "bg-primary" : "bg-line2")}>
        <span className={cn("absolute top-[3px] size-[18px] rounded-full bg-white shadow-sm transition-[left]", on ? "left-[19px]" : "left-[3px]")} />
      </span>
    </button>
  );
}

/** S27c — til (PATCH /me, sayt shu tilga o‘tadi), bildirishnomalar (PATCH /me/settings, darhol saqlanadi), chiqish. */
export function SettingsForm({ me }: { me: Me }) {
  const t = useTranslations("account");
  const locale = useLocale();
  const [s, setS] = useState(me.settings);
  const [err, setErr] = useState(false);
  const [lang, setLang] = useState<"uz" | "ru">(locale === "ru" ? "ru" : "uz");

  async function changeLang(v: "uz" | "ru") {
    setLang(v);
    try {
      await apiFetch("/me", { method: "PATCH", json: { lang: v } });
      goLocale(v, "/profil/sozlamalar");
    } catch {
      setLang(lang);
      setErr(true);
    }
  }

  async function toggle(k: Key, v: boolean) {
    setErr(false);
    setS((x) => ({ ...x, [k]: v }));
    try {
      await apiFetch("/me/settings", { method: "PATCH", json: { [k]: v } });
    } catch {
      setS((x) => ({ ...x, [k]: !v }));
      setErr(true);
    }
  }

  const rows: { k: Key; title: string; sub: string }[] = [
    { k: "notify_sms", title: t("setSms"), sub: t("setSmsSub") },
    { k: "notify_push", title: t("setPush"), sub: t("setPushSub") },
    { k: "marketing_opt_in", title: t("setMarketing"), sub: t("setMarketingSub") },
  ];

  return (
    <div data-testid="settings">
      <h2 className="text-lg font-semibold">{t("lang")}</h2>
      <Segment<"uz" | "ru">
        value={lang}
        onChange={changeLang}
        label={t("lang")}
        size="lg"
        className="mt-3 max-w-[340px]"
        testId="settings-lang"
        items={[
          { value: "uz", label: "O‘zbekcha" },
          { value: "ru", label: "Русский" },
        ]}
      />
      <h2 className="mt-8 text-lg font-semibold">{t("notifications")}</h2>
      <ul className="mt-3 flex flex-col gap-3">
        {rows.map((r) => (
          <li key={r.k} className="flex items-center gap-4 rounded-[18px] bg-neutral py-3.5 pl-5 pr-3">
            <div className="min-w-0 flex-1">
              <p className="text-[15px] font-semibold">{r.title}</p>
              <p id={`${r.k}-sub`} className="mt-1 text-[13px] text-ink2">
                {r.sub}
              </p>
            </div>
            <Toggle on={s[r.k]} onChange={(v) => toggle(r.k, v)} label={r.title} describedBy={`${r.k}-sub`} testId={`toggle-${r.k}`} />
          </li>
        ))}
      </ul>
      {err && (
        <p role="alert" className="mt-3 text-[13px] text-danger">
          {t("saveFailed")}
        </p>
      )}
      <LogoutButton variant="button" className="mt-8 w-full" />
    </div>
  );
}
