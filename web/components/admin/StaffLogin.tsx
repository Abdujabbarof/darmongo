"use client";

import { useTranslations } from "next-intl";
import { useState, type FormEvent } from "react";
import type { Staff } from "@/lib/api/admin-types";
import { Button } from "@/components/ui/Button";
import { Checkbox, Field } from "@/components/ui/Controls";

/** A01: login + parol → BFF /api/auth/admin/login (token httpOnly cookie’da). Super Admin → Dashboard, filial xodimi → Buyurtmalar. */
export function StaffLogin() {
  const t = useTranslations("admin");
  const [username, setUsername] = useState("");
  const [password, setPassword] = useState("");
  const [remember, setRemember] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);

  async function submit(e: FormEvent) {
    e.preventDefault();
    if (!username.trim() || !password) {
      setError(t("loginRequired"));
      return;
    }
    setBusy(true);
    setError(null);
    try {
      const r = await fetch("/api/auth/admin/login", {
        method: "POST",
        headers: { "content-type": "application/json" },
        body: JSON.stringify({ username: username.trim(), password, remember }),
      });
      if (!r.ok) {
        setError(r.status === 401 ? t("loginInvalid") : t("loginFailed"));
        setBusy(false);
        return;
      }
      const { user } = (await r.json()) as { user: Staff };
      window.location.assign(user.role === "super_admin" ? "/admin" : "/admin/buyurtmalar");
    } catch {
      setError(t("loginFailed"));
      setBusy(false);
    }
  }

  return (
    <form onSubmit={submit} noValidate className="w-full rounded-[28px] bg-white px-5 pb-8 pt-9 tab:px-9 tab:pt-10" data-testid="staff-login">
      <h1 className="text-[22px] font-extrabold leading-tight tracking-[-0.02em] tab:text-[26px]">{t("loginTitle")}</h1>
      <p className="mt-2 text-sm text-ink2">{t("loginSub")}</p>
      <div className="mt-7 flex flex-col gap-[18px]">
        <Field label={t("login")} name="username" autoComplete="username" value={username} onChange={(e) => setUsername(e.target.value)} data-testid="login-username" />
        <Field
          label={t("password")}
          name="password"
          type="password"
          autoComplete="current-password"
          value={password}
          onChange={(e) => setPassword(e.target.value)}
          data-testid="login-password"
        />
      </div>
      <Checkbox checked={remember} onChange={setRemember} className="mt-3 text-ink2">
        {t("remember")}
      </Checkbox>
      {error && (
        <p role="alert" className="mt-3 rounded-[14px] bg-danger-t px-4 py-3 text-[13px] text-danger" data-testid="login-error">
          {error}
        </p>
      )}
      <Button type="submit" size="lg" className="mt-4 w-full text-base" disabled={busy} data-testid="login-submit">
        {t("loginSubmit")}
      </Button>
      <p className="mt-5 text-xs leading-[17px] text-ink2">{t("loginNote")}</p>
    </form>
  );
}
