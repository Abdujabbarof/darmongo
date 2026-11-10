// Cookie nomlari va umumiy doimiylar (server va brauzer uchun umumiy).
export const COOKIE_CUSTOMER = "dg_customer"; // mijoz tokeni — httpOnly
export const COOKIE_STAFF = "dg_staff"; // xodim tokeni — httpOnly
export const COOKIE_BRANCH = "dg_branch"; // tanlangan filial — {id, name, mode}
export const DEFAULT_BRANCH_CODE = "DG-01"; // birinchi tashrifdagi standart filial (WEB_TZ §8.1, tasdiqlangan)
export const CART_STORAGE_KEY = "dg_cart";
export const API_PREFIX = "/api/v1";
export const COOKIE_ADMIN_BRANCH = "dg_admin_branch"; // Super Admin tanlagan filial (admin panel) — id, 0 = barchasi
