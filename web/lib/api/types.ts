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

// ---------------------------------------------------------------- katalog (2-bosqich)
export type Product = {
  id: number;
  sku: string;
  name: string;
  name_ru: string;
  inn: string;
  form: string;
  manufacturer: string;
  category_id: number;
  category_slug: string;
  is_rx: boolean;
  pack_price: number;
  units_per_pack: number;
  unit_price: number;
  unit_name_uz: string;
  unit_name_ru: string;
  partial_sale_allowed: boolean;
  cold_chain: boolean;
  available_units: number;
  in_stock: boolean;
  brand: string;
  country: string;
  is_hit: boolean;
  is_new: boolean;
  old_price: number | null;
  discount_percent: number;
  image_url: string;
  delivery_allowed: boolean;
  available_in_branch?: number;
  is_favorite?: boolean;
};

export type FacetValue = { value: string; count: number };
export type FacetTag = { slug: string; name_uz: string; name_ru: string; count: number };
export type Facets = {
  brands: FacetValue[];
  countries: FacetValue[];
  forms: FacetValue[];
  tags: FacetTag[];
  rx: { otc: number; rx: number };
  partial_sale: number;
  delivery_allowed: number;
  price: { min: number; max: number };
};

export type ProductList = { items: Product[]; count: number; total: number; limit: number; offset: number; facets?: Facets };

export type Banner = {
  id: number;
  title: string;
  subtitle: string;
  image_url: string;
  link_type: "category" | "page" | "collection";
  link_value: string;
};

export type DirectoryEntry = { name: string; country?: string; products: number; min_price: number };
export type DirectoryList = { items: DirectoryEntry[]; count: number; popular?: DirectoryEntry[]; countries?: DirectoryEntry[] };
export type DirectoryItem = {
  name: string;
  kind: "brand" | "manufacturer" | "inn";
  country: string;
  categories: string[];
  forms: string[];
  min_price: number;
  max_price: number;
  products: number;
};

export type HomeData = {
  tabs: { hits: Product[]; new: Product[]; price_drops: Product[]; product_of_day: Product[] };
  hero_banners: Banner[];
  promo_banners: Banner[];
  brands: DirectoryEntry[];
  conditions: { active_branches: number; delivery_fee: number; free_delivery_threshold: number; prep_minutes: number };
  hidden_blocks: string[];
};
