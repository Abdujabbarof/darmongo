"use client";

import { useState } from "react";
import { useRouter } from "@/i18n/navigation";
import { Icon } from "@/components/ui/Icon";

export function NotFoundSearch({ placeholder }: { placeholder: string }) {
  const router = useRouter();
  const [q, setQ] = useState("");
  return (
    <form
      role="search"
      onSubmit={(e) => {
        e.preventDefault();
        if (q.trim()) router.push(`/qidiruv?q=${encodeURIComponent(q.trim())}`);
      }}
      className="flex h-11 items-center rounded-full bg-neutral px-5 has-[input:focus]:shadow-[inset_0_0_0_1.5px_var(--color-primary-d)] tab:h-[50px]"
    >
      <Icon name="search" size={18} className="shrink-0 text-ink2" />
      <input
        type="search"
        value={q}
        onChange={(e) => setQ(e.target.value)}
        placeholder={placeholder}
        aria-label={placeholder}
        className="h-full min-w-0 flex-1 bg-transparent pl-3 text-[15px] outline-none placeholder:text-sm placeholder:text-ink3"
      />
    </form>
  );
}
