// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Uzbek (`uz`).
class LUz extends L {
  LUz([String locale = 'uz']) : super(locale);

  @override
  String get commonHome => 'Bosh sahifa';

  @override
  String get commonClose => 'Yopish';

  @override
  String get commonMapPinHint =>
      'Filial ma’lumoti uchun xaritadagi belgini bosing';

  @override
  String get commonBack => 'Orqaga';

  @override
  String get commonRetry => 'Qayta urinish';

  @override
  String get commonLoading => 'Yuklanmoqda…';

  @override
  String get commonNetworkError => 'Aloqa uzildi';

  @override
  String get commonNetworkErrorText =>
      'Internet aloqasini tekshirib, qayta urinib ko‘ring.';

  @override
  String get commonAll => 'Barchasi';

  @override
  String get commonSkipToContent => 'Asosiy qismga o‘tish';

  @override
  String commonKm(Object value) {
    return '$value km';
  }

  @override
  String get commonDecrease => 'Kamaytirish';

  @override
  String get commonIncrease => 'Ko‘paytirish';

  @override
  String get langLabel => 'Til';

  @override
  String get langUz => 'O‘z';

  @override
  String get langRu => 'Ру';

  @override
  String get langUzFull => 'O‘zbekcha';

  @override
  String get langRuFull => 'Русский';

  @override
  String get langSwitchTo => 'Tilni almashtirish';

  @override
  String get headerCity => 'Toshkent';

  @override
  String get headerCatalog => 'Katalog';

  @override
  String get headerSearchPlaceholder =>
      'Dori, ta’sir qiluvchi modda yoki ishlab chiqaruvchi';

  @override
  String get headerSearchPlaceholderTablet =>
      'Dori, modda yoki ishlab chiqaruvchi';

  @override
  String get headerSearchPlaceholderMobile => 'Dori yoki modda nomi';

  @override
  String get headerSearch => 'Qidirish';

  @override
  String get headerClear => 'Tozalash';

  @override
  String get headerFavorites => 'Sevimlilar';

  @override
  String get headerCart => 'Savat';

  @override
  String get headerLogin => 'Kirish';

  @override
  String get headerProfile => 'Profil';

  @override
  String get headerMenu => 'Menyu';

  @override
  String get headerCall => 'Qo‘ng‘iroq qilish';

  @override
  String get headerPharmacies => 'Dorixonalar';

  @override
  String get headerPrescriptions => 'Retseptlarim';

  @override
  String get headerDelivery => 'Yetkazib berish';

  @override
  String get headerHelp => 'Yordam';

  @override
  String get headerDiscounts => 'Chegirmalar';

  @override
  String get headerFreeDelivery => 'Bepul yetkazish';

  @override
  String get headerQuickLinks => 'Tezkor havolalar';

  @override
  String headerCartCount(Object count) {
    return 'Savatda $count ta mahsulot';
  }

  @override
  String get searchProducts => 'Dorilar';

  @override
  String get searchCategories => 'Bo‘limlar';

  @override
  String get searchShowAll => 'Barcha natijalar';

  @override
  String get searchNothing => 'Hech narsa topilmadi';

  @override
  String get searchMinChars => 'Kamida 2 ta belgi kiriting';

  @override
  String get branchChoose => 'Filialni tanlang';

  @override
  String branchLabel(Object name) {
    return '$name';
  }

  @override
  String get branchAround => ', 24/7';

  @override
  String branchChangeAria(Object name) {
    return 'Filialni almashtirish. Hozirgi: $name';
  }

  @override
  String get branchTitle => 'Buyurtmani qayerdan olasiz?';

  @override
  String get branchPickup => 'Olib ketish';

  @override
  String get branchDelivery => 'Yetkazib berish';

  @override
  String get branchLocate => 'Joylashuvimni aniqlash';

  @override
  String get branchLocating => 'Aniqlanmoqda…';

  @override
  String get branchLocateDenied =>
      'Joylashuvga ruxsat berilmadi. Filialni ro‘yxatdan tanlang.';

  @override
  String get branchLocateUnavailable =>
      'Joylashuvni aniqlab bo‘lmadi. Filialni ro‘yxatdan tanlang.';

  @override
  String get branchSearchPlaceholder => 'Filial nomi yoki manzil';

  @override
  String get branchSelect => 'Tanlash';

  @override
  String get branchEmpty => 'Bunday filial topilmadi';

  @override
  String get branchListLabel => 'Filiallar ro‘yxati';

  @override
  String get branchDeliveryHint =>
      'Xaritada manzilingizni belgilang yoki joylashuvingizni aniqlang — eng yaqin filialdan yetkazamiz.';

  @override
  String get branchDeliveryPin => 'Xaritani bosib manzilni belgilang';

  @override
  String get branchInZone => 'Yetkazib beramiz';

  @override
  String branchInZoneText(Object branch, Object km) {
    return 'Eng yaqin filial: $branch · $km';
  }

  @override
  String branchDeliveryFee(Object fee, Object threshold) {
    return 'Yetkazish $fee, $threshold dan ortiq xaridda — bepul';
  }

  @override
  String get branchOutOfZone => 'Bu manzil yetkazish hududidan tashqarida';

  @override
  String get branchOutOfZoneText =>
      'Olib ketishni tanlang yoki boshqa manzilni belgilang.';

  @override
  String get branchToPickup => 'Olib ketishga o‘tish';

  @override
  String get branchChecking => 'Tekshirilmoqda…';

  @override
  String branchSelectedDelivery(Object name) {
    return 'Yetkazish: $name';
  }

  @override
  String get branchOpen247 => '24/7';

  @override
  String get catalogMenuTitle => 'Katalog';

  @override
  String get catalogMenuAllSections => 'Barcha bo‘limlar';

  @override
  String get catalogMenuPromoTitle => 'Narxi tushgan dorilar';

  @override
  String get catalogMenuPromoText => 'Tanlangan dorilarga chegirma';

  @override
  String get catalogMenuPromoCta => 'Ko‘rish';

  @override
  String catalogMenuPhone24(Object phone) {
    return '$phone — har kuni, 24 soat';
  }

  @override
  String get catalogMenuOpen => 'Katalog menyusini ochish';

  @override
  String get cartAdded => 'Savatga qo‘shildi';

  @override
  String cartAddedShort(Object name) {
    return '$name savatga qo‘shildi';
  }

  @override
  String get cartOpenCart => 'Savatni ochish';

  @override
  String get cartGoCart => 'Savatga o‘tish';

  @override
  String get cartCheckout => 'Rasmiylashtirish';

  @override
  String cartInCart(Object count) {
    return 'Savatda $count ta mahsulot';
  }

  @override
  String cartUntilFree(Object amount) {
    return 'Yana $amount dan ortiq — yetkazish bepul';
  }

  @override
  String get cartFreeReached => 'Yetkazish bepul';

  @override
  String get cartModePack => 'Qadoq';

  @override
  String get cartModeUnit => 'Blister';

  @override
  String cartLineInfo(Object mode, Object price, Object qty) {
    return '$mode, $qty dona — $price';
  }

  @override
  String get footerHours => 'Har kuni, 24 soat';

  @override
  String get footerCatalog => 'Katalog';

  @override
  String get footerHelp => 'Yordam';

  @override
  String get footerDocs => 'Hujjatlar';

  @override
  String get footerCompany => 'Kompaniya';

  @override
  String get footerPharmacies => 'Dorixonalar';

  @override
  String get footerContacts => 'Kontaktlar';

  @override
  String get footerLegal =>
      'Kuryer orqali faqat retseptsiz dorilar va boshqa tovarlar yetkaziladi. Retseptli dorilar filialda elektron retsept bilan beriladi. Narx barcha filiallarda bir xil va buyurtma berilgach o‘zgarmaydi.';

  @override
  String footerCopyright(Object year) {
    return '© $year DarmonGo. Barcha huquqlar himoyalangan.';
  }

  @override
  String get footerPayments => 'To‘lov usullari';

  @override
  String get footerAppStore => 'App Store';

  @override
  String get footerGooglePlay => 'Google Play';

  @override
  String get footerAppsSoon => 'Mobil ilova tez orada';

  @override
  String get bottomNavHome => 'Bosh sahifa';

  @override
  String get bottomNavCatalog => 'Katalog';

  @override
  String get bottomNavCart => 'Savat';

  @override
  String get bottomNavFavorites => 'Sevimlilar';

  @override
  String get bottomNavProfile => 'Profil';

  @override
  String get bottomNavLabel => 'Asosiy menyu';

  @override
  String get checkoutHeaderTitle => 'Rasmiylashtirish';

  @override
  String get checkoutHeaderSecure => 'Xavfsiz rasmiylashtirish';

  @override
  String checkoutHeaderHelp(Object phone) {
    return 'Yordam: $phone';
  }

  @override
  String get homeBenefitDeliveryTitle => 'Yetkazish bepul';

  @override
  String homeBenefitDeliveryText(Object fee, Object threshold) {
    return '$threshold dan ortiq xaridda, aks holda $fee';
  }

  @override
  String get homeBenefitNearestTitle => 'Eng yaqin filialdan';

  @override
  String get homeBenefitNearestText =>
      'Buyurtmani sizga eng yaqin filial yig‘adi';

  @override
  String homeBenefitBranchesTitle(int count) {
    return '$count ta filial, 24/7';
  }

  @override
  String homeBenefitBranchesText(Object minutes) {
    return 'Olib ketishga $minutes daqiqada tayyor';
  }

  @override
  String get homeBenefitSplitTitle => 'Qadoqni bo‘lib sotamiz';

  @override
  String get homeBenefitSplitText => 'Kerakli miqdorni blister bilan oling';

  @override
  String get homeSeoTitle => 'DarmonGo — Toshkentdagi onlayn dorixona';

  @override
  String get homeCatalogCta => 'Katalogga o‘tish';

  @override
  String get homeBannersAria => 'Aksiya bannerlari';

  @override
  String homeSlideOf(Object i, Object n) {
    return '$i / $n';
  }

  @override
  String get homeBannerCta => 'Batafsil';

  @override
  String get homePrevSlide => 'Oldingi banner';

  @override
  String get homeNextSlide => 'Keyingi banner';

  @override
  String get homePrevItems => 'Oldingi mahsulotlar';

  @override
  String get homeNextItems => 'Keyingi mahsulotlar';

  @override
  String get homeSpecial => 'Maxsus toifalar';

  @override
  String get homeAll => 'Barchasi';

  @override
  String get homeSeeAll => 'Barchasini ko‘rish';

  @override
  String get homeTabHits => 'Xitlar';

  @override
  String get homeTabPriceDrops => 'Narxi tushdi';

  @override
  String get homeTabNew => 'Yangi';

  @override
  String get homeTabProductOfDay => 'Kun mahsuloti';

  @override
  String get homePromosAria => 'Aksiyalar';

  @override
  String get homeBrands => 'Mashhur brendlar';

  @override
  String get homeRecommends => 'DarmonGo tavsiya qiladi';

  @override
  String get homeLinkForms => 'Dori shakllari';

  @override
  String get homeLinkSubstances => 'Ta’sir qiluvchi moddalar';

  @override
  String get homeLinkManufacturers => 'Ishlab chiqaruvchilar';

  @override
  String get homeLinkBrands => 'Barcha brendlar';

  @override
  String get homeAdvantages => 'Afzalliklarimiz';

  @override
  String get homeAdvQuality => 'Sifat kafolati';

  @override
  String get homeAdvLicense => 'Litsenziyalangan dorixonalar';

  @override
  String get homeAdvDelivery => 'Yetkazib berish shartlari';

  @override
  String get homeAlphabet => 'Dorilar alifbo bo‘yicha';

  @override
  String get homeSearchByForm => 'Dori shakli bo‘yicha qidirish';

  @override
  String get homeSeoText1 =>
      'DarmonGo — Toshkentdagi dorixonalar tarmog‘i. Saytda dori va tibbiy mahsulotlarni toping, narxini solishtiring va buyurtmani eng yaqin filialdan oling yoki uyingizgacha yetkazib berishni tanlang.';

  @override
  String homeSeoText2(int count, Object minutes, Object threshold) {
    return '$count ta filial kecha-kunduz ishlaydi, buyurtma $minutes daqiqada yig‘iladi. $threshold dan ortiq xaridda yetkazish bepul. Narx barcha filiallarda bir xil va buyurtma berilgach o‘zgarmaydi.';
  }

  @override
  String get homeSeoText2Short =>
      'Narx barcha filiallarda bir xil va buyurtma berilgach o‘zgarmaydi.';

  @override
  String get infoPageGroupHelp => 'Yordam';

  @override
  String get infoPageGroupDocs => 'Hujjatlar';

  @override
  String get infoPageGroupCompany => 'Kompaniya';

  @override
  String get infoPageContacts => 'Kontaktlar';

  @override
  String infoPageUpdated(Object date) {
    return 'Yangilangan sana: $date';
  }

  @override
  String get infoPageToc => 'Mundarija';

  @override
  String get infoPageSeller => 'Sotuvchi';

  @override
  String get infoPageSellerName => 'Nomi';

  @override
  String get infoPageSellerTin => 'STIR';

  @override
  String get infoPageSellerLicense => 'Litsenziya';

  @override
  String get infoPageSellerAddress => 'Manzil';

  @override
  String get infoPagePrint => 'Chop etish';

  @override
  String infoPageDocPicker(Object title) {
    return 'Hujjat: $title';
  }

  @override
  String get infoPageNavLabel => 'Ma’lumot sahifalari';

  @override
  String get infoPageEmpty => '—';

  @override
  String get infoPagePdf => 'PDF yuklab olish';

  @override
  String get contactsTitle => 'Kontaktlar';

  @override
  String get contactsCallCenter => 'Aloqa markazi';

  @override
  String get contactsCallCenterSub => 'Har kuni, 24 soat';

  @override
  String get contactsAllPharmacies => 'Barcha dorixonalar manzillari';

  @override
  String get contactsMapLabel => 'DarmonGo dorixonalari xaritasi';

  @override
  String get contactsFormTitle => 'Bizga yozing';

  @override
  String get contactsFormSub => 'Shikoyat, taklif yoki savol — javob beramiz.';

  @override
  String get contactsName => 'Ism';

  @override
  String get contactsNamePh => 'Ismingiz';

  @override
  String get contactsPhone => 'Telefon';

  @override
  String get contactsTopic => 'Mavzu';

  @override
  String get contactsTopicPh => 'Buyurtma, dori sifati, yetkazib berish…';

  @override
  String get contactsTopicOrder => 'Buyurtma';

  @override
  String get contactsTopicQuality => 'Dori sifati';

  @override
  String get contactsTopicDelivery => 'Yetkazib berish';

  @override
  String get contactsTopicPartnership => 'Hamkorlik';

  @override
  String get contactsTopicOther => 'Boshqa';

  @override
  String get contactsOrderNumber => 'Buyurtma raqami';

  @override
  String get contactsOrderNumberPh => 'Masalan, DG-240118 (ixtiyoriy)';

  @override
  String get contactsMessage => 'Xabar';

  @override
  String get contactsMessagePh => 'Xabaringiz';

  @override
  String get contactsConsent =>
      'Shaxsiy ma’lumotlarimni qayta ishlashga roziman';

  @override
  String get contactsSubmit => 'Yuborish';

  @override
  String get contactsSending => 'Yuborilmoqda…';

  @override
  String get contactsSent => 'Murojaatingiz qabul qilindi';

  @override
  String contactsSentText(Object id) {
    return 'Tez orada javob beramiz. Murojaat raqami: $id';
  }

  @override
  String get contactsSendAnother => 'Yana yozish';

  @override
  String get contactsErrName => 'Ismingizni kiriting';

  @override
  String get contactsErrPhone =>
      'Telefon raqamini to‘liq kiriting: +998 XX XXX-XX-XX';

  @override
  String get contactsErrTopic => 'Mavzuni tanlang';

  @override
  String get contactsErrMessage => 'Xabar kamida 5 ta belgidan iborat bo‘lsin';

  @override
  String get contactsErrConsent => 'Davom etish uchun rozilik kerak';

  @override
  String get contactsErrGeneric => 'Yuborib bo‘lmadi. Qayta urinib ko‘ring.';

  @override
  String get notFoundTitle => 'Sahifa topilmadi';

  @override
  String get notFoundText => 'Havola eskirgan yoki manzilda xato bor.';

  @override
  String get notFoundSearchPh => 'Dori yoki modda nomini qidiring';

  @override
  String get notFoundHome => 'Bosh sahifa';

  @override
  String get notFoundCatalog => 'Katalog';

  @override
  String get notFoundPopular => 'Ko‘p qidiriladi';

  @override
  String get productBadgeNew => 'Yangi';

  @override
  String get productBadgeHit => 'Xit';

  @override
  String get productFavorite => 'Sevimlilarga qo‘shish';

  @override
  String get productUnfavorite => 'Sevimlilardan olib tashlash';

  @override
  String get productRxInBranch => 'Retsept bilan, filialda';

  @override
  String get productOutOfStock => 'Mavjud emas';

  @override
  String get productInStock => 'Mavjud';

  @override
  String productInBranch(Object place) {
    return '${place}da bor';
  }

  @override
  String get productOtherBranches => 'Boshqa filiallarda bor';

  @override
  String productPerUnit(Object price, Object unit) {
    return '$unit: $price';
  }

  @override
  String get productToCart => 'Savatga';

  @override
  String productAddAria(Object name) {
    return '$name — savatga qo‘shish';
  }

  @override
  String get productQuickBuy => '1 bosishda sotib olish';

  @override
  String get filtersTitle => 'Filtrlar';

  @override
  String get filtersAvailability => 'Mavjudlik';

  @override
  String filtersInBranch(Object place) {
    return '$place filialida bor';
  }

  @override
  String get filtersInBranchAny => 'Tanlangan filialda bor';

  @override
  String filtersInBranchShort(Object place) {
    return '${place}da bor';
  }

  @override
  String get filtersDeliveryAllowed => 'Yetkazib berish mumkin';

  @override
  String get filtersRx => 'Retsept';

  @override
  String get filtersOtc => 'Retseptsiz';

  @override
  String get filtersRxOnly => 'Retsept bilan';

  @override
  String get filtersPartial => 'Bo‘lib sotish';

  @override
  String get filtersPartialLabel => 'Blister bilan sotiladi';

  @override
  String get filtersSymptom => 'Simptom';

  @override
  String get filtersForm => 'Dori shakli';

  @override
  String get filtersPrice => 'Narx, so‘m';

  @override
  String get filtersBrand => 'Brend';

  @override
  String get filtersCountry => 'Ishlab chiqaruvchi mamlakat';

  @override
  String get filtersPriceFrom => 'dan';

  @override
  String get filtersPriceTo => 'gacha';

  @override
  String get filtersPriceFromAria => 'Eng kam narx';

  @override
  String get filtersPriceToAria => 'Eng yuqori narx';

  @override
  String filtersPriceFromChip(Object price) {
    return '$price dan';
  }

  @override
  String filtersPriceToChip(Object price) {
    return '$price gacha';
  }

  @override
  String filtersShowMore(Object count) {
    return 'Yana ko‘rsatish ($count)';
  }

  @override
  String get filtersShowLess => 'Kamroq ko‘rsatish';

  @override
  String get filtersClear => 'Filtrlarni tozalash';

  @override
  String get filtersClearShort => 'Tozalash';

  @override
  String filtersRemoveChip(Object label) {
    return 'Filtrni olib tashlash: $label';
  }

  @override
  String listingProductsCount(int count) {
    return '$count ta mahsulot';
  }

  @override
  String listingResultsCount(Object count) {
    return '$count ta mahsulot topildi';
  }

  @override
  String get listingSortLabel => 'Saralash:';

  @override
  String get listingSortAria => 'Saralash tartibi';

  @override
  String get listingSortRelevance => 'Avval mosroqlari';

  @override
  String get listingSortPopular => 'Avval mashhurlari';

  @override
  String get listingSortPriceAsc => 'Avval arzonlari';

  @override
  String get listingSortPriceDesc => 'Avval qimmatlari';

  @override
  String get listingSortNew => 'Avval yangilari';

  @override
  String get listingSortName => 'Nomi bo‘yicha';

  @override
  String get listingSortShortRelevance => 'Mosroqlari';

  @override
  String get listingSortShortPopular => 'Mashhurlari';

  @override
  String get listingSortShortPriceAsc => 'Arzonlari';

  @override
  String get listingSortShortPriceDesc => 'Qimmatlari';

  @override
  String get listingSortShortNew => 'Yangilari';

  @override
  String get listingSortShortName => 'Nomi bo‘yicha';

  @override
  String get listingViewAria => 'Ko‘rinish';

  @override
  String get listingViewGrid => 'Plitka';

  @override
  String get listingViewList => 'Ro‘yxat';

  @override
  String get listingShow => 'Ko‘rsatish';

  @override
  String listingShowCount(Object count) {
    return 'Ko‘rsatish — $count ta';
  }

  @override
  String get listingEmptyTitle => 'Hech narsa topilmadi';

  @override
  String get listingEmptyFiltered =>
      'Tanlangan filtrlarga mos mahsulot yo‘q. Filtrlarni o‘zgartiring yoki tozalang.';

  @override
  String get listingEmptyText => 'Bu bo‘limda hozircha mahsulot yo‘q.';

  @override
  String get listingToCatalog => 'Katalogga o‘tish';

  @override
  String get listingPagination => 'Sahifalar';

  @override
  String listingLoadMore(Object count) {
    return 'Yana $count ta ko‘rsatish';
  }

  @override
  String get listingLoading => 'Yuklanmoqda…';

  @override
  String get listingLoadMoreError => 'Yuklab bo‘lmadi. Qayta urinib ko‘ring.';

  @override
  String listingPageAria(Object n) {
    return '$n-sahifa';
  }

  @override
  String get listingNextPage => 'Keyingi sahifa';

  @override
  String get catalogTitle => 'Katalog';

  @override
  String get catalogDescription =>
      'DarmonGo katalogi: dori vositalari, vitaminlar, ona va bola, tibbiy buyumlar va boshqa bo‘limlar.';

  @override
  String catalogSectionsCount(int count) {
    return '$count ta bo‘lim';
  }

  @override
  String catalogMoreSections(int count) {
    return 'Yana $count ta bo‘lim';
  }

  @override
  String catalogProductsShort(int count) {
    return '$count ta mahsulot';
  }

  @override
  String get catalogAllProducts => 'Bo‘limdagi barcha mahsulotlar';

  @override
  String catalogCategoryDescription(Object name) {
    return '$name — DarmonGo onlayn dorixonasida narxlar, mavjudlik va yetkazib berish.';
  }

  @override
  String get catalogDiscountsTitle => 'Chegirmalar';

  @override
  String get catalogDiscountsDescription =>
      'Narxi tushgan dorilar va mahsulotlar — DarmonGo.';

  @override
  String get catalogCollectionHits => 'Xitlar';

  @override
  String get catalogCollectionNew => 'Yangi mahsulotlar';

  @override
  String get catalogCollectionPartial => 'Blister bilan sotiladi';

  @override
  String get directoryBrandsTitle => 'Brendlar';

  @override
  String get directoryBrandsDescription =>
      'Dori va mahsulot brendlari alifbo bo‘yicha — DarmonGo.';

  @override
  String directoryBrandsCount(int count) {
    return '$count ta brend';
  }

  @override
  String get directoryBrandSearchPh => 'Brend nomi';

  @override
  String get directoryPopularBrands => 'Mashhur brendlar';

  @override
  String get directoryAllBrands => 'Barcha brendlar';

  @override
  String directoryLetterNote(Object letter) {
    return '«$letter» harfi';
  }

  @override
  String directorySearchNote(Object q) {
    return '«$q» bo‘yicha';
  }

  @override
  String get directoryAlphabet => 'Alifbo';

  @override
  String directoryProductsCount(int count) {
    return '$count ta mahsulot';
  }

  @override
  String get directoryNothingFound => 'Hech narsa topilmadi';

  @override
  String get directoryNothingFoundText =>
      'Imloni tekshiring yoki boshqa harfni tanlang.';

  @override
  String get directoryManufacturersTitle => 'Ishlab chiqaruvchilar';

  @override
  String get directoryManufacturersDescription =>
      'Dori ishlab chiqaruvchilar va mamlakatlar ro‘yxati — DarmonGo.';

  @override
  String directoryCountShort(Object count) {
    return '$count ta';
  }

  @override
  String get directoryManufacturerSearchPh => 'Ishlab chiqaruvchi nomi';

  @override
  String get directoryCountries => 'Mamlakatlar';

  @override
  String get directoryAllCountries => 'Barcha mamlakatlar';

  @override
  String get directorySubstancesTitle => 'Ta’sir qiluvchi moddalar';

  @override
  String directorySubstancesCount(int count) {
    return '$count ta modda';
  }

  @override
  String get directorySubstanceSearchPh => 'Modda nomi, masalan omeprazol';

  @override
  String get directorySubstancesIntro =>
      'Bir xil ta’sir qiluvchi moddali dorilar — analoglar. Moddani tanlab, narxlarni solishtiring.';

  @override
  String get directoryFormsTitle => 'Dori shakllari';

  @override
  String get directoryFormsDescription =>
      'Tabletka, sirop, sprey va boshqa dori shakllari — DarmonGo.';

  @override
  String directoryFormsCount(int count) {
    return '$count ta shakl';
  }

  @override
  String directoryFormItemDescription(Object count, Object name) {
    return '$name: $count ta mahsulot — DarmonGo onlayn dorixonasi.';
  }

  @override
  String directoryBrandsItemDescription(Object count, Object name) {
    return '$name: $count ta mahsulot — narxlar va mavjudlik, DarmonGo.';
  }

  @override
  String directoryManufacturersItemDescription(Object count, Object name) {
    return '$name mahsulotlari: $count ta — narxlar va mavjudlik, DarmonGo.';
  }

  @override
  String directorySubstancesItemDescription(Object count, Object name) {
    return '$name ta’sir qiluvchi moddali dorilar: $count ta — narxlarni solishtiring, DarmonGo.';
  }

  @override
  String directoryItemCardText(int count, Object forms, Object price) {
    return 'Shakllari: $forms. DarmonGo’da $count ta mahsulot, $price';
  }

  @override
  String directorySubstanceCard(Object name) {
    return 'Ta’sir qiluvchi modda: $name';
  }

  @override
  String directorySubstanceCardText(int count, Object forms) {
    return '$count ta dori, arzonidan qimmatiga. Shakllari: $forms. Tanlashdan oldin shifokor bilan maslahatlashing';
  }

  @override
  String get directoryAlphabetTitle => 'Dorilar alifbo bo‘yicha';

  @override
  String directoryLetterTitle(Object letter) {
    return 'Dorilar: «$letter» harfi';
  }

  @override
  String directoryLetterNoteLong(Object letter) {
    return '«$letter» harfi bilan boshlanadigan dorilar va tovarlar';
  }

  @override
  String directoryNamesCount(int count) {
    return '$count ta nom';
  }

  @override
  String directoryLetterEmpty(Object letter) {
    return '«$letter» harfi bilan boshlanadigan nom yo‘q';
  }

  @override
  String directoryMoreNames(Object count) {
    return 'Keyingi $count ta nom';
  }

  @override
  String get directoryOthers => 'Boshqalar';

  @override
  String get searchPageCrumb => 'Qidiruv';

  @override
  String searchPageTitle(Object q) {
    return '«$q» bo‘yicha';
  }

  @override
  String get searchPageTitleEmpty => 'Qidiruv';

  @override
  String searchPageResultsCount(int count) {
    return '$count ta natija';
  }

  @override
  String get searchPageEnterQuery => 'Nimani qidiramiz?';

  @override
  String get searchPageEnterQueryText =>
      'Dori, ta’sir qiluvchi modda yoki ishlab chiqaruvchi nomini kamida 2 ta belgi bilan kiriting.';

  @override
  String get searchPageToCatalog => 'Katalogga o‘tish';

  @override
  String get searchPageTabsAria => 'Natija turlari';

  @override
  String get searchPageTabProducts => 'Dorilar';

  @override
  String get searchPageTabSubstances => 'Moddalar';

  @override
  String get searchPageTabBrands => 'Brendlar';

  @override
  String searchPageSubstanceCard(Object name) {
    return 'Ta’sir qiluvchi modda: $name';
  }

  @override
  String searchPageSubstanceCardText(int count) {
    return '$count ta dori shu moddadan iborat — narxlarni solishtiring va analogni tanlang';
  }

  @override
  String searchPageNothing(Object q) {
    return '«$q» bo‘yicha hech narsa topilmadi';
  }

  @override
  String get searchPageNothingText =>
      'Imloni tekshiring yoki ta’sir qiluvchi modda nomi bilan qidiring.';

  @override
  String pdpMetaDescription(Object name, Object price) {
    return '$name — $price. Toshkentdagi DarmonGo dorixonalaridan olib ketish yoki uyga yetkazib berish.';
  }

  @override
  String get pdpBuyAria => 'Xarid';

  @override
  String get pdpModeAria => 'Qanday sotib olasiz';

  @override
  String get pdpPack => 'Qadoq';

  @override
  String pdpOne(Object unit) {
    return '1 $unit';
  }

  @override
  String get pdpOnePack => '1 qadoq';

  @override
  String pdpWholePack(Object price) {
    return 'Butun qadoq — $price';
  }

  @override
  String pdpPackHas(Object n, Object price, Object unit) {
    return 'Qadoqda $n $unit; 1 $unit — $price';
  }

  @override
  String get pdpQtyAria => 'Miqdor';

  @override
  String get pdpToCart => 'Savatga';

  @override
  String get pdpOutOfStock => 'Mavjud emas';

  @override
  String get pdpQuickBuy => '1 bosishda sotib olish';

  @override
  String pdpInBranch(Object place) {
    return '$place filialida bor';
  }

  @override
  String pdpNotInBranch(Object place) {
    return '$place filialida yo‘q';
  }

  @override
  String pdpStockSplit(Object packs, Object unit, Object units) {
    return '$packs qadoq yoki $units $unit';
  }

  @override
  String pdpStockPacks(Object packs) {
    return '$packs qadoq';
  }

  @override
  String get pdpOtherBranches =>
      'Boshqa filiallarda bor — buyurtmani o‘sha filial yig‘adi';

  @override
  String get pdpNowhere => 'Hozircha hech bir filialda yo‘q';

  @override
  String get pdpPickupFree => 'Olib ketish — bepul';

  @override
  String pdpPickupReady(Object minutes) {
    return 'Bugun, $minutes daqiqada tayyor';
  }

  @override
  String get pdpPickupOther => 'Barcha dorilar bor eng yaqin filialdan';

  @override
  String pdpDeliveryFee(Object fee) {
    return 'Yetkazib berish — $fee';
  }

  @override
  String pdpDeliveryFree(Object threshold) {
    return '$threshold dan ortiq xaridda bepul';
  }

  @override
  String get pdpNoDelivery => 'Yetkazib berilmaydi';

  @override
  String get pdpNoDeliveryRx => 'Retseptli dori — faqat filialdan olib ketish';

  @override
  String get pdpNoDeliveryCold => 'Sovuq zanjir — faqat filialdan olib ketish';

  @override
  String pdpBranchesMap(int count) {
    return '$count ta filialda bor — xaritada ko‘rish';
  }

  @override
  String get pdpFavorite => 'Sevimlilarga qo‘shish';

  @override
  String get pdpUnfavorite => 'Sevimlilarda';

  @override
  String pdpStickySub(Object mode, Object qty) {
    return '$mode, $qty dona tanlangan';
  }

  @override
  String get pdpBadgeRx => 'Retsept bilan';

  @override
  String get pdpBadgeOtc => 'Retseptsiz';

  @override
  String pdpBadgeSplit(Object unit) {
    return '$unit bilan sotiladi';
  }

  @override
  String get pdpBadgeCold => 'Sovuq zanjir';

  @override
  String get pdpFactInn => 'Ta’sir qiluvchi modda';

  @override
  String get pdpFactMaker => 'Ishlab chiqaruvchi';

  @override
  String get pdpFactBrand => 'Brend';

  @override
  String get pdpFactForm => 'Dori shakli';

  @override
  String get pdpFactPack => 'Qadoqda';

  @override
  String pdpFactPackValue(Object n, Object unit) {
    return '$n $unit';
  }

  @override
  String get pdpFactStorage => 'Saqlash sharoiti';

  @override
  String get pdpFactExpiry => 'Yaroqlilik muddati';

  @override
  String get pdpReadInstruction => 'Yo‘riqnomani to‘liq o‘qish';

  @override
  String get pdpWarnContra =>
      'Qarshi ko‘rsatmalar bor. Qo‘llashdan oldin mutaxassis bilan maslahatlashing.';

  @override
  String get pdpWarnConsult =>
      'Qo‘llashdan oldin mutaxassis bilan maslahatlashing.';

  @override
  String get pdpTabsAria => 'Mahsulot haqida';

  @override
  String get pdpTabDescription => 'Tavsif';

  @override
  String get pdpTabInstruction => 'Yo‘riqnoma';

  @override
  String get pdpTabAnalogs => 'Analoglar';

  @override
  String get pdpTabBranches => 'Filiallarda';

  @override
  String get pdpToc => 'Yo‘riqnoma mundarijasi';

  @override
  String get pdpInsComposition => 'Tarkibi';

  @override
  String get pdpInsIndications => 'Qo‘llanilishi';

  @override
  String get pdpInsContraindications => 'Qarshi ko‘rsatmalar';

  @override
  String get pdpInsDosage => 'Qo‘llash usuli va dozasi';

  @override
  String get pdpInsSideEffects => 'Nojo‘ya ta’sirlari';

  @override
  String get pdpInsStorage => 'Saqlash sharoiti';

  @override
  String get pdpAnalogsTitle => 'Analoglar — ta’sir qiluvchi moddasi bir xil';

  @override
  String get pdpAlsoTitle => 'Ko‘pincha birga olishadi';

  @override
  String get quickBuyTitle => '1 bosishda sotib olish';

  @override
  String get quickBuyQty => 'Miqdor';

  @override
  String get quickBuyPickup => 'Olib ketish';

  @override
  String quickBuyPickupValue(Object branch, Object minutes) {
    return 'DarmonGo $branch, $minutes daqiqada tayyor';
  }

  @override
  String get quickBuyChange => 'O‘zgartirish';

  @override
  String get quickBuyPhone => 'Telefon';

  @override
  String get quickBuyPayment => 'To‘lov';

  @override
  String get quickBuyPayAtBranch => 'Filialda to‘lash';

  @override
  String get quickBuyErx => 'Elektron retsept raqami';

  @override
  String get quickBuyErxPlaceholder => 'Masalan, 2611-0045-7781';

  @override
  String get quickBuyNotEnoughHere =>
      'Tanlangan filialda yetarli emas. Boshqa filialni tanlang yoki miqdorni kamaytiring.';

  @override
  String quickBuySubmit(Object total) {
    return 'Buyurtma berish — $total';
  }

  @override
  String get quickBuySending => 'Yuborilmoqda…';

  @override
  String quickBuyNote(Object hours) {
    return 'Buyurtma $hours soat saqlanadi. Narx buyurtma berilgach o‘zgarmaydi.';
  }

  @override
  String get orderErrorsNetworkError =>
      'Aloqa uzildi. Qayta urinib ko‘ring — buyurtma ikki marta yaratilmaydi.';

  @override
  String get orderErrorsRxDeliveryNotAllowed =>
      'Savatda retseptli dori bor — bu buyurtmani faqat filialdan olib ketish mumkin.';

  @override
  String get orderErrorsInsufficientStock =>
      'Hech bir filialda savatdagi barcha dorilar birga yo‘q.';

  @override
  String get orderErrorsDeliveryOutOfZone =>
      'Manzil yetkazish hududidan tashqarida.';

  @override
  String get orderErrorsColdChainPickupOnly =>
      'Sovuq zanjir talab qilinadigan dorilar kuryer orqali yetkazilmaydi.';

  @override
  String get orderErrorsPartialSaleNotAllowed =>
      'Bu dori faqat butun qadoq bilan sotiladi.';

  @override
  String get orderErrorsErxRequired =>
      'Elektron retsept raqamini kiriting (kamida 4 belgi).';

  @override
  String get orderErrorsPaymentMethodNotAllowed =>
      'Yetkazib berishda faqat onlayn to‘lov: Payme, Click yoki karta.';

  @override
  String get orderErrorsValidationError => 'Ma’lumotlarni tekshiring.';

  @override
  String get orderErrorsUnauthorized => 'Qaytadan kiring.';

  @override
  String get orderErrorsNotFound => 'Topilmadi.';

  @override
  String get orderErrorsRateLimited =>
      'Juda ko‘p urinish. Birozdan keyin qayta urinib ko‘ring.';

  @override
  String get orderErrorsUnknown => 'Nimadir xato ketdi. Qayta urinib ko‘ring.';

  @override
  String branchStockMetaTitle(Object name) {
    return '$name — filiallarda mavjudlik';
  }

  @override
  String get branchStockCrumb => 'Filiallarda mavjudlik';

  @override
  String branchStockTitle(int count) {
    return '$count ta filialda bor';
  }

  @override
  String branchStockPrices(Object pack, Object unit, Object unitPrice) {
    return 'Qadoq — $pack, $unit — $unitPrice';
  }

  @override
  String branchStockPackPrice(Object pack) {
    return 'Qadoq — $pack';
  }

  @override
  String get branchStockViewAria => 'Ko‘rinish';

  @override
  String get branchStockList => 'Ro‘yxat';

  @override
  String get branchStockMap => 'Xarita';

  @override
  String get branchStockSearch => 'Manzil yoki tuman';

  @override
  String get branchStockNearestFirst => 'Avval eng yaqini';

  @override
  String get branchStockNearest => 'Eng yaqin';

  @override
  String get branchStockOpen247 => 'Ochiq, 24/7';

  @override
  String get branchStockOpen => 'Ochiq';

  @override
  String branchStockStock(Object value) {
    return 'Qoldiq: $value';
  }

  @override
  String get branchStockPickHere => 'Shu filialdan olish';

  @override
  String branchStockMore(int count) {
    return 'Yana $count ta filial';
  }

  @override
  String get branchStockEmpty => 'Bu shartlarga mos filial topilmadi.';

  @override
  String get branchStockMapLabel => 'Filiallar xaritasi';

  @override
  String get checkoutSummaryTitle => 'Buyurtmangiz';

  @override
  String checkoutUntilFree(Object amount) {
    return 'Yana $amount dan ortiq xarid qiling — yetkazish bepul bo‘ladi';
  }

  @override
  String get checkoutTotal => 'Jami';

  @override
  String get checkoutSending => 'Yuborilmoqda…';

  @override
  String get checkoutStepCart => 'Savat';

  @override
  String get checkoutStepMethod => 'Olish usuli';

  @override
  String get checkoutStepPay => 'To‘lov';

  @override
  String get checkoutStepDone => 'Tayyor';

  @override
  String get checkoutStepsAria => 'Rasmiylashtirish qadamlari';

  @override
  String checkoutStepOf(Object label, Object n) {
    return '$n-qadam: $label';
  }

  @override
  String checkoutStepsTotal(Object count) {
    return '$count qadamdan';
  }

  @override
  String get checkoutPickup => 'Olib ketish';

  @override
  String get checkoutDelivery => 'Yetkazib berish';

  @override
  String get checkoutFree => 'Bepul';

  @override
  String get checkoutMethodAria => 'Buyurtmani olish usuli';

  @override
  String get checkoutRetry => 'Qayta urinish';

  @override
  String get checkoutFooterLegal => 'Ommaviy oferta va maxfiylik siyosati';

  @override
  String get checkoutMetaMethod => 'Rasmiylashtirish';

  @override
  String get checkoutMethodTitle => 'Buyurtmani qanday olasiz?';

  @override
  String checkoutRxPickupNote(Object names) {
    return 'Savatda retseptli dori bor ($names). Kuryer uni yetkazmaydi — buyurtmani filialdan olasiz va elektron retseptni ko‘rsatasiz.';
  }

  @override
  String get checkoutChooseBranchTitle => 'Filialni tanlang';

  @override
  String get checkoutOnlyFull =>
      'Faqat hamma dori bor filiallarni tanlash mumkin';

  @override
  String get checkoutMapBranches => 'Filiallar xaritasi';

  @override
  String get checkoutBranchSearch => 'Filial nomi yoki manzil';

  @override
  String get checkoutChooseBranch => 'Filialni tanlang.';

  @override
  String get checkoutNoBranches => 'Filial topilmadi.';

  @override
  String get checkoutNearest => 'Eng yaqin';

  @override
  String get checkoutOpen247 => 'Ochiq, 24/7';

  @override
  String get checkoutOpen => 'Ochiq';

  @override
  String checkoutMissing(int count) {
    return '$count ta mahsulot yo‘q';
  }

  @override
  String checkoutReadyIn(Object minutes) {
    return '$minutes daqiqada tayyor';
  }

  @override
  String checkoutMoreBranches(int count) {
    return 'Yana $count ta filial';
  }

  @override
  String checkoutHoldHours(Object hours) {
    return 'Buyurtma $hours soat saqlanadi';
  }

  @override
  String get checkoutAddressTitle => 'Yetkazish manzili';

  @override
  String get checkoutSavedAddresses => 'Saqlangan manzillar';

  @override
  String get checkoutAddressPlaceholder => 'Tuman, ko‘cha, uy';

  @override
  String get checkoutMapAddress => 'Manzil xaritasi';

  @override
  String get checkoutPinLabel => 'Manzil';

  @override
  String get checkoutPinMove => 'Xaritani bosib aniq joyni belgilang';

  @override
  String get checkoutPinSet => 'Xaritani bosib manzilni belgilang';

  @override
  String get checkoutMyLocation => 'Joylashuvimni aniqlash';

  @override
  String get checkoutLocating => 'Aniqlanmoqda…';

  @override
  String get checkoutLocateDenied =>
      'Joylashuvga ruxsat berilmadi — xaritada belgilang.';

  @override
  String get checkoutLocateUnavailable =>
      'Joylashuvni aniqlab bo‘lmadi — xaritada belgilang.';

  @override
  String get checkoutPinRequired => 'Manzilni xaritada belgilang.';

  @override
  String get checkoutAddressRequired => 'Manzilni kiriting.';

  @override
  String get checkoutApartment => 'Xonadon yoki ofis';

  @override
  String get checkoutApartmentPh => 'Masalan, 45';

  @override
  String get checkoutEntrance => 'Podyezd';

  @override
  String get checkoutFloor => 'Qavat';

  @override
  String get checkoutIntercom => 'Domofon kodi';

  @override
  String get checkoutComment => 'Izoh';

  @override
  String get checkoutCommentPh =>
      'Kuryer uchun izoh: masalan, qo‘ng‘iroq qilmang, xabar yozing';

  @override
  String checkoutCollectsKm(Object km, Object place) {
    return 'Buyurtmani $place filiali yig‘adi — $km';
  }

  @override
  String checkoutEta(Object minutes) {
    return 'Taxminiy vaqt: $minutes daqiqa';
  }

  @override
  String checkoutFeeLine(Object fee, Object threshold) {
    return 'Yetkazish: $fee, $threshold dan ortiq — bepul';
  }

  @override
  String get checkoutOutOfZoneTitle => 'Bu manzilga hozircha yetkaza olmaymiz';

  @override
  String get checkoutOutOfZoneText =>
      'Manzil yetkazish hududidan tashqarida. Buyurtmani eng yaqin filialdan olib ketishingiz mumkin.';

  @override
  String get checkoutToPickup => 'Olib ketishga o‘tish';

  @override
  String get checkoutOtherAddress => 'Boshqa manzil';

  @override
  String get checkoutBackToCart => 'Savatga qaytish';

  @override
  String get checkoutRecipient => 'Qabul qiluvchi';

  @override
  String get checkoutName => 'Ism';

  @override
  String get checkoutPhone => 'Telefon';

  @override
  String get checkoutOtherRecipient => 'Buyurtmani boshqa odam oladi';

  @override
  String get checkoutNameRequired => 'Ismni kiriting.';

  @override
  String get checkoutPhoneInvalid => 'Telefon raqamini to‘liq kiriting.';

  @override
  String get checkoutToPayment => 'To‘lovga o‘tish';

  @override
  String get checkoutRxNote =>
      'Retseptli dorini filialda farmatsevt elektron retsept bo‘yicha tekshiradi.';

  @override
  String checkoutPickupNote(Object hours) {
    return 'Buyurtma $hours soat saqlanadi. Narx buyurtma berilgach o‘zgarmaydi.';
  }

  @override
  String get checkoutDeliveryNote =>
      'Yetkazib berish faqat onlayn to‘lov bilan: Payme, Click yoki karta. Kuryerga topshirish kodi buyurtmadan keyin beriladi.';

  @override
  String get cartPageTitle => 'Savat';

  @override
  String get cartPageForYou => 'Siz uchun';

  @override
  String get cartPagePack => 'Qadoq';

  @override
  String get cartPageRxBadge => 'Rx — faqat filialda';

  @override
  String get cartPageRxNeeded => 'Elektron retsept kerak bo‘ladi';

  @override
  String cartPageInPlace(Object place) {
    return '${place}da bor';
  }

  @override
  String cartPageNotEnoughPlace(Object place) {
    return '${place}da yetarli emas — boshqa filial yig‘adi';
  }

  @override
  String cartPagePerUnit(Object price, Object unit) {
    return '$price / $unit';
  }

  @override
  String cartPageQtyAria(Object name) {
    return '$name — miqdor';
  }

  @override
  String cartPageSelectAria(Object name) {
    return '$name — buyurtmaga qo‘shish';
  }

  @override
  String cartPageRemoveAria(Object name) {
    return '$name — savatdan o‘chirish';
  }

  @override
  String get cartPageSelectAll => 'Hammasini tanlash';

  @override
  String get cartPageRemoveSelected => 'Tanlanganlarni o‘chirish';

  @override
  String cartPageGoods(Object count) {
    return 'Tovarlar, $count dona';
  }

  @override
  String get cartPageToCheckout => 'Rasmiylashtirishga o‘tish';

  @override
  String get cartPageCheckoutShort => 'Rasmiylashtirish';

  @override
  String get cartPagePriceFixed => 'Buyurtma berilgach narx o‘zgarmaydi.';

  @override
  String get cartPageFeeEstimated =>
      'Yetkazish narxi manzil tanlangach aniqlanadi.';

  @override
  String cartPageCollects(Object place) {
    return 'Buyurtmani $place filiali yig‘adi — barcha mahsulotlar bor';
  }

  @override
  String cartPageCollectsFallback(Object place) {
    return 'Tanlangan filialda hammasi yo‘q — buyurtmani $place filiali yig‘adi';
  }

  @override
  String get cartPageRxTitle => 'Retseptli dori kuryer orqali yetkazilmaydi';

  @override
  String cartPageRxText(Object names) {
    return 'Savatda retseptli dori bor ($names). Buyurtmani filialdan olasiz va elektron retseptni ko‘rsatasiz.';
  }

  @override
  String cartPageColdTitle(Object name) {
    return '$name faqat filialdan olinadi';
  }

  @override
  String get cartPageSomeItem => 'Mahsulot';

  @override
  String get cartPageChoosePickup => 'Olib ketishni tanlash';

  @override
  String cartPageShortTitle(Object name) {
    return '$name yetarli emas';
  }

  @override
  String get cartPageShortText =>
      'Hech bir filialda savatdagi barcha dorilar birga yo‘q. Shu dorini analogga almashtiring yoki savatdan olib tashlang.';

  @override
  String get cartPageRemoveFromCart => 'Savatdan olib tashlash';

  @override
  String get cartPageAnalogsHere => 'Analoglar:';

  @override
  String get cartPageReplace => 'Almashtirish';

  @override
  String get cartPageEmptyTitle => 'Savat bo‘sh';

  @override
  String get cartPageEmptyText =>
      'Katalogdan dori tanlang — buyurtmani eng yaqin filial yig‘adi.';

  @override
  String get cartPageToCatalog => 'Katalogga o‘tish';

  @override
  String cartPageStickyDelivery(int count) {
    return '$count ta mahsulot, yetkazish bilan';
  }

  @override
  String cartPageStickyPickup(int count) {
    return '$count ta mahsulot, olib ketish';
  }

  @override
  String get loginMetaTitle => 'Kirish';

  @override
  String get loginBrandTitle => 'Dori eshigingizgacha';

  @override
  String get loginBrandText =>
      'Eng yaqin filialdan tez va ishonchli yetkazib beramiz.';

  @override
  String get loginPerk1 => 'Buyurtmani eng yaqin filial yig‘adi';

  @override
  String get loginPerk2 => 'Holatini xaritada kuzatasiz';

  @override
  String get loginPerk3 => 'Retseptlar va cheklar bir joyda';

  @override
  String get loginTitle => 'Kirish yoki ro‘yxatdan o‘tish';

  @override
  String get loginSubtitle => 'Telefon raqamingizga SMS orqali kod yuboramiz.';

  @override
  String get loginPhone => 'Telefon raqami';

  @override
  String get loginTerms =>
      '<offer>Ommaviy oferta</offer> va shaxsiy ma’lumotlarni qayta ishlash shartlariga roziman';

  @override
  String get loginGetCode => 'Kod olish';

  @override
  String get loginAutoRegister =>
      'Raqam yangi bo‘lsa, hisob avtomatik ochiladi — alohida ro‘yxatdan o‘tish shart emas.';

  @override
  String get loginBack => 'Orqaga';

  @override
  String get loginCodeTitle => 'SMS kodni kiriting';

  @override
  String loginCodeSent(Object phone) {
    return '$phone raqamiga 4 xonali kod yuborildi.';
  }

  @override
  String get loginChangePhone => 'Raqamni o‘zgartirish';

  @override
  String get loginCodeLegend => 'SMS kod';

  @override
  String loginDigit(Object n) {
    return '$n-raqam';
  }

  @override
  String loginResendIn(Object time) {
    return 'Kodni qayta yuborish — $time';
  }

  @override
  String get loginResend => 'Kodni qayta yuborish';

  @override
  String get loginConfirm => 'Tasdiqlash';

  @override
  String get loginNoCode => 'Kod kelmadimi? Raqam to‘g‘riligini tekshiring.';

  @override
  String get loginCodeIncomplete => '4 xonali kodni kiriting.';

  @override
  String get loginCodeWrong =>
      'Kod noto‘g‘ri. Kodni qayta tekshiring yoki yangisini oling.';

  @override
  String get loginPhoneInvalid =>
      'Telefon raqamini to‘liq kiriting: 90 123-45-67.';

  @override
  String get loginTermsRequired =>
      'Davom etish uchun shartlarga rozilik bering.';

  @override
  String get loginRateLimited =>
      'Juda ko‘p urinish. Birozdan keyin qayta urinib ko‘ring.';

  @override
  String get loginNetworkError => 'Aloqa uzildi. Qayta urinib ko‘ring.';

  @override
  String get loginProfileTitle => 'Tanishib olaylik';

  @override
  String get loginProfileText =>
      'Ismingiz buyurtma va kuryer uchun kerak bo‘ladi.';

  @override
  String get loginName => 'Ism';

  @override
  String get loginNamePlaceholder => 'Ismingiz';

  @override
  String get loginNameRequired => 'Ismingizni kiriting.';

  @override
  String get loginLangLabel => 'Ilova va xabarlar tili';

  @override
  String get loginMarketing =>
      'Aksiya va yangiliklar haqida SMS olishga roziman (ixtiyoriy)';

  @override
  String get loginContinue => 'Davom etish';

  @override
  String get paymentTitle => 'To‘lov va tasdiqlash';

  @override
  String get paymentMethodTitle => 'To‘lov usuli';

  @override
  String get paymentMPayme => 'Payme';

  @override
  String get paymentMClick => 'Click';

  @override
  String get paymentMCard => 'Uzcard yoki Humo karta';

  @override
  String get paymentMCash => 'Naqd pul';

  @override
  String get paymentSPayme => 'Ilova orqali tez to‘lov';

  @override
  String get paymentSClick => 'Ilova orqali tez to‘lov';

  @override
  String get paymentSCard => 'Karta ma’lumotlari xavfsiz sahifada kiritiladi';

  @override
  String get paymentSCash => 'Filialda to‘lash';

  @override
  String get paymentCashNote =>
      'Naqd pul faqat filialdan olib ketishda qabul qilinadi. Kuryer orqali yetkazishda — faqat onlayn to‘lov.';

  @override
  String get paymentDemoNote =>
      'Demo: onlayn to‘lov simulyatsiya qilinadi — buyurtma darhol «to‘langan» bo‘ladi.';

  @override
  String get paymentErxTitle => 'Elektron retsept';

  @override
  String paymentErxText(Object names) {
    return '$names retsept bilan beriladi. DMED tizimidagi retsept raqamini kiriting — farmatsevt uni filialda tekshiradi.';
  }

  @override
  String get paymentErxPlaceholder => 'Retsept raqami, masalan 2611-0045-7781';

  @override
  String get paymentReview => 'Buyurtmani tekshiring';

  @override
  String get paymentMethodRow => 'Olish usuli';

  @override
  String paymentPickupLine(Object branch, Object minutes) {
    return 'Olib ketish — DarmonGo $branch, $minutes daqiqada tayyor';
  }

  @override
  String paymentDeliveryLine(Object address, Object minutes) {
    return 'Yetkazib berish — $address, taxminan $minutes daqiqa';
  }

  @override
  String get paymentChange => 'O‘zgartirish';

  @override
  String paymentLineInfo(Object mode, Object qty) {
    return '$mode, $qty dona';
  }

  @override
  String get paymentAgree =>
      '<link>Ommaviy oferta</link> va maxfiylik siyosatiga roziman';

  @override
  String get paymentPaymentRow => 'To‘lov';

  @override
  String get paymentConfirm => 'Buyurtmani tasdiqlash';

  @override
  String paymentTtlNote(Object minutes) {
    return 'To‘lov $minutes daqiqa ichida yakunlanmasa, band qilingan dorilar bo‘shatiladi.';
  }

  @override
  String get paymentGoneTitle => 'Dori siz to‘lov qilayotganda tugab qoldi';

  @override
  String get paymentGoneText =>
      'Savatni yangilang — narx va mavjudlik qayta hisoblanadi.';

  @override
  String get paymentRefreshCart => 'Savatni yangilash';

  @override
  String get paymentNetTitle => 'Aloqa uzildi';

  @override
  String get paymentNetText =>
      'Internet aloqasini tekshiring. Buyurtma ikki marta yaratilmaydi.';

  @override
  String get orderStatusAwaitingPayment => 'To‘lov kutilmoqda';

  @override
  String get orderStatusConfirmed => 'Qabul qilindi';

  @override
  String get orderStatusPicking => 'Yig‘ilmoqda';

  @override
  String get orderStatusReady => 'Tayyor';

  @override
  String get orderStatusInTransit => 'Yo‘lda';

  @override
  String get orderStatusDelivered => 'Yetkazildi';

  @override
  String get orderStatusCancelled => 'Bekor qilindi';

  @override
  String get orderStatusFailed => 'Amalga oshmadi';

  @override
  String get orderStatusReturned => 'Qaytarildi';

  @override
  String get orderStepAccepted => 'Qabul qilindi';

  @override
  String get orderStepPicking => 'Yig‘ilmoqda';

  @override
  String get orderStepReady => 'Tayyor';

  @override
  String get orderStepTransit => 'Yo‘lda';

  @override
  String get orderStepDelivered => 'Yetkazildi';

  @override
  String get orderStepHanded => 'Berildi';

  @override
  String orderApprox(Object time) {
    return 'taxm. $time';
  }

  @override
  String get orderDetails => 'Buyurtma tafsilotlari';

  @override
  String get orderAddress => 'Manzil';

  @override
  String get orderBranch => 'Filial';

  @override
  String orderApartment(Object n) {
    return '$n-xonadon';
  }

  @override
  String get orderPayment => 'To‘lov';

  @override
  String orderPaid(Object method) {
    return 'To‘langan — $method';
  }

  @override
  String orderUnpaid(Object method) {
    return 'To‘lanmagan — $method';
  }

  @override
  String orderRefunded(Object method) {
    return 'Pul qaytarildi — $method';
  }

  @override
  String get orderPayAtBranch => 'Filialda to‘lanadi — naqd';

  @override
  String get orderPmPayme => 'Payme';

  @override
  String get orderPmClick => 'Click';

  @override
  String get orderPmCard => 'Karta';

  @override
  String get orderPmCash => 'Naqd';

  @override
  String get orderDeliveryFee => 'Yetkazib berish';

  @override
  String get orderFree => 'Bepul';

  @override
  String get orderTotal => 'Jami';

  @override
  String get orderAcceptedTitle => 'Buyurtma qabul qilindi';

  @override
  String orderAcceptedText(Object number) {
    return '№ $number. SMS orqali xabar beramiz.';
  }

  @override
  String orderPickupAt(Object branch) {
    return 'Olib ketish: DarmonGo $branch';
  }

  @override
  String get orderDeliveryTo => 'Yetkazib berish manzili';

  @override
  String orderReadyAt(Object time) {
    return 'Taxminan $time da tayyor bo‘ladi';
  }

  @override
  String orderArriveAt(Object time) {
    return 'Taxminan $time da yetkaziladi';
  }

  @override
  String orderHold(Object hours) {
    return 'Buyurtma $hours soat saqlanadi';
  }

  @override
  String orderCollectsFrom(Object branch) {
    return 'Buyurtmani $branch filiali yig‘adi';
  }

  @override
  String get orderPickupCode => 'Olish kodi — filialda ayting';

  @override
  String get orderHandoverCode => 'Kuryerga topshirish kodi — kuryerga ayting';

  @override
  String get orderRxReminder =>
      'Retseptli dori: filialda elektron retsept tekshiriladi.';

  @override
  String get orderMapLabel => 'Buyurtma xaritasi';

  @override
  String get orderHome => 'Uy';

  @override
  String get orderTrack => 'Buyurtmani kuzatish';

  @override
  String get orderContinue => 'Xaridni davom ettirish';

  @override
  String get orderThanks => 'Rahmat! Sog‘ bo‘ling.';

  @override
  String get orderAppTitle => 'Holatni ilovada kuzating';

  @override
  String get orderAppSoon =>
      'Ilova tez orada — hozircha holat SMS va shu sahifada';

  @override
  String get orderTrackTitle => 'Buyurtma kuzatuvi';

  @override
  String get orderCrumbProfile => 'Profil';

  @override
  String get orderCrumbOrders => 'Buyurtmalarim';

  @override
  String orderOrderNo(Object number) {
    return 'Buyurtma № $number';
  }

  @override
  String get orderHeadCancelled => 'Buyurtma bekor qilindi';

  @override
  String get orderHeadDelivered => 'Buyurtma yetkazildi';

  @override
  String get orderHeadHanded => 'Buyurtma berildi';

  @override
  String get orderHeadAwaiting => 'To‘lov kutilmoqda';

  @override
  String orderHeadMinutes(Object minutes) {
    return 'Taxminan $minutes daqiqada yetib keladi';
  }

  @override
  String get orderHeadReadyCourier => 'Buyurtma tayyor — kuryer olib ketmoqda';

  @override
  String get orderHeadReadyPickup => 'Buyurtma tayyor — filialdan olib keting';

  @override
  String orderHeadArrive(Object time) {
    return 'Taxminan $time da yetib keladi';
  }

  @override
  String orderHeadReadyAt(Object time) {
    return 'Taxminan $time da tayyor bo‘ladi';
  }

  @override
  String orderHoldUntil(Object time) {
    return '$time gacha saqlanadi';
  }

  @override
  String get orderYandexRoute => 'Yandex’da yo‘l';

  @override
  String get orderPinBranch => 'Filial';

  @override
  String get orderPinCourier => 'Kuryer';

  @override
  String get orderMapLive => 'Kuryer joylashuvi xaritada jonli ko‘rsatiladi';

  @override
  String orderCourier(Object name) {
    return 'Kuryer: $name';
  }

  @override
  String get orderCourierSub => 'DarmonGo kuryeri';

  @override
  String get orderTellCourier => 'Kuryerga ayting:';

  @override
  String get orderTellBranch => 'Filialda ayting:';

  @override
  String get orderNoCodeNoOrder => 'Kodsiz buyurtma berilmaydi';

  @override
  String get orderHelp => 'Yordam kerakmi? Qo‘llab-quvvatlash';

  @override
  String get orderStatusReadyPickup => 'Olishga tayyor';

  @override
  String get orderStatusDeliveredPickup => 'Topshirildi';

  @override
  String get cancelButton => 'Buyurtmani bekor qilish';

  @override
  String get cancelTitle => 'Buyurtma bekor qilinsinmi?';

  @override
  String cancelText(Object number) {
    return '№ $number. Band qilingan dorilar filialga qaytariladi.';
  }

  @override
  String cancelTextPaid(Object number) {
    return '№ $number. Band qilingan dorilar filialga qaytariladi. Onlayn to‘langan pul kartangizga qaytariladi.';
  }

  @override
  String get cancelYes => 'Ha, bekor qilish';

  @override
  String get cancelNo => 'Ortga';

  @override
  String get cancelLateTitle => 'Buyurtmani endi bekor qilib bo‘lmaydi';

  @override
  String get cancelLateText =>
      'Filial yig‘ishni boshlagan. Savollar bo‘lsa, yordam xizmatiga yozing.';

  @override
  String get cancelHelp => 'Yordam';

  @override
  String get cancelNetTitle => 'Aloqa uzildi';

  @override
  String get cancelFailTitle => 'Bekor qilib bo‘lmadi. Qayta urinib ko‘ring.';

  @override
  String get cancelRetry => 'Qayta urinish';

  @override
  String get accountProfile => 'Profil';

  @override
  String get accountOrders => 'Buyurtmalarim';

  @override
  String get accountAddresses => 'Manzillarim';

  @override
  String get accountFavorites => 'Sevimlilar';

  @override
  String get accountPrescriptions => 'Retseptlarim';

  @override
  String get accountReceipts => 'Elektron cheklar';

  @override
  String get accountNotifications => 'Bildirishnomalar';

  @override
  String get accountSettings => 'Sozlamalar';

  @override
  String get accountMenu => 'Kabinet menyusi';

  @override
  String get accountNoName => 'Ism kiritilmagan';

  @override
  String get accountLogout => 'Chiqish';

  @override
  String get accountLogoutFull => 'Tizimdan chiqish';

  @override
  String accountToday(Object time) {
    return 'Bugun, $time';
  }

  @override
  String accountYesterday(Object time) {
    return 'Kecha, $time';
  }

  @override
  String accountCardDelivery(Object address) {
    return 'Yetkazib berish — $address';
  }

  @override
  String accountCardPickup(Object branch) {
    return 'Olib ketish — DarmonGo $branch';
  }

  @override
  String accountCardPickupCode(Object branch, Object code) {
    return 'Olib ketish — DarmonGo $branch, kod $code';
  }

  @override
  String get accountTotal => 'Jami';

  @override
  String get accountTrack => 'Kuzatish';

  @override
  String get accountReorder => 'Qayta buyurtma';

  @override
  String get accountReceipt => 'Chek';

  @override
  String get accountDetails => 'Tafsilotlar';

  @override
  String get accountReorderFailed =>
      'Savatga qo‘shib bo‘lmadi. Qayta urinib ko‘ring.';

  @override
  String get accountNameRequired => 'Ismingizni kiriting (1–60 belgi)';

  @override
  String get accountSaved => 'Saqlandi';

  @override
  String get accountSaveFailed => 'Saqlab bo‘lmadi. Qayta urinib ko‘ring.';

  @override
  String get accountEditProfile => 'Ma’lumotlarni tahrirlash';

  @override
  String get accountPersonal => 'Shaxsiy ma’lumotlar';

  @override
  String get accountName => 'Ism';

  @override
  String get accountPhone => 'Telefon';

  @override
  String get accountPhoneHint =>
      'Raqamni o‘zgartirish uchun yordam xizmatiga murojaat qiling';

  @override
  String get accountLang => 'Til';

  @override
  String get accountSave => 'Saqlash';

  @override
  String get accountActiveOrders => 'Faol buyurtmalar';

  @override
  String get accountAll => 'Barchasi';

  @override
  String get accountNoActive => 'Hozir faol buyurtma yo‘q.';

  @override
  String get accountToCatalog => 'Katalogga o‘tish';

  @override
  String get accountOrderTabs => 'Buyurtmalar guruhlari';

  @override
  String get accountTabActive => 'Faol';

  @override
  String get accountTabCompleted => 'Yakunlangan';

  @override
  String get accountTabCancelled => 'Bekor qilingan';

  @override
  String get accountEmptyActive => 'Faol buyurtmalar yo‘q';

  @override
  String get accountEmptyCompleted => 'Yakunlangan buyurtmalar yo‘q';

  @override
  String get accountEmptyCancelled => 'Bekor qilingan buyurtmalar yo‘q';

  @override
  String get accountEmptyActiveText =>
      'Dorilarni katalogdan tanlang — filialdan olib keting yoki uyga buyurtma qiling.';

  @override
  String get accountPrev => 'Oldingi';

  @override
  String get accountNext => 'Keyingi';

  @override
  String accountEntrance(Object n) {
    return '$n-podyezd';
  }

  @override
  String accountFloor(Object n) {
    return '$n-qavat';
  }

  @override
  String accountApartmentN(Object n) {
    return '$n-xonadon';
  }

  @override
  String accountIntercomN(Object n) {
    return 'domofon $n';
  }

  @override
  String get accountCancelHint =>
      'Filial yig‘ishni boshlaguncha buyurtmani bekor qilishingiz mumkin.';

  @override
  String accountDeliveryTo(Object address) {
    return 'Yetkazib berish: $address';
  }

  @override
  String accountCourierFrom(Object branch) {
    return 'Kuryer DarmonGo $branch filialidan olib keladi';
  }

  @override
  String get accountOpen247 => 'Ochiq, 24/7';

  @override
  String accountHandoverLine(Object code) {
    return 'Kuryerga aytiladigan kod: $code';
  }

  @override
  String accountPickupLineUntil(Object code, Object time) {
    return 'Olish kodi: $code — buyurtma $time gacha saqlanadi';
  }

  @override
  String accountPickupLine(Object code, Object hours) {
    return 'Olish kodi: $code — buyurtma $hours soat saqlanadi';
  }

  @override
  String get accountItems => 'Buyurtmadagi mahsulotlar';

  @override
  String accountLineMeta(Object mode, Object qty) {
    return '$mode, $qty dona';
  }

  @override
  String get accountPayment => 'To‘lov';

  @override
  String accountGoods(Object count) {
    return 'Tovarlar, $count dona';
  }

  @override
  String get accountPickup => 'Olib ketish';

  @override
  String get accountMethod => 'Usul';

  @override
  String get accountHelp => 'Yordam';

  @override
  String get accountReceiptsLink => 'Elektron cheklar';

  @override
  String get accountReceiptLater =>
      'Elektron chek buyurtma topshirilgach shu yerda paydo bo‘ladi.';

  @override
  String get accountLabelHome => 'Uy';

  @override
  String get accountLabelWork => 'Ish';

  @override
  String get accountLabelOther => 'Boshqa';

  @override
  String get accountDefault => 'Asosiy';

  @override
  String get accountOutOfZone => 'Hududdan tashqarida';

  @override
  String get accountEdit => 'Tahrirlash';

  @override
  String get accountDelete => 'O‘chirish';

  @override
  String get accountDeleteTitle => 'Manzil o‘chirilsinmi?';

  @override
  String get accountDeleteYes => 'Ha, o‘chirish';

  @override
  String get accountBack => 'Ortga';

  @override
  String get accountLocating => 'Joylashuv aniqlanmoqda…';

  @override
  String get accountLocateDenied =>
      'Joylashuvga ruxsat berilmadi. Xaritada nuqtani bosing.';

  @override
  String get accountLocateUnavailable =>
      'Joylashuvni aniqlab bo‘lmadi. Xaritada nuqtani bosing.';

  @override
  String get accountAddressRequired => 'Manzilni kiriting';

  @override
  String get accountPinRequired => 'Xaritada aniq joyni belgilang';

  @override
  String get accountLimitReached => 'Ko‘pi bilan 10 ta manzil saqlash mumkin';

  @override
  String get accountAddressLabel => 'Manzil';

  @override
  String get accountAddressPlaceholder => 'Tuman, ko‘cha, uy';

  @override
  String get accountHere => 'Shu yerda';

  @override
  String get accountMapLabel => 'Manzilni xaritada belgilash';

  @override
  String get accountMyLocation => 'Joylashuvim';

  @override
  String get accountPinMove => 'Pinni surib aniq joyni belgilang';

  @override
  String get accountPinSet => 'Xaritada uyingiz joylashgan nuqtani bosing';

  @override
  String accountInZone(Object branch, Object km) {
    return 'Manzil yetkazish hududida. Eng yaqin filial — $branch, $km';
  }

  @override
  String get accountNotInZone =>
      'Bu manzil yetkazish hududidan tashqarida. Manzilni saqlash mumkin, buyurtmani esa filialdan olib ketasiz.';

  @override
  String get accountAddressName => 'Manzil nomi';

  @override
  String get accountApartment => 'Xonadon yoki ofis';

  @override
  String get accountEntranceL => 'Podyezd';

  @override
  String get accountFloorL => 'Qavat';

  @override
  String get accountIntercom => 'Domofon kodi';

  @override
  String get accountMakeDefault => 'Asosiy manzil qilish';

  @override
  String get accountSaveAddress => 'Manzilni saqlash';

  @override
  String get accountAddAddress => 'Yangi manzil qo‘shish';

  @override
  String accountAddressCount(int count) {
    return '$count ta manzil';
  }

  @override
  String get accountNoAddresses => 'Saqlangan manzil yo‘q';

  @override
  String get accountNoAddressesText =>
      'Manzilni saqlang — keyingi buyurtmada uni qayta kiritmaysiz.';

  @override
  String get accountNewAddress => 'Yangi manzil';

  @override
  String get accountEditAddress => 'Manzilni tahrirlash';

  @override
  String get accountAddAllToCart => 'Hammasini savatga';

  @override
  String accountAddedToCart(int count) {
    return '$count ta mahsulot savatga qo‘shildi.';
  }

  @override
  String get accountToCart => 'Savatga o‘tish';

  @override
  String get accountRxToCart => 'Dorini savatga qo‘shish';

  @override
  String get accountRxWhere => 'Qaysi filialda bor';

  @override
  String accountProductCount(int count) {
    return '$count ta mahsulot';
  }

  @override
  String get accountNoFavorites => 'Sevimlilar ro‘yxati bo‘sh';

  @override
  String get accountNoFavoritesText =>
      'Mahsulot kartasidagi yurakchani bosing — u shu yerda saqlanadi.';

  @override
  String accountRxActive(Object date) {
    return 'Faol — ${date}gacha';
  }

  @override
  String get accountRxUsed => 'Ishlatilgan';

  @override
  String accountRxExpired(Object date) {
    return 'Muddati o‘tgan — $date';
  }

  @override
  String accountRxCount(int count) {
    return '$count ta faol retsept';
  }

  @override
  String get accountRxInfo =>
      'Elektron retseptlar DMED tizimidan telefon raqamingiz bo‘yicha olinadi. Retseptli dori faqat filialda beriladi.';

  @override
  String get accountNoRx => 'Elektron retseptlar yo‘q';

  @override
  String get accountNoRxText =>
      'Shifokor retsept yozganda u shu yerda paydo bo‘ladi.';

  @override
  String accountRxNo(Object number) {
    return 'Retsept № $number';
  }

  @override
  String accountRxMeta(Object date, Object doctor) {
    return '$date. Shifokor: $doctor';
  }

  @override
  String accountPacks(int count) {
    return '$count qadoq';
  }

  @override
  String get accountOpenReceipt => 'Chekni ochish';

  @override
  String get accountReceiptSoon => 'Tez orada';

  @override
  String accountReceiptCount(int count) {
    return '$count ta chek';
  }

  @override
  String get accountNoReceipts => 'Hozircha cheklar yo‘q';

  @override
  String get accountNoReceiptsText =>
      'Chek buyurtma topshirilgach shu yerda paydo bo‘ladi.';

  @override
  String get accountColDate => 'Sana';

  @override
  String get accountColOrder => 'Buyurtma';

  @override
  String get accountColBranch => 'Filial';

  @override
  String get accountColSum => 'Summa';

  @override
  String get accountReceiptPendingNote =>
      'Fiskal chek havolasi kassa dasturi ulangach paydo bo‘ladi.';

  @override
  String get accountReceiptNote =>
      'Chek soliq tizimidagi fiskal chek sahifasida ochiladi.';

  @override
  String get accountReadAll => 'Hammasini o‘qilgan deb belgilash';

  @override
  String get accountReadAllTitle => 'Hammasini o‘qilgan deb belgilaysizmi?';

  @override
  String get accountReadAllText =>
      'Barcha yangi bildirishnomalar o‘qilgan bo‘ladi.';

  @override
  String get accountReadAllYes => 'Ha, belgilash';

  @override
  String get accountReadAllFailed => 'Belgilab bo‘lmadi. Qayta urinib ko‘ring.';

  @override
  String get accountDayToday => 'Bugun';

  @override
  String get accountDayYesterday => 'Kecha';

  @override
  String get accountUnread => 'O‘qilmagan';

  @override
  String accountNewCount(int count) {
    return '$count ta yangi';
  }

  @override
  String get accountNoNotifications => 'Bildirishnomalar yo‘q';

  @override
  String get accountNoNotificationsText =>
      'Buyurtma holati o‘zgarganda shu yerda xabar beramiz.';

  @override
  String get accountSetSms => 'Buyurtma holati — SMS';

  @override
  String get accountSetSmsSub => 'Qabul qilindi, tayyor, yo‘lda, yetkazildi';

  @override
  String get accountSetPush => 'Buyurtma holati — push';

  @override
  String get accountSetPushSub => 'Ilova va brauzer orqali';

  @override
  String get accountSetMarketing => 'Aksiya va yangiliklar';

  @override
  String get accountSetMarketingSub => 'Haftasiga ko‘pi bilan bir marta';

  @override
  String get branchesTitle => 'Dorixonalar';

  @override
  String get branchesMetaDescription =>
      'DarmonGo dorixonalari Toshkentda: manzillar, ish vaqti va xarita. Filialni tanlang — dorini olib keting yoki uyga buyurtma qiling.';

  @override
  String branchesCount(int count) {
    return '$count ta filial';
  }

  @override
  String branchesCount247(int count) {
    return '$count ta filial, hammasi 24/7';
  }

  @override
  String branchesBranchMeta(Object address, Object name) {
    return '$name: $address. Ish vaqti, telefon va xarita.';
  }

  @override
  String get branchesNearest => 'Eng yaqin';

  @override
  String get branchesOpen247 => 'Ochiq, 24/7';

  @override
  String get branchesOpen => 'Ochiq';

  @override
  String get branchesServices => 'Olib ketish va yetkazish';

  @override
  String get branchesChosen => 'Tanlangan';

  @override
  String get branchesPickHere => 'Shu filialdan olish';

  @override
  String get branchesLocating => 'Joylashuv aniqlanmoqda…';

  @override
  String get branchesLocateDenied => 'Joylashuvga ruxsat berilmadi';

  @override
  String get branchesLocateUnavailable => 'Joylashuvni aniqlab bo‘lmadi';

  @override
  String get branchesYouAreHere => 'Siz shu yerdasiz';

  @override
  String get branchesView => 'Ko‘rinish';

  @override
  String get branchesList => 'Ro‘yxat';

  @override
  String get branchesMap => 'Xarita';

  @override
  String get branchesSearch => 'Manzil, tuman yoki filial nomi';

  @override
  String get branchesNearestChip => 'Eng yaqini';

  @override
  String get branchesDistrict => 'Tuman';

  @override
  String get branchesNotFound =>
      'Bunday filial topilmadi. Boshqa nom yoki tumanni kiriting.';

  @override
  String branchesMore(int count) {
    return 'Yana $count ta filial';
  }

  @override
  String get branchesMapLabel => 'Dorixonalar xaritasi';

  @override
  String get branchesChoose => 'Shu filialni tanlash';

  @override
  String get branchesDirections => 'Yo‘nalish olish';

  @override
  String get branchesNewTab => '(yangi oynada)';

  @override
  String get branchesHours247 => 'Har kuni, 24 soat';

  @override
  String get branchesAddress => 'Manzil';

  @override
  String get branchesHours => 'Ish vaqti';

  @override
  String get branchesPhone => 'Telefon';

  @override
  String get branchesDelivery => 'Yetkazish';

  @override
  String get branchesDeliveryText =>
      'Atrofdagi manzillarga; narx va vaqt savatda hisoblanadi';

  @override
  String get branchesPickup => 'Olib ketish';

  @override
  String get branchesDeliveryBadge => 'Yetkazib berish';

  @override
  String get branchesInfo => 'Filial haqida';

  @override
  String get branchesNearby => 'Yaqin filiallar';

  @override
  String get appTabHome => 'Bosh sahifa';

  @override
  String get appNotifications => 'Bildirishnomalar';

  @override
  String appNotificationsCount(Object count) {
    return 'Bildirishnomalar: $count ta yangi';
  }

  @override
  String get appProfileTitle => 'Profil';

  @override
  String get appGuestTitle => 'Kirish yoki ro‘yxatdan o‘tish';

  @override
  String get appGuestText => 'Buyurtmalar, manzillar va retseptlar bir joyda.';

  @override
  String get appGuestLogin => 'Kirish';

  @override
  String get appHelpGroup => 'Yordam';

  @override
  String get appPharmacies => 'Dorixonalar';

  @override
  String get appHelpDocs => 'Yordam va hujjatlar';

  @override
  String get appContactUs => 'Biz bilan bog‘lanish';

  @override
  String get appLanguage => 'Til';

  @override
  String get appLogout => 'Chiqish';

  @override
  String appVersion(Object version) {
    return 'DarmonGo, versiya $version';
  }

  @override
  String get appOfflineTitle => 'Internet aloqasi yo‘q';

  @override
  String get appOfflineText =>
      'Aloqani tekshirib, qayta urinib ko‘ring. Savatdagi mahsulotlar saqlanib turadi.';

  @override
  String get appOfflineBanner => 'Aloqa uzildi';

  @override
  String get appUpdateTitle => 'Ilovani yangilang';

  @override
  String get appUpdateText =>
      'Yangi versiyada xatolar tuzatilgan. Davom etish uchun ilovani yangilang.';

  @override
  String get appUpdateButton => 'Yangilash';

  @override
  String get appLocationDeniedTitle => 'Joylashuvga ruxsat berilmagan';

  @override
  String get appLocationDeniedText =>
      'Eng yaqin filialni topish uchun ruxsat bering yoki filialni ro‘yxatdan tanlang.';

  @override
  String get appOpenSettings => 'Sozlamalarni ochish';

  @override
  String get appComingSoon => 'Bu bo‘lim keyingi bosqichda qo‘shiladi';

  @override
  String get appNotFoundTitle => 'Topilmadi';

  @override
  String get appNotFoundText => 'Sahifa o‘chirilgan yoki havola eskirgan.';

  @override
  String get appCallSupport => 'Qo‘ng‘iroq qilish';

  @override
  String get appTopicChoose => 'Mavzuni tanlang';

  @override
  String get appProductTitle => 'Mahsulot';

  @override
  String get appNotifyTitle => 'Buyurtma holatini o‘tkazib yubormang';

  @override
  String get appNotifyText =>
      'Buyurtma tayyor bo‘lganda va kuryer yo‘lga chiqqanda xabar beramiz. Reklama yubormaymiz.';

  @override
  String get appNotifyAllow => 'Ruxsat berish';

  @override
  String get appNotifyLater => 'Keyinroq';

  @override
  String get appNotifyChannel => 'Buyurtma holati';

  @override
  String get appFavoritesGuestText =>
      'Yoqqan dorilarni saqlash uchun hisobingizga kiring — ular istalgan qurilmada ko‘rinadi.';
}
