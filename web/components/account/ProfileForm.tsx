"use client";

import { useLocale, useTranslations } from "next-intl";
import { useState, type FormEvent } from "react";
import { useRouter } from "@/i18n/navigation";
import { apiFetch } from "@/lib/api/client";
import type { Me } from "@/lib/api/types";
import { cn } from "@/lib/cn";
import { formatPhone } from "@/lib/format";
import { assignWithLocale } from "@/lib/locale-nav";
import { Button } from "@/components/ui/Button";
import { Field, Segment } from "@/components/ui/Controls";
import { Icon } from "@/components/ui/Icon";

/** Til almashganda sayt shu tilga o‘tadi. */
export function goLocale(lang: "uz" | "ru", path: string) {
  assignWithLocale(lang, path);
}

/**
 * S22 «Shaxsiy ma’lumotlar»: ism, telefon (o‘zgartirilmaydi), til → PATCH /me.
 * Mobilda profil kartasi; qalam bosilganda shakl ochiladi.
 */
export function ProfileForm({ me }: { me: Me }) {
  const t = useTranslations("account");
  const locale = useLocale();
  const router = useRouter();
  const [name, setName] = useState(me.name);
  const [lang, setLang] = useState<"uz" | "ru">(locale === "ru" ? "ru" : "uz");
  const [editing, setEditing] = useState(false);
  const [busy, setBusy] = useState(false);
  const [msg, setMsg] = useState<{ ok: boolean; text: string } | null>(null);
  const [err, setErr] = useState<string | null>(null);

  async function save(e: FormEvent) {
    e.preventDefault();
    const n = name.trim();
    if (n.length < 1 || n.length > 60) {
      setErr(t("nameRequired"));
      return;
    }
    setErr(null);
    setMsg(null);
    setBusy(true);
    try {
      await apiFetch("/me", { method: "PATCH", json: { name: n, lang } });
      if (lang !== locale) return goLocale(lang, "/profil");
      setMsg({ ok: true, text: t("saved") });
      setEditing(false);
      router.refresh();
    } catch {
      setMsg({ ok: false, text: t("saveFailed") });
    } finally {
      setBusy(false);
    }
  }

  return (
    <>
      <div className="flex items-center gap-4 rounded-[22px] bg-neutral py-[18px] pl-5 pr-2 tab:hidden">
        <span aria-hidden className="flex size-12 shrink-0 items-center justify-center rounded-full bg-soft text-lg font-semibold text-primary-d">
          {me.name.trim().charAt(0).toUpperCase() || <Icon name="user" size={20} />}
        </span>
        <div className="min-w-0 flex-1">
          <p className="truncate text-[17px] font-semibold">{me.name || t("noName")}</p>
          <p className="text-[13px] text-ink2">{formatPhone(me.phone)}</p>
        </div>
        <button
          type="button"
          onClick={() => setEditing((v) => !v)}
          aria-expanded={editing}
          aria-controls="profile-form"
          aria-label={t("editProfile")}
          className="flex size-11 items-center justify-center rounded-full text-ink2 hover:bg-white"
        >
          <Icon name={editing ? "close" : "edit"} size={18} />
        </button>
      </div>
      {msg && !editing && (
        <p role="status" className={cn("mt-3 text-[13px] tab:hidden", msg.ok ? "text-primary-d" : "text-danger")}>
          {msg.text}
        </p>
      )}

      <form
        id="profile-form"
        onSubmit={save}
        noValidate
        className={cn("rounded-3xl border border-line bg-white p-5 tab:p-7", editing ? "mt-4 tab:mt-0" : "max-tab:hidden")}
        aria-labelledby="profile-title"
        data-testid="profile-form"
      >
        <h2 id="profile-title" className="text-xl font-semibold">
          {t("personal")}
        </h2>
        <div className="mt-5 grid grid-cols-1 gap-x-4 gap-y-4 tab:grid-cols-2">
          <Field label={t("name")} value={name} onChange={(e) => setName(e.target.value)} maxLength={60} autoComplete="given-name" error={err ?? undefined} data-testid="profile-name" />
          <Field label={t("phone")} value={formatPhone(me.phone)} readOnly hint={<span className="text-ink3">{t("phoneHint")}</span>} inputClassName="text-ink2" />
        </div>
        <p className="mt-4 text-[13px] font-semibold text-ink2">{t("lang")}</p>
        <Segment<"uz" | "ru">
          value={lang}
          onChange={setLang}
          label={t("lang")}
          className="mt-2 max-w-[320px]"
          items={[
            { value: "uz", label: "O‘zbekcha" },
            { value: "ru", label: "Русский" },
          ]}
        />
        <div className="mt-7 flex flex-wrap items-center gap-4">
          <Button type="submit" size="lg" className="w-full tab:w-[180px]" disabled={busy} data-testid="profile-save">
            {t("save")}
          </Button>
          {msg && (
            <p role="status" className={cn("text-[13px]", msg.ok ? "text-primary-d" : "text-danger")} data-testid="profile-msg">
              {msg.text}
            </p>
          )}
        </div>
      </form>
    </>
  );
}
