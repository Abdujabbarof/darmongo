import { Icon } from "@/components/ui/Icon";

/** Ma’lumotnoma qidiruvi — oddiy GET forma (JavaScript’siz ham ishlaydi): `?q=`. */
export function DirectorySearch({ defaultValue, placeholder, label }: { defaultValue: string; placeholder: string; label: string }) {
  return (
    <form role="search" className="relative max-w-[480px]">
      <Icon name="search" size={18} className="pointer-events-none absolute left-4 top-1/2 -translate-y-1/2 text-ink2" />
      <input
        type="search"
        name="q"
        defaultValue={defaultValue}
        placeholder={placeholder}
        aria-label={label}
        maxLength={80}
        className="h-12 w-full rounded-[14px] border border-line2 bg-white pl-11 pr-4 text-[15px] outline-none placeholder:text-ink3 focus:border-primary-d tab:h-[46px]"
      />
    </form>
  );
}
