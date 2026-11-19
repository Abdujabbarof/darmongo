"use client";

import { useMutation } from "@tanstack/react-query";
import { useTranslations } from "next-intl";
import { useId, useState } from "react";
import { z } from "zod";
import { apiFetch, ClientApiError } from "@/lib/api/client";
import { cn } from "@/lib/cn";
import { Button } from "@/components/ui/Button";
import { Icon } from "@/components/ui/Icon";
import { Map } from "@/components/site/Map";
import type { MapPin } from "@/components/site/MapView";

export function BranchesMap({ pins, label }: { pins: MapPin[]; label: string }) {
  return <Map pins={pins} label={label} className="rounded-2xl" />;
}

const TOPICS = ["order", "quality", "delivery", "partnership", "other"] as const;
type Topic = (typeof TOPICS)[number];
type Field = "name" | "phone" | "topic" | "message" | "consent";

/** +998 XX XXX-XX-XX ko‘rinishiga keltirish (faqat 9 ta raqam). */
function formatPhone(digits: string) {
  const d = digits.slice(0, 9);
  const parts = [d.slice(0, 2), d.slice(2, 5), d.slice(5, 7), d.slice(7, 9)];
  let out = parts[0];
  if (parts[1]) out += ` ${parts[1]}`;
  if (parts[2]) out += `-${parts[2]}`;
  if (parts[3]) out += `-${parts[3]}`;
  return out;
}

const fieldCls = "w-full rounded-xl border bg-white px-4 text-sm outline-none placeholder:text-ink3";
// Bir qatorli maydon: mobil 44 px, planshet va desktop 48 px
const inputCls = `${fieldCls} h-11 tab:h-12`;
// Ramka rangi: xato bo‘lsa — fokusda ham qizil; aks holda kulrang, fokusda ko‘k
const edge = (bad?: unknown) => (bad ? "border-danger" : "border-line2 focus:border-primary-d");

export function ContactForm() {
  const t = useTranslations("contacts");
  const id = useId();
  const [name, setName] = useState("");
  const [phone, setPhone] = useState("");
  const [topic, setTopic] = useState<Topic | "">("");
  const [order, setOrder] = useState("");
  const [message, setMessage] = useState("");
  const [consent, setConsent] = useState(false);
  const [errors, setErrors] = useState<Partial<Record<Field, string>>>({});

  const schema = z.object({
    name: z.string().trim().min(1, t("errName")),
    phone: z.string().regex(/^\d{9}$/, t("errPhone")),
    topic: z.enum(TOPICS, { message: t("errTopic") }),
    message: z.string().trim().min(5, t("errMessage")),
    consent: z.literal(true, { message: t("errConsent") }),
  });

  const send = useMutation({
    mutationFn: (body: Record<string, unknown>) => apiFetch<{ id: number }>("/feedback", { method: "POST", json: body }),
    onError: (e) => {
      if (e instanceof ClientApiError && e.code === "consent_required") setErrors({ consent: t("errConsent") });
    },
  });

  const submit = (e: React.FormEvent) => {
    e.preventDefault();
    const r = schema.safeParse({ name, phone, topic, message, consent });
    if (!r.success) {
      const next: Partial<Record<Field, string>> = {};
      for (const issue of r.error.issues) next[issue.path[0] as Field] ??= issue.message;
      setErrors(next);
      const first = (["name", "phone", "topic", "message", "consent"] as Field[]).find((f) => next[f]);
      if (first) document.getElementById(`${id}-${first}`)?.focus();
      return;
    }
    setErrors({});
    send.mutate({ name: name.trim(), phone: `+998${phone}`, topic, order_number: order.trim(), message: message.trim(), consent: true });
  };

  const err = (f: Field) =>
    errors[f] ? (
      <p id={`${id}-${f}-err`} className="mt-1.5 text-[13px] text-danger">
        {errors[f]}
      </p>
    ) : null;
  const aria = (f: Field) => ({ id: `${id}-${f}`, "aria-invalid": !!errors[f] || undefined, "aria-describedby": errors[f] ? `${id}-${f}-err` : undefined });

  if (send.isSuccess) {
    return (
      <section className="rounded-3xl border border-line px-6 py-10 text-center tab:px-7" aria-live="polite">
        <span className="mx-auto flex size-[72px] items-center justify-center rounded-full bg-soft text-primary-d">
          <Icon name="check" size={30} strokeWidth={2.2} />
        </span>
        <h2 className="mt-5 text-lg font-semibold">{t("sent")}</h2>
        <p className="mt-2 text-sm text-ink2">{t("sentText", { id: send.data.id })}</p>
        <Button
          kind="outline"
          className="mt-6"
          onClick={() => {
            send.reset();
            setMessage("");
            setOrder("");
            setTopic("");
          }}
        >
          {t("sendAnother")}
        </Button>
      </section>
    );
  }

  return (
    <section aria-labelledby={`${id}-title`} className="rounded-3xl border border-line px-5 pb-7 pt-8 tab:px-7 tab:pt-9">
      <h2 id={`${id}-title`} className="text-[22px] font-extrabold tracking-[-0.024em]">
        {t("formTitle")}
      </h2>
      <p className="mt-2 text-sm text-ink2">{t("formSub")}</p>
      <form noValidate onSubmit={submit} className="mt-6 space-y-5">
        <div className="grid grid-cols-1 gap-5 tab:grid-cols-2 tab:gap-3.5">
          <div>
            <label htmlFor={`${id}-name`} className="mb-2 block text-[13px] font-semibold text-ink2">
              {t("name")}
            </label>
            <input {...aria("name")} value={name} onChange={(e) => setName(e.target.value)} placeholder={t("namePh")} autoComplete="name" className={cn(inputCls, edge(errors.name))} />
            {err("name")}
          </div>
          <div>
            <label htmlFor={`${id}-phone`} className="mb-2 block text-[13px] font-semibold text-ink2">
              {t("phone")}
            </label>
            {/* Ramka — ichki halqa (ring-inset): oddiy border ichki balandlikni 42 px ga tushirardi, maydonning o‘zi esa 44 px bo‘lsin */}
            <div className={cn("flex h-11 items-center rounded-xl bg-white ring-1 ring-inset tab:h-12", errors.phone ? "ring-danger" : "ring-line2 focus-within:ring-primary-d")}>
              <span className="pl-4 pr-1.5 text-sm text-ink">+998</span>
              <input
                {...aria("phone")}
                type="tel"
                inputMode="numeric"
                autoComplete="tel-national"
                value={formatPhone(phone)}
                onChange={(e) => setPhone(e.target.value.replace(/\D/g, "").replace(/^998(?=\d{9})/, "").slice(0, 9))}
                placeholder="90 123-45-67"
                className="h-full min-w-0 flex-1 bg-transparent pr-4 text-sm outline-none placeholder:text-ink3"
              />
            </div>
            {err("phone")}
          </div>
        </div>
        <div>
          <label htmlFor={`${id}-topic`} className="mb-2 block text-[13px] font-semibold text-ink2">
            {t("topic")}
          </label>
          <div className="relative">
            <select
              {...aria("topic")}
              value={topic}
              onChange={(e) => setTopic(e.target.value as Topic)}
              className={cn(inputCls, edge(errors.topic), "appearance-none pr-10", !topic && "text-ink3")}
            >
              <option value="" disabled>
                {t("topicPh")}
              </option>
              {TOPICS.map((k) => (
                <option key={k} value={k} className="text-ink">
                  {t(`topic${k[0].toUpperCase()}${k.slice(1)}` as "topicOrder")}
                </option>
              ))}
            </select>
            <Icon name="chev-d" size={18} className="pointer-events-none absolute right-3.5 top-1/2 -translate-y-1/2" />
          </div>
          {err("topic")}
        </div>
        <div>
          <label htmlFor={`${id}-order`} className="mb-2 block text-[13px] font-semibold text-ink2">
            {t("orderNumber")}
          </label>
          <input id={`${id}-order`} value={order} onChange={(e) => setOrder(e.target.value)} placeholder={t("orderNumberPh")} className={cn(inputCls, edge())} />
        </div>
        <div>
          <label htmlFor={`${id}-message`} className="mb-2 block text-[13px] font-semibold text-ink2">
            {t("message")}
          </label>
          <textarea
            {...aria("message")}
            value={message}
            onChange={(e) => setMessage(e.target.value)}
            placeholder={t("messagePh")}
            rows={4}
            className={cn(fieldCls, edge(errors.message), "h-[110px] resize-y py-3")}
          />
          {err("message")}
        </div>
        <div>
          <label className="flex cursor-pointer items-start gap-3 text-[13px] leading-[18px]">
            <input {...aria("consent")} type="checkbox" checked={consent} onChange={(e) => setConsent(e.target.checked)} className="peer sr-only" />
            <span
              aria-hidden
              className={cn(
                "mt-px flex size-[18px] shrink-0 items-center justify-center rounded-[5px] border-[1.4px] peer-focus-visible:outline-2 peer-focus-visible:outline-offset-2 peer-focus-visible:outline-primary-d",
                consent ? "border-primary bg-primary" : errors.consent ? "border-danger bg-danger-t" : "border-line2 bg-white",
              )}
            >
              {consent && <Icon name="check" size={14} strokeWidth={2.4} />}
            </span>
            <span>{t("consent")}</span>
          </label>
          {err("consent")}
        </div>
        {send.isError && !(send.error instanceof ClientApiError && send.error.code === "consent_required") && (
          <p role="alert" className="rounded-xl bg-danger-t px-4 py-3 text-sm text-danger">
            {t("errGeneric")}
          </p>
        )}
        <Button type="submit" size="lg" className="w-full tab:w-60" disabled={send.isPending}>
          {send.isPending ? t("sending") : t("submit")}
        </Button>
      </form>
    </section>
  );
}
