// API ma’lumotnomalari faqat o‘zbekcha nom beradi (dori shakli, mamlakat). Rus tilidagi ko‘rinish — shu lug‘atdan;
// lug‘atda yo‘q yangi qiymat chiqsa, asl nomi ko‘rsatiladi (sahifa buzilmaydi).
import { capitalize } from "./catalog";

const FORMS_RU: Record<string, string> = {
  "chaynaladigan tabletka": "жевательные таблетки",
  draje: "драже",
  eritma: "раствор",
  gel: "гель",
  gigiyena: "гигиена",
  "in’eksiya": "инъекции",
  kapsula: "капсулы",
  kukun: "порошок",
  pasta: "паста",
  pastilka: "пастилки",
  shamcha: "свечи",
  "shipuchi tabletka": "шипучие таблетки",
  sirop: "сироп",
  sprey: "спрей",
  suspenziya: "суспензия",
  tabletka: "таблетки",
  "tibbiy buyum": "медицинские изделия",
  tomchi: "капли",
};

const COUNTRIES_RU: Record<string, string> = {
  AQSh: "США",
  Avstriya: "Австрия",
  Belgiya: "Бельгия",
  "Bosniya va Gertsegovina": "Босния и Герцеговина",
  "Buyuk Britaniya": "Великобритания",
  Finlyandiya: "Финляндия",
  Fransiya: "Франция",
  Germaniya: "Германия",
  Hindiston: "Индия",
  Isroil: "Израиль",
  Polsha: "Польша",
  Rossiya: "Россия",
  Shveytsariya: "Швейцария",
  Sloveniya: "Словения",
  Vengriya: "Венгрия",
  Xorvatiya: "Хорватия",
  Yaponiya: "Япония",
  "O‘zbekiston": "Узбекистан",
  Turkiya: "Турция",
  Italiya: "Италия",
  Ispaniya: "Испания",
  Xitoy: "Китай",
};

export function formLabel(name: string, locale: string): string {
  return capitalize(locale === "ru" ? (FORMS_RU[name] ?? name) : name);
}

export function countryLabel(name: string, locale: string): string {
  return locale === "ru" ? (COUNTRIES_RU[name] ?? name) : name;
}

/** Ta’sir qiluvchi modda (INN) — lotincha, bosh harf bilan. */
export function substanceLabel(name: string): string {
  return capitalize(name);
}
