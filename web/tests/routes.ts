// 1–3-bosqich marshrutlari va ularga mos dizayn ekranlari (design/png/<o‘lcham>/<kod>__<o‘lcham>.png).
export const WIDTHS = [360, 390, 480, 590, 620, 768, 900, 1024, 1280, 1366, 1440, 1920];

export const DESIGN_SIZES = [
  { w: 1440, key: "1_Desktop_1440" },
  { w: 1280, key: "2_Laptop_1280" },
  { w: 768, key: "3_Planshet_768" },
  { w: 390, key: "4_Mobil_390" },
];

import type { Setup } from "./helpers";

export const ROUTES: { name: string; path: string; design?: string; setup?: Setup }[] = [
  { name: "home", path: "/", design: "S01_Bosh_sahifa" },
  { name: "home-ru", path: "/ru" },
  { name: "s37-offer", path: "/sahifa/offer", design: "S37_Malumot_sahifasi_shabloni" },
  { name: "s37-offer-ru", path: "/ru/sahifa/offer" },
  { name: "s38-contacts", path: "/kontaktlar", design: "S38_Kontaktlar" },
  { name: "s39-404", path: "/bunday-sahifa-yoq", design: "S39_Sahifa_topilmadi" },
  // 2-bosqich: katalog
  { name: "s02-catalog", path: "/katalog", design: "S02_Katalog" },
  { name: "s03-category", path: "/katalog/cold", design: "S03_Toifa_sahifasi" },
  { name: "s03-category-ru", path: "/ru/katalog/pain?rx=otc" },
  { name: "s04-search", path: "/qidiruv?q=paratsetamol", design: "S04_Qidiruv_natijalari" },
  { name: "s05-letter", path: "/dorilar/p", design: "S05_Alifbo_harfi" },
  { name: "s06-brands", path: "/brendlar", design: "S06_Brendlar" },
  { name: "s07-brand", path: "/brendlar/Nurofen", design: "S07_Brend_sahifasi" },
  { name: "s08-manufacturers", path: "/ishlab-chiqaruvchilar", design: "S08_Ishlab_chiqaruvchilar" },
  { name: "s09-manufacturer", path: "/ishlab-chiqaruvchilar/Bayer", design: "S09_Ishlab_chiqaruvchi_sahifasi" },
  { name: "s10-forms", path: "/dori-shakllari", design: "S10_Dori_shakllari" },
  { name: "s10-form", path: "/dori-shakllari/tabletka" },
  { name: "s11-substances", path: "/moddalar", design: "S11_Tasir_qiluvchi_moddalar" },
  { name: "s12-substance", path: "/moddalar/paracetamol", design: "S12_Modda_sahifasi" },
  { name: "s32-discounts", path: "/chegirmalar" },
  // 3-bosqich: mahsulot va xarid yo‘li (kirish talab qilinmaydiganlari)
  { name: "s13-product", path: "/mahsulot/10", design: "S13_Mahsulot_sahifasi" },
  { name: "s13-product-rx", path: "/mahsulot/9" },
  { name: "s13-product-ru", path: "/ru/mahsulot/10" },
  { name: "s14-branches", path: "/mahsulot/10/filiallar", design: "S14_Filiallarda_mavjudlik" },
  { name: "s15-cart", path: "/savat", design: "S15_Savat", setup: "cart" },
  { name: "s15-cart-empty", path: "/savat" },
  { name: "s16-pickup", path: "/rasmiylashtirish", design: "S16_Rasmiylashtirish_olib_ketish", setup: "pickup" },
  { name: "s17-delivery", path: "/rasmiylashtirish", design: "S17_Rasmiylashtirish_yetkazish", setup: "delivery" },
  { name: "s18-payment", path: "/rasmiylashtirish/tolov", design: "S18_Tolov_va_tasdiqlash", setup: "pickup" },
  { name: "s18-payment-delivery", path: "/rasmiylashtirish/tolov", setup: "delivery" },
  { name: "s19-accepted", path: "/buyurtma/{order}/qabul-qilindi", design: "S19_Buyurtma_qabul_qilindi", setup: "order-pickup" },
  { name: "s20-tracking", path: "/buyurtma/{order}", design: "S20_Buyurtmani_kuzatish", setup: "order-delivery" },
  { name: "s21-login", path: "/kirish", design: "S21_Kirish_telefon" },
  { name: "s21-login-ru", path: "/ru/kirish" },
  // 4-bosqich: kabinet va dorixonalar
  { name: "s22-profile", path: "/profil", design: "S22_Profil", setup: "account" },
  { name: "s22-profile-ru", path: "/ru/profil", setup: "account" },
  { name: "s22b-addresses", path: "/profil/manzillar", design: "S22b_Manzillarim", setup: "account" },
  { name: "s22c-new-address", path: "/profil/manzillar/yangi", design: "S22c_Yangi_manzil", setup: "account" },
  { name: "s23-orders", path: "/profil/buyurtmalar", design: "S23_Buyurtmalarim", setup: "account" },
  { name: "s23-orders-completed", path: "/profil/buyurtmalar?tab=completed", setup: "account" },
  { name: "s24-order", path: "/profil/buyurtmalar/{order}", design: "S24_Buyurtma_tafsiloti", setup: "order-delivery" },
  { name: "s25-favorites", path: "/profil/sevimlilar", design: "S25_Sevimlilar", setup: "account" },
  { name: "s26-prescriptions", path: "/profil/retseptlar", design: "S26_Retseptlarim", setup: "account" },
  { name: "s27-receipts", path: "/profil/cheklar", design: "S27_Elektron_cheklar", setup: "account" },
  { name: "s27b-notifications", path: "/profil/bildirishnomalar", design: "S27b_Bildirishnomalar", setup: "account" },
  { name: "s27c-settings", path: "/profil/sozlamalar", design: "S27c_Sozlamalar", setup: "account" },
  { name: "s28-pharmacies", path: "/dorixonalar", design: "S28_Dorixonalar" },
  { name: "s28-pharmacies-ru", path: "/ru/dorixonalar" },
  { name: "s29-pharmacy", path: "/dorixonalar/1", design: "S29_Dorixona_sahifasi" },
];
