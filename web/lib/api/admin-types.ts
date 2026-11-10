// Admin panel (A01–A12) API javoblari — backend/internal/app/admin*.go bo‘yicha.
import type { Branch, Order, OrderStatus, Product } from "./types";

export type StaffRole = "super_admin" | "branch_staff";

export type Staff = { id: number; username: string; full_name: string; role: StaffRole; branch_id: number | null };

export type Dashboard = {
  branch_id: number;
  demo_data: boolean;
  note: string;
  today: { orders: number; revenue: number; avg_check: number };
  online_share_percent: number;
  late_orders: number;
  expiring_batches: number;
  low_stock_items: number;
  large_price_changes_7d: number;
  status_counts: Partial<Record<OrderStatus, number>>;
  series_30d: { day: string; orders: number; revenue: number }[];
  branch_ranking_today: { id: number; code: string; name: string; orders: number; revenue: number; avg_minutes: number }[];
  branches: { id: number; code: string; name: string; lat: number; lng: number; status: string; today_orders: number }[];
};

export type AdminProduct = Product & { active: boolean };

export type AdminProductList = { items: AdminProduct[]; count: number; total: number; inactive_total: number; limit: number; offset: number };

export type ProductContent = {
  description: string;
  composition: string;
  indications: string;
  contraindications: string;
  dosage: string;
  side_effects: string;
  storage: string;
};

export type AdminProductDetail = {
  product: AdminProduct;
  content: ProductContent;
  updated_at: string;
  unit_price: number;
  large_change_percent: number;
  price_history: { old_price: number; new_price: number; changed_by: string; reason: string; changed_at: string }[];
};

export type BranchStatus = "active" | "closed_temp" | "planned" | "archived";

export type AdminBranch = Branch & { status: BranchStatus; stock_units: number; open_orders: number };

export type AdminBranchDetail = {
  branch: Branch & { status: BranchStatus };
  open_orders: number;
  stock_units: number;
  positions: number;
  staff: number;
  allowed_transitions: BranchStatus[];
  can_archive: boolean;
  status_history: { from: string; to: string; reason: string; changed_by: string; changed_at: string }[];
};

export type StockRow = {
  product_id: number;
  sku: string;
  name: string;
  units_per_pack: number;
  batch_id: number;
  series: string;
  expiry_date: string;
  batch_status: string;
  on_hand_units: number;
  reserved_units: number;
  available_units: number;
  days_to_expiry: number;
  expiring_soon: boolean;
};

export type AdminOrderRow = {
  id: number;
  number: string;
  status: OrderStatus;
  fulfillment: "pickup" | "delivery";
  payment_method: string;
  payment_status: string;
  total: number;
  created_at: string;
  auto_demo: boolean;
  eta_minutes: number;
  branch_id: number;
  branch_code: string;
  branch_name: string;
  customer_name: string;
  customer_phone_masked: string;
  items_count: number;
  has_rx: boolean;
  erx_verified: boolean;
  waiting_minutes: number;
  late: boolean;
};

export type AdminOrderList = { items: AdminOrderRow[]; count: number; limit: number; offset: number; status_counts: Partial<Record<OrderStatus, number>> };

/** BE-35: qatordagi band qilingan partiyalar (FEFO), qty — asosiy birlikda */
export type ItemBatch = { series: string; expiry_date: string; qty: number };

export type AdminOrder = Omit<Order, "items"> & {
  items: (Order["items"][number] & { batches?: ItemBatch[] })[];
  erx_verified_by?: string;
  cancel_reason?: string;
};

export type Settings = Record<string, string>;

export type AuditRow = {
  id: number;
  actor: string;
  action: string;
  entity: string;
  entity_id: string;
  details: string;
  created_at: string;
  /** BE-35 */
  actor_login?: string;
  actor_name?: string;
  old_price?: number | null;
  new_price?: number | null;
  meta?: Record<string, unknown>;
};
