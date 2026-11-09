// 1-bosqich marshrutlari va ularga mos dizayn ekranlari (design/png/<o‘lcham>/<kod>__<o‘lcham>.png).
export const WIDTHS = [360, 390, 480, 590, 620, 768, 900, 1024, 1280, 1366, 1440, 1920];

export const DESIGN_SIZES = [
  { w: 1440, key: "1_Desktop_1440" },
  { w: 1280, key: "2_Laptop_1280" },
  { w: 768, key: "3_Planshet_768" },
  { w: 390, key: "4_Mobil_390" },
];

export const ROUTES: { name: string; path: string; design?: string }[] = [
  { name: "home", path: "/", design: "S01_Bosh_sahifa" },
  { name: "home-ru", path: "/ru" },
  { name: "s37-offer", path: "/sahifa/offer", design: "S37_Malumot_sahifasi_shabloni" },
  { name: "s37-offer-ru", path: "/ru/sahifa/offer" },
  { name: "s38-contacts", path: "/kontaktlar", design: "S38_Kontaktlar" },
  { name: "s39-404", path: "/bunday-sahifa-yoq", design: "S39_Sahifa_topilmadi" },
];
