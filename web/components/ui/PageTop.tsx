import { Link } from "@/i18n/navigation";
import { Icon } from "./Icon";

// Sahifa boshi (screens_a.py `page_top`): non bo‘laklari + sarlavha (+ son yoki izoh).
export function PageTop({ crumbs, title, note }: { crumbs: Crumb[]; title: string; note?: string }) {
  return (
    <div className="pb-6 pt-5 desk:pb-8 desk:pt-6">
      <Breadcrumbs crumbs={crumbs} />
      <div className="mt-4 flex flex-col gap-1 tab:mt-5 tab:flex-row tab:items-baseline tab:gap-3.5">
        <h1 className="title-page">{title}</h1>
        {note && <p className="text-sm text-ink3 tab:text-[15px]">{note}</p>}
      </div>
    </div>
  );
}

export type Crumb = { href?: string; label: string };

export function Breadcrumbs({ crumbs }: { crumbs: Crumb[] }) {
  return (
    <nav aria-label="breadcrumb">
      <ol className="flex flex-wrap items-center gap-x-2 gap-y-1 text-[13px]">
        {crumbs.map((c, i) => {
          const last = i === crumbs.length - 1;
          return (
            <li key={i} className="flex items-center gap-2">
              {c.href && !last ? (
                <Link href={c.href} className="text-ink2 hover:text-ink">
                  {c.label}
                </Link>
              ) : (
                <span aria-current={last ? "page" : undefined} className={last ? "text-ink" : "text-ink2"}>
                  {c.label}
                </span>
              )}
              {!last && <Icon name="chev-r" size={11} className="text-ink3" />}
            </li>
          );
        })}
      </ol>
    </nav>
  );
}
