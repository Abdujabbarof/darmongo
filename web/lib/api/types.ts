// Backend v0.2.2 javoblari (faqat UI ishlatadigan maydonlar).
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
  /** BE-35: bo‘sh bo‘lishi mumkin */
  phone?: string;
  /** BE-35: is_24_7 = false bo‘lsa ish vaqti */
  hours?: string;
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
  reservation_ttl_minutes?: number;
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

export type QuoteLine = {
  product_id: number;
  name: string;
  mode: "pack" | "unit";
  qty: number;
  units: number;
  unit_price: number;
  line_total: number;
  is_rx: boolean;
};
/** POST /checkout/quote javobi (checkoutPlan). */
export type Quote = {
  fulfillment: "pickup" | "delivery";
  branch: Branch;
  lines: QuoteLine[];
  subtotal: number;
  delivery_fee: number;
  free_delivery_threshold: number;
  total: number;
  distance_km: number;
  eta_minutes: number;
  requires_erx: boolean;
  payment_methods: PaymentMethod[];
  pickup_hold_hours: number;
};
export type PaymentMethod = "payme" | "click" | "card" | "cash";

// ---------------------------------------------------------------- katalog (2-bosqich)
export type Product = {
  id: number;
  sku: string;
  /** BE-36: shtrix-kod (bo‘sh — yo‘q) */
  barcode?: string;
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

// ---------------------------------------------------------------- mahsulot sahifasi va xarid (3-bosqich)
export type Instruction = {
  description: string;
  composition: string;
  indications: string;
  contraindications: string;
  dosage: string;
  side_effects: string;
  storage: string;
};

export type ProductPage = {
  product: Product;
  instruction: Instruction;
  category: { slug: string; name_uz: string; name_ru: string; parent_slug?: string; parent_name_uz?: string } | null;
  tags: { slug: string; name_uz: string; name_ru: string }[];
  nearest_expiry: string | null;
  branches_with_stock: number;
  analogs: Product[];
  also_bought: Product[];
};

export type BranchStock = Branch & { available_units: number };
export type Availability = { product_id: number; items: BranchStock[] };

/** insufficient_stock xatosi tafsilotlari. */
export type Shortage = {
  product_id: number;
  name: string;
  required_units: number;
  best_branch_id?: number;
  best_branch_units: number;
  analogs: Product[];
};

export type OrderStatus = "awaiting_payment" | "confirmed" | "picking" | "ready" | "in_transit" | "delivered" | "cancelled" | "failed" | "returned";

export type OrderItem = QuoteLine & { form: string; unit_name_uz: string; unit_name_ru: string; units_per_pack: number };

export type Order = {
  id: number;
  number: string;
  status: OrderStatus;
  fulfillment: "pickup" | "delivery";
  payment_method: PaymentMethod;
  payment_status: string;
  subtotal: number;
  delivery_fee: number;
  total: number;
  address: string;
  dest_lat: number | null;
  dest_lng: number | null;
  distance_km: number;
  eta_minutes: number;
  created_at: string;
  ready_at: string | null;
  in_transit_at: string | null;
  delivered_at: string | null;
  cancelled_at: string | null;
  pickup_deadline: string | null;
  branch: Branch;
  items: OrderItem[];
  events: { status: OrderStatus; note: string; created_at: string }[];
  courier?: { name: string; lat: number; lng: number; progress: number; simulated: boolean; remaining_minutes_estimate: number } | null;
  pickup_code?: string;
  handover_code?: string;
  erx_id?: string;
  erx_verified_at: string | null;
  apartment: string;
  entrance: string;
  floor: string;
  intercom: string;
  courier_comment: string;
  recipient_name: string;
  recipient_phone: string;
  source: "checkout" | "quick";
  has_rx: boolean;
  can_cancel: boolean;
};

export type Address = {
  id: number;
  label: string;
  address: string;
  lat: number;
  lng: number;
  apartment: string;
  entrance: string;
  floor: string;
  intercom: string;
  comment: string;
  is_default: boolean;
  in_zone: boolean;
};

export type Me = {
  id: number;
  phone: string;
  name: string;
  lang: string;
  profile_complete: boolean;
  settings: { marketing_opt_in: boolean; notify_push: boolean; notify_sms: boolean };
  counts: { active_orders: number; active_prescriptions: number; favorites: number; unread_notifications: number };
};

// ---- Kabinet (4-bosqich) ----
export type OrderGroup = "active" | "completed" | "cancelled";

/** GET /orders?group= — ro‘yxat qatori (S22, S23). */
export type OrderSummary = {
  id: number;
  number: string;
  status: OrderStatus;
  fulfillment: "pickup" | "delivery";
  total: number;
  created_at: string;
  address: string;
  eta_minutes: number;
  payment_method: PaymentMethod;
  payment_status: string;
  pickup_code?: string;
  branch_id: number;
  branch_name: string;
  items_count: number;
  preview_product_ids: number[];
  can_cancel: boolean;
  can_track: boolean;
  can_reorder: boolean;
};

export type OrderList = { counts: Record<OrderGroup, number>; items: OrderSummary[]; limit: number; offset: number };

/** GET /me/prescriptions (S26). */
export type Prescription = {
  id: number;
  number: string;
  issued_at: string;
  valid_until: string;
  doctor: string;
  clinic: string;
  status: "active" | "used" | "expired";
  source: string;
  items: { inn: string; title: string; packs: number; products: Product[] }[];
};

/** GET /me/receipts (S27). */
export type Receipt = {
  order_id: number;
  order_number: string;
  date: string;
  branch_name: string;
  total: number;
  payment_method: PaymentMethod;
  fiscal_url: string | null;
  status: string;
};

/** GET /notifications (S27b). */
export type AppNotification = {
  id: number;
  order_id: number | null;
  title: string;
  body: string;
  title_ru: string;
  body_ru: string;
  created_at: string;
  read_at: string | null;
};

/** GET /branches/{id} (S29). */
export type BranchDetail = { branch: Branch; hours: string; nearby: Branch[]; phone: string; positions_in_stock: number; services: ("pickup" | "delivery")[] };

