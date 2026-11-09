// Backend v0.2.1 javoblari (faqat UI ishlatadigan maydonlar).
export type ApiErrorBody = { error: string; message?: string; details?: Record<string, unknown> };

export type Branch = {
  id: number;
  code: string;
  name: string;
  district: string;
  address: string;
  lat: number;
  lng: number;
  status: string;
  is_24_7: boolean;
  distance_km?: number;
};

export type Category = {
  id: number;
  slug: string;
  name_uz: string;
  name_ru: string;
  parent_id: number | null;
  products: number;
  children: Category[];
};

export type PublicSettings = {
  delivery_fee: number;
  free_delivery_threshold: number;
  languages: string[];
  payment_methods: { delivery: string[]; pickup: string[] };
  pickup_hold_hours: number;
  prep_minutes: number;
  rx_delivery_enabled: boolean;
  support_phone: string;
};

export type PageGroup = "help" | "docs" | "company";
export type PageLink = { slug: string; group: PageGroup; title: string; title_ru: string };
export type PagesList = { groups: Partial<Record<PageGroup, PageLink[]>> };
export type PageDoc = {
  slug: string;
  group: PageGroup;
  title: string;
  updated_at: string;
  sections: { title: string; body: string }[];
  seller?: { name: string; tin: string; license: string; address: string; note: string };
};

export type GeoCheck = {
  in_zone: boolean;
  delivery_fee: number;
  free_delivery_threshold: number;
  nearest_branch: Branch | null;
};

export type ProductLite = {
  id: number;
  name: string;
  name_ru: string;
  pack_price: number;
  is_rx: boolean;
  image_url: string;
};

export type SearchSuggest = {
  products: ProductLite[];
  categories: { slug: string; name_uz: string; name_ru: string }[];
  brands: { name: string }[] | string[];
  counts: { products: number; substances: number; brands: number; articles: number };
};

export type QuoteLine = { product_id: number; name: string; mode: "pack" | "unit"; qty: number; line_total: number };
export type Quote = {
  subtotal: number;
  delivery_fee: number;
  free_delivery_threshold: number;
  total: number;
  lines: QuoteLine[];
};
