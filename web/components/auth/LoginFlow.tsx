"use client";

import { useLocale, useTranslations } from "next-intl";
import { useEffect, useRef, useState, type FormEvent } from "react";
import { Link } from "@/i18n/navigation";
import { apiFetch, ClientApiError } from "@/lib/api/client";
import { formatPhone, isValidPhone, phoneDigits } from "@/lib/checkout";
import { cn } from "@/lib/cn";
import { assignWithLocale } from "@/lib/locale-nav";
import { Button } from "@/components/ui/Button";
import { Checkbox, Field, Segment } from "@/components/ui/Controls";
import { Icon } from "@/components/ui/Icon";

type Step = "phone" | "code" | "profile";
const RESEND = 60;

/** Kirish yo‘naltirishi: to‘liq yuklash — server qobig‘i (loggedIn, header) yangi cookie bilan chiziladi. */
function go(next: string, locale: string) {
  assignWithLocale(locale, next);
}

/**
 * S21 → S21b → S21c: telefon → SMS kod (POST /auth/otp/request, BFF /api/auth/otp/verify — token httpOnly cookie’da)
 * → yangi yoki ismsiz mijozga «Tanishib olaylik» (PATCH /me, PATCH /me/settings).
 */
export function LoginFlow({ next }: { next: string }) {
  const t = useTranslations("login");
  const locale = useLocale();
  const [step, setStep] = useState<Step>("phone");
  const [phone, setPhone] = useState("");
  const [terms, setTerms] = useState(true);
  const [code, setCode] = useState(["", "", "", ""]);
  const [left, setLeft] = useState(0);
  const [error, setError] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);
  const [name, setName] = useState("");
  const [lang, setLang] = useState<"uz" | "ru">(locale === "ru" ? "ru" : "uz");
  const [marketing, setMarketing] = useState(false);
  const boxes = useRef<(HTMLInputElement | null)[]>([]);

  useEffect(() => {
    if (left <= 0) return;
    const id = setTimeout(() => setLeft((v) => v - 1), 1000);
    return () => clearTimeout(id);
  }, [left]);

  const e164 = `+998${phoneDigits(phone)}`;

  const failText = (e: unknown) => {
    const c = e instanceof ClientApiError ? e.code : "network_error";
    if (c === "otp_invalid") return t("codeWrong");
    if (c === "terms_required") return t("termsRequired");
    if (c === "rate_limited") return t("rateLimited");
    if (c === "validation_error") return t("phoneInvalid");
    return t("networkError");
  };

  async function requestCode(e?: FormEvent) {
    e?.preventDefault();
    setError(null);
    if (!isValidPhone(phone)) return setError(t("phoneInvalid"));
    if (!terms) return setError(t("termsRequired"));
    setBusy(true);
    try {
      await apiFetch("/auth/otp/request", { method: "POST", json: { phone: e164 } });
      setStep("code");
      setCode(["", "", "", ""]);
      setLeft(RESEND);
      setTimeout(() => boxes.current[0]?.focus(), 0);
    } catch (err) {
      setError(failText(err));
    } finally {
      setBusy(false);
    }
  }

  async function verify(digits = code) {
    const c = digits.join("");
    if (c.length !== 4) return setError(t("codeIncomplete"));
    setError(null);
    setBusy(true);
    try {
      const res = await fetch("/api/auth/otp/verify", {
        method: "POST",
        headers: { "content-type": "application/json" },
        body: JSON.stringify({ phone: e164, code: c, lang: locale, accept_terms: terms }),
      });
      const data = (await res.json().catch(() => ({}))) as { error?: string; profile_complete?: boolean; customer?: { name?: string } };
      if (!res.ok) throw new ClientApiError(res.status, data.error ?? "unknown", "");
      if (data.profile_complete && data.customer?.name) return go(next, locale);
      setName(data.customer?.name ?? "");
      setStep("profile");
      setBusy(false);
    } catch (err) {
      setBusy(false);
      setError(failText(err));
      setCode(["", "", "", ""]);
      boxes.current[0]?.focus();
    }
  }

  async function saveProfile(e: FormEvent) {
    e.preventDefault();
    const n = name.trim();
    if (n.length < 1 || n.length > 60) return setError(t("nameRequired"));
    setError(null);
    setBusy(true);
    try {
      await apiFetch("/me", { method: "PATCH", json: { name: n, lang } });
      if (marketing) await apiFetch("/me/settings", { method: "PATCH", json: { marketing_opt_in: true } });
      go(next, lang);
    } catch (err) {
      setBusy(false);
      setError(failText(err));
    }
  }

  const setDigit = (i: number, v: string) => {
    const d = v.replace(/\D/g, "");
    if (d.length > 1) {
      // Kod butunlay qo‘yildi (SMS’dan nusxa)
      const arr = d.slice(0, 4).padEnd(4, " ").split("").map((x) => x.trim());
      setCode(arr);
      boxes.current[Math.min(3, d.length)]?.focus();
      if (d.length >= 4) void verify(arr);
      return;
    }
    const arr = [...code];
    arr[i] = d;
    setCode(arr);
    setError(null);
    if (d && i < 3) boxes.current[i + 1]?.focus();
    if (d && i === 3 && arr.every(Boolean)) void verify(arr);
  };

  const err = error && (
    <p role="alert" className="mt-3 flex items-start gap-2 text-[13px] text-danger" data-testid="login-error">
      <Icon name="alert" size={16} className="mt-0.5 shrink-0" />
      {error}
    </p>
  );

  if (step === "phone") {
    return (
      <form onSubmit={requestCode} noValidate data-testid="login-phone">
        <h1 className="mt-6 text-[26px] font-extrabold leading-8">{t("title")}</h1>
        <p className="mt-1 text-sm text-ink2">{t("subtitle")}</p>
        <label htmlFor="phone" className="mt-5 block text-[13px] font-semibold text-ink2">
          {t("phone")}
        </label>
        <div className={cn("mt-2.5 flex h-12 items-center rounded-[14px] border bg-white tab:h-[54px]", error ? "border-danger" : "border-line2 focus-within:border-primary-d")}>
          <span className="pl-[18px] pr-4 text-base font-semibold">+998</span>
          <span className="h-[26px] w-px bg-line2" aria-hidden />
          <input
            id="phone"
            type="tel"
            inputMode="tel"
            autoComplete="tel-national"
            value={phone}
            onChange={(e) => setPhone(formatPhone(e.target.value).replace(/^\+998 ?/, ""))}
            placeholder="90 123-45-67"
            className="h-full min-w-0 flex-1 rounded-r-[14px] bg-transparent px-4 text-base outline-none placeholder:text-ink3"
            data-autofocus
          />
        </div>
        <Checkbox checked={terms} onChange={setTerms} className="mt-5 items-start text-ink2">
          {t.rich("terms", {
            offer: (c) => (
              <Link href="/sahifa/offer" className="underline underline-offset-2 hover:text-ink">
                {c}
              </Link>
            ),
          })}
        </Checkbox>
        {err}
        <Button type="submit" size="lg" className="mt-5 w-full" disabled={busy} data-testid="login-request">
          {t("getCode")}
        </Button>
        <p className="mt-5 text-[13px] leading-[18px] text-ink2">{t("autoRegister")}</p>
      </form>
    );
  }

  if (step === "code") {
    const mm = Math.floor(left / 60);
    const ss = String(left % 60).padStart(2, "0");
    return (
      <form
        onSubmit={(e) => {
          e.preventDefault();
          void verify();
        }}
        noValidate
        data-testid="login-code"
      >
        <button type="button" onClick={() => setStep("phone")} className="-ml-1 flex min-h-11 items-center gap-1 text-[13px] text-ink2 hover:text-ink">
          <Icon name="chev-l" size={16} />
          {t("back")}
        </button>
        <h1 className="mt-2 text-[26px] font-extrabold leading-8">{t("codeTitle")}</h1>
        <p className="mt-1 text-sm text-ink2">{t("codeSent", { phone: formatPhone(phone) })}</p>
        <button type="button" onClick={() => setStep("phone")} className="mt-1 min-h-11 text-sm font-semibold text-primary-d underline underline-offset-2">
          {t("changePhone")}
        </button>
        <fieldset className="mt-3">
          <legend className="sr-only">{t("codeLegend")}</legend>
          {/* Kod kataklari markazda (foydalanuvchi talabi, jurnal W-55) — S19 dagi olish kodi kabi */}
          <div className="flex justify-center gap-3">
            {code.map((d, i) => (
              <input
                key={i}
                ref={(el) => {
                  boxes.current[i] = el;
                }}
                value={d}
                onChange={(e) => setDigit(i, e.target.value)}
                onKeyDown={(e) => {
                  if (e.key === "Backspace" && !code[i] && i > 0) boxes.current[i - 1]?.focus();
                }}
                inputMode="numeric"
                autoComplete={i === 0 ? "one-time-code" : "off"}
                maxLength={i === 0 ? 4 : 1}
                aria-label={t("digit", { n: i + 1 })}
                className={cn(
                  "h-16 w-full max-w-[60px] rounded-2xl border bg-white text-center text-2xl font-semibold outline-none focus:border-2 focus:border-primary tab:h-[72px] tab:max-w-[68px] tab:text-[28px]",
                  error ? "border-danger" : "border-line2",
                )}
              />
            ))}
          </div>
        </fieldset>
        {err}
        {left > 0 ? (
          <p className="mt-6 text-sm text-ink3">{t("resendIn", { time: `${mm}:${ss}` })}</p>
        ) : (
          <button type="button" onClick={() => requestCode()} className="mt-4 min-h-11 text-sm font-semibold text-primary-d underline underline-offset-2">
            {t("resend")}
          </button>
        )}
        <Button type="submit" size="lg" className="mt-4 w-full" disabled={busy} data-testid="login-verify">
          {t("confirm")}
        </Button>
        <p className="mt-5 text-[13px] text-ink2">{t("noCode")}</p>
      </form>
    );
  }

  return (
    <form onSubmit={saveProfile} noValidate data-testid="login-profile">
      <h1 className="mt-6 text-[26px] font-extrabold leading-8">{t("profileTitle")}</h1>
      <p className="mt-1 text-sm text-ink2">{t("profileText")}</p>
      <Field className="mt-6" label={t("name")} placeholder={t("namePlaceholder")} value={name} onChange={(e) => setName(e.target.value)} autoComplete="given-name" maxLength={60} data-autofocus />
      <p className="mt-6 text-[13px] font-semibold text-ink2">{t("langLabel")}</p>
      <Segment<"uz" | "ru">
        value={lang}
        onChange={setLang}
        label={t("langLabel")}
        size="lg"
        className="mt-3"
        items={[
          { value: "uz", label: "O‘zbekcha" },
          { value: "ru", label: "Русский" },
        ]}
      />
      <Checkbox checked={marketing} onChange={setMarketing} className="mt-6 items-start text-ink2">
        {t("marketing")}
      </Checkbox>
      {err}
      <Button type="submit" size="lg" className="mt-5 w-full" disabled={busy} data-testid="login-profile-save">
        {t("continue")}
      </Button>
    </form>
  );
}
