import { ProductGridSkeleton } from "./ProductCard";

/** S40 — listing yuklanish holati: sarlavha, chiplar, filtr paneli va kartalar skeleti. */
export function ListingSkeleton() {
  return (
    <div className="container-dg pb-16" aria-busy="true" data-testid="listing-skeleton">
      <div className="pb-6 pt-5 desk:pb-8 desk:pt-6">
        <div className="skeleton h-3.5 w-48 rounded" />
        <div className="skeleton mt-5 h-8 w-72 max-w-full rounded-lg" />
      </div>
      <div className="mb-6 flex gap-2">
        {[96, 72, 88, 110].map((w) => (
          <div key={w} className="skeleton h-[34px] rounded-full" style={{ width: w }} />
        ))}
      </div>
      <div className="desk:flex desk:gap-7">
        <div className="hidden w-[240px] shrink-0 flex-col gap-4 desk:flex wide:w-[264px]">
          {Array.from({ length: 6 }, (_, i) => (
            <div key={i} className="flex flex-col gap-2.5 border-b border-line pb-5">
              <div className="skeleton h-4 w-28 rounded" />
              <div className="skeleton h-3.5 w-40 rounded" />
              <div className="skeleton h-3.5 w-32 rounded" />
            </div>
          ))}
        </div>
        <div className="min-w-0 flex-1">
          <div className="skeleton mb-5 h-10 w-60 rounded-full tab:h-11" />
          <ProductGridSkeleton count={8} />
        </div>
      </div>
    </div>
  );
}
