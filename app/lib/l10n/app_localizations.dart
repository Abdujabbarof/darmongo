import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ru.dart';
import 'app_localizations_uz.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L
/// returned by `L.of(context)`.
///
/// Applications need to include `L.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L.localizationsDelegates,
///   supportedLocales: L.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the L.supportedLocales
/// property.
abstract class L {
  L(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L of(BuildContext context) {
    return Localizations.of<L>(context, L)!;
  }

  static const LocalizationsDelegate<L> delegate = _LDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ru'),
    Locale('uz'),
  ];

  /// No description provided for @commonHome.
  ///
  /// In uz, this message translates to:
  /// **'Bosh sahifa'**
  String get commonHome;

  /// No description provided for @commonClose.
  ///
  /// In uz, this message translates to:
  /// **'Yopish'**
  String get commonClose;

  /// No description provided for @commonMapPinHint.
  ///
  /// In uz, this message translates to:
  /// **'Filial ma’lumoti uchun xaritadagi belgini bosing'**
  String get commonMapPinHint;

  /// No description provided for @commonBack.
  ///
  /// In uz, this message translates to:
  /// **'Orqaga'**
  String get commonBack;

  /// No description provided for @commonRetry.
  ///
  /// In uz, this message translates to:
  /// **'Qayta urinish'**
  String get commonRetry;

  /// No description provided for @commonLoading.
  ///
  /// In uz, this message translates to:
  /// **'Yuklanmoqda…'**
  String get commonLoading;

  /// No description provided for @commonNetworkError.
  ///
  /// In uz, this message translates to:
  /// **'Aloqa uzildi'**
  String get commonNetworkError;

  /// No description provided for @commonNetworkErrorText.
  ///
  /// In uz, this message translates to:
  /// **'Internet aloqasini tekshirib, qayta urinib ko‘ring.'**
  String get commonNetworkErrorText;

  /// No description provided for @commonAll.
  ///
  /// In uz, this message translates to:
  /// **'Barchasi'**
  String get commonAll;

  /// No description provided for @commonSkipToContent.
  ///
  /// In uz, this message translates to:
  /// **'Asosiy qismga o‘tish'**
  String get commonSkipToContent;

  /// No description provided for @commonKm.
  ///
  /// In uz, this message translates to:
  /// **'{value} km'**
  String commonKm(Object value);

  /// No description provided for @commonDecrease.
  ///
  /// In uz, this message translates to:
  /// **'Kamaytirish'**
  String get commonDecrease;

  /// No description provided for @commonIncrease.
  ///
  /// In uz, this message translates to:
  /// **'Ko‘paytirish'**
  String get commonIncrease;

  /// No description provided for @langLabel.
  ///
  /// In uz, this message translates to:
  /// **'Til'**
  String get langLabel;

  /// No description provided for @langUz.
  ///
  /// In uz, this message translates to:
  /// **'O‘z'**
  String get langUz;

  /// No description provided for @langRu.
  ///
  /// In uz, this message translates to:
  /// **'Ру'**
  String get langRu;

  /// No description provided for @langUzFull.
  ///
  /// In uz, this message translates to:
  /// **'O‘zbekcha'**
  String get langUzFull;

  /// No description provided for @langRuFull.
  ///
  /// In uz, this message translates to:
  /// **'Русский'**
  String get langRuFull;

  /// No description provided for @langSwitchTo.
  ///
  /// In uz, this message translates to:
  /// **'Tilni almashtirish'**
  String get langSwitchTo;

  /// No description provided for @headerCity.
  ///
  /// In uz, this message translates to:
  /// **'Toshkent'**
  String get headerCity;

  /// No description provided for @headerCatalog.
  ///
  /// In uz, this message translates to:
  /// **'Katalog'**
  String get headerCatalog;

  /// No description provided for @headerSearchPlaceholder.
  ///
  /// In uz, this message translates to:
  /// **'Dori, ta’sir qiluvchi modda yoki ishlab chiqaruvchi'**
  String get headerSearchPlaceholder;

  /// No description provided for @headerSearchPlaceholderTablet.
  ///
  /// In uz, this message translates to:
  /// **'Dori, modda yoki ishlab chiqaruvchi'**
  String get headerSearchPlaceholderTablet;

  /// No description provided for @headerSearchPlaceholderMobile.
  ///
  /// In uz, this message translates to:
  /// **'Dori yoki modda nomi'**
  String get headerSearchPlaceholderMobile;

  /// No description provided for @headerSearch.
  ///
  /// In uz, this message translates to:
  /// **'Qidirish'**
  String get headerSearch;

  /// No description provided for @headerClear.
  ///
  /// In uz, this message translates to:
  /// **'Tozalash'**
  String get headerClear;

  /// No description provided for @headerFavorites.
  ///
  /// In uz, this message translates to:
  /// **'Sevimlilar'**
  String get headerFavorites;

  /// No description provided for @headerCart.
  ///
  /// In uz, this message translates to:
  /// **'Savat'**
  String get headerCart;

  /// No description provided for @headerLogin.
  ///
  /// In uz, this message translates to:
  /// **'Kirish'**
  String get headerLogin;

  /// No description provided for @headerProfile.
  ///
  /// In uz, this message translates to:
  /// **'Profil'**
  String get headerProfile;

  /// No description provided for @headerMenu.
  ///
  /// In uz, this message translates to:
  /// **'Menyu'**
  String get headerMenu;

  /// No description provided for @headerCall.
  ///
  /// In uz, this message translates to:
  /// **'Qo‘ng‘iroq qilish'**
  String get headerCall;

  /// No description provided for @headerPharmacies.
  ///
  /// In uz, this message translates to:
  /// **'Dorixonalar'**
  String get headerPharmacies;

  /// No description provided for @headerPrescriptions.
  ///
  /// In uz, this message translates to:
  /// **'Retseptlarim'**
  String get headerPrescriptions;

  /// No description provided for @headerDelivery.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazib berish'**
  String get headerDelivery;

  /// No description provided for @headerHelp.
  ///
  /// In uz, this message translates to:
  /// **'Yordam'**
  String get headerHelp;

  /// No description provided for @headerDiscounts.
  ///
  /// In uz, this message translates to:
  /// **'Chegirmalar'**
  String get headerDiscounts;

  /// No description provided for @headerFreeDelivery.
  ///
  /// In uz, this message translates to:
  /// **'Bepul yetkazish'**
  String get headerFreeDelivery;

  /// No description provided for @headerQuickLinks.
  ///
  /// In uz, this message translates to:
  /// **'Tezkor havolalar'**
  String get headerQuickLinks;

  /// No description provided for @headerCartCount.
  ///
  /// In uz, this message translates to:
  /// **'Savatda {count} ta mahsulot'**
  String headerCartCount(Object count);

  /// No description provided for @searchProducts.
  ///
  /// In uz, this message translates to:
  /// **'Dorilar'**
  String get searchProducts;

  /// No description provided for @searchCategories.
  ///
  /// In uz, this message translates to:
  /// **'Bo‘limlar'**
  String get searchCategories;

  /// No description provided for @searchShowAll.
  ///
  /// In uz, this message translates to:
  /// **'Barcha natijalar'**
  String get searchShowAll;

  /// No description provided for @searchNothing.
  ///
  /// In uz, this message translates to:
  /// **'Hech narsa topilmadi'**
  String get searchNothing;

  /// No description provided for @searchMinChars.
  ///
  /// In uz, this message translates to:
  /// **'Kamida 2 ta belgi kiriting'**
  String get searchMinChars;

  /// No description provided for @branchChoose.
  ///
  /// In uz, this message translates to:
  /// **'Filialni tanlang'**
  String get branchChoose;

  /// No description provided for @branchLabel.
  ///
  /// In uz, this message translates to:
  /// **'{name}'**
  String branchLabel(Object name);

  /// No description provided for @branchAround.
  ///
  /// In uz, this message translates to:
  /// **', 24/7'**
  String get branchAround;

  /// No description provided for @branchChangeAria.
  ///
  /// In uz, this message translates to:
  /// **'Filialni almashtirish. Hozirgi: {name}'**
  String branchChangeAria(Object name);

  /// No description provided for @branchTitle.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmani qayerdan olasiz?'**
  String get branchTitle;

  /// No description provided for @branchPickup.
  ///
  /// In uz, this message translates to:
  /// **'Olib ketish'**
  String get branchPickup;

  /// No description provided for @branchDelivery.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazib berish'**
  String get branchDelivery;

  /// No description provided for @branchLocate.
  ///
  /// In uz, this message translates to:
  /// **'Joylashuvimni aniqlash'**
  String get branchLocate;

  /// No description provided for @branchLocating.
  ///
  /// In uz, this message translates to:
  /// **'Aniqlanmoqda…'**
  String get branchLocating;

  /// No description provided for @branchLocateDenied.
  ///
  /// In uz, this message translates to:
  /// **'Joylashuvga ruxsat berilmadi. Filialni ro‘yxatdan tanlang.'**
  String get branchLocateDenied;

  /// No description provided for @branchLocateUnavailable.
  ///
  /// In uz, this message translates to:
  /// **'Joylashuvni aniqlab bo‘lmadi. Filialni ro‘yxatdan tanlang.'**
  String get branchLocateUnavailable;

  /// No description provided for @branchSearchPlaceholder.
  ///
  /// In uz, this message translates to:
  /// **'Filial nomi yoki manzil'**
  String get branchSearchPlaceholder;

  /// No description provided for @branchSelect.
  ///
  /// In uz, this message translates to:
  /// **'Tanlash'**
  String get branchSelect;

  /// No description provided for @branchEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Bunday filial topilmadi'**
  String get branchEmpty;

  /// No description provided for @branchListLabel.
  ///
  /// In uz, this message translates to:
  /// **'Filiallar ro‘yxati'**
  String get branchListLabel;

  /// No description provided for @branchDeliveryHint.
  ///
  /// In uz, this message translates to:
  /// **'Xaritada manzilingizni belgilang yoki joylashuvingizni aniqlang — eng yaqin filialdan yetkazamiz.'**
  String get branchDeliveryHint;

  /// No description provided for @branchDeliveryPin.
  ///
  /// In uz, this message translates to:
  /// **'Xaritani bosib manzilni belgilang'**
  String get branchDeliveryPin;

  /// No description provided for @branchInZone.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazib beramiz'**
  String get branchInZone;

  /// No description provided for @branchInZoneText.
  ///
  /// In uz, this message translates to:
  /// **'Eng yaqin filial: {branch} · {km}'**
  String branchInZoneText(Object branch, Object km);

  /// No description provided for @branchDeliveryFee.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazish {fee}, {threshold} dan ortiq xaridda — bepul'**
  String branchDeliveryFee(Object fee, Object threshold);

  /// No description provided for @branchOutOfZone.
  ///
  /// In uz, this message translates to:
  /// **'Bu manzil yetkazish hududidan tashqarida'**
  String get branchOutOfZone;

  /// No description provided for @branchOutOfZoneText.
  ///
  /// In uz, this message translates to:
  /// **'Olib ketishni tanlang yoki boshqa manzilni belgilang.'**
  String get branchOutOfZoneText;

  /// No description provided for @branchToPickup.
  ///
  /// In uz, this message translates to:
  /// **'Olib ketishga o‘tish'**
  String get branchToPickup;

  /// No description provided for @branchChecking.
  ///
  /// In uz, this message translates to:
  /// **'Tekshirilmoqda…'**
  String get branchChecking;

  /// No description provided for @branchSelectedDelivery.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazish: {name}'**
  String branchSelectedDelivery(Object name);

  /// No description provided for @branchOpen247.
  ///
  /// In uz, this message translates to:
  /// **'24/7'**
  String get branchOpen247;

  /// No description provided for @catalogMenuTitle.
  ///
  /// In uz, this message translates to:
  /// **'Katalog'**
  String get catalogMenuTitle;

  /// No description provided for @catalogMenuAllSections.
  ///
  /// In uz, this message translates to:
  /// **'Barcha bo‘limlar'**
  String get catalogMenuAllSections;

  /// No description provided for @catalogMenuPromoTitle.
  ///
  /// In uz, this message translates to:
  /// **'Narxi tushgan dorilar'**
  String get catalogMenuPromoTitle;

  /// No description provided for @catalogMenuPromoText.
  ///
  /// In uz, this message translates to:
  /// **'Tanlangan dorilarga chegirma'**
  String get catalogMenuPromoText;

  /// No description provided for @catalogMenuPromoCta.
  ///
  /// In uz, this message translates to:
  /// **'Ko‘rish'**
  String get catalogMenuPromoCta;

  /// No description provided for @catalogMenuPhone24.
  ///
  /// In uz, this message translates to:
  /// **'{phone} — har kuni, 24 soat'**
  String catalogMenuPhone24(Object phone);

  /// No description provided for @catalogMenuOpen.
  ///
  /// In uz, this message translates to:
  /// **'Katalog menyusini ochish'**
  String get catalogMenuOpen;

  /// No description provided for @cartAdded.
  ///
  /// In uz, this message translates to:
  /// **'Savatga qo‘shildi'**
  String get cartAdded;

  /// No description provided for @cartAddedShort.
  ///
  /// In uz, this message translates to:
  /// **'{name} savatga qo‘shildi'**
  String cartAddedShort(Object name);

  /// No description provided for @cartOpenCart.
  ///
  /// In uz, this message translates to:
  /// **'Savatni ochish'**
  String get cartOpenCart;

  /// No description provided for @cartGoCart.
  ///
  /// In uz, this message translates to:
  /// **'Savatga o‘tish'**
  String get cartGoCart;

  /// No description provided for @cartCheckout.
  ///
  /// In uz, this message translates to:
  /// **'Rasmiylashtirish'**
  String get cartCheckout;

  /// No description provided for @cartInCart.
  ///
  /// In uz, this message translates to:
  /// **'Savatda {count} ta mahsulot'**
  String cartInCart(Object count);

  /// No description provided for @cartUntilFree.
  ///
  /// In uz, this message translates to:
  /// **'Yana {amount} dan ortiq — yetkazish bepul'**
  String cartUntilFree(Object amount);

  /// No description provided for @cartFreeReached.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazish bepul'**
  String get cartFreeReached;

  /// No description provided for @cartModePack.
  ///
  /// In uz, this message translates to:
  /// **'Qadoq'**
  String get cartModePack;

  /// No description provided for @cartModeUnit.
  ///
  /// In uz, this message translates to:
  /// **'Blister'**
  String get cartModeUnit;

  /// No description provided for @cartLineInfo.
  ///
  /// In uz, this message translates to:
  /// **'{mode}, {qty} dona — {price}'**
  String cartLineInfo(Object mode, Object price, Object qty);

  /// No description provided for @footerHours.
  ///
  /// In uz, this message translates to:
  /// **'Har kuni, 24 soat'**
  String get footerHours;

  /// No description provided for @footerCatalog.
  ///
  /// In uz, this message translates to:
  /// **'Katalog'**
  String get footerCatalog;

  /// No description provided for @footerHelp.
  ///
  /// In uz, this message translates to:
  /// **'Yordam'**
  String get footerHelp;

  /// No description provided for @footerDocs.
  ///
  /// In uz, this message translates to:
  /// **'Hujjatlar'**
  String get footerDocs;

  /// No description provided for @footerCompany.
  ///
  /// In uz, this message translates to:
  /// **'Kompaniya'**
  String get footerCompany;

  /// No description provided for @footerPharmacies.
  ///
  /// In uz, this message translates to:
  /// **'Dorixonalar'**
  String get footerPharmacies;

  /// No description provided for @footerContacts.
  ///
  /// In uz, this message translates to:
  /// **'Kontaktlar'**
  String get footerContacts;

  /// No description provided for @footerLegal.
  ///
  /// In uz, this message translates to:
  /// **'Kuryer orqali faqat retseptsiz dorilar va boshqa tovarlar yetkaziladi. Retseptli dorilar filialda elektron retsept bilan beriladi. Narx barcha filiallarda bir xil va buyurtma berilgach o‘zgarmaydi.'**
  String get footerLegal;

  /// No description provided for @footerCopyright.
  ///
  /// In uz, this message translates to:
  /// **'© {year} DarmonGo. Barcha huquqlar himoyalangan.'**
  String footerCopyright(Object year);

  /// No description provided for @footerPayments.
  ///
  /// In uz, this message translates to:
  /// **'To‘lov usullari'**
  String get footerPayments;

  /// No description provided for @footerAppStore.
  ///
  /// In uz, this message translates to:
  /// **'App Store'**
  String get footerAppStore;

  /// No description provided for @footerGooglePlay.
  ///
  /// In uz, this message translates to:
  /// **'Google Play'**
  String get footerGooglePlay;

  /// No description provided for @footerAppsSoon.
  ///
  /// In uz, this message translates to:
  /// **'Mobil ilova tez orada'**
  String get footerAppsSoon;

  /// No description provided for @bottomNavHome.
  ///
  /// In uz, this message translates to:
  /// **'Bosh sahifa'**
  String get bottomNavHome;

  /// No description provided for @bottomNavCatalog.
  ///
  /// In uz, this message translates to:
  /// **'Katalog'**
  String get bottomNavCatalog;

  /// No description provided for @bottomNavCart.
  ///
  /// In uz, this message translates to:
  /// **'Savat'**
  String get bottomNavCart;

  /// No description provided for @bottomNavFavorites.
  ///
  /// In uz, this message translates to:
  /// **'Sevimlilar'**
  String get bottomNavFavorites;

  /// No description provided for @bottomNavProfile.
  ///
  /// In uz, this message translates to:
  /// **'Profil'**
  String get bottomNavProfile;

  /// No description provided for @bottomNavLabel.
  ///
  /// In uz, this message translates to:
  /// **'Asosiy menyu'**
  String get bottomNavLabel;

  /// No description provided for @checkoutHeaderTitle.
  ///
  /// In uz, this message translates to:
  /// **'Rasmiylashtirish'**
  String get checkoutHeaderTitle;

  /// No description provided for @checkoutHeaderSecure.
  ///
  /// In uz, this message translates to:
  /// **'Xavfsiz rasmiylashtirish'**
  String get checkoutHeaderSecure;

  /// No description provided for @checkoutHeaderHelp.
  ///
  /// In uz, this message translates to:
  /// **'Yordam: {phone}'**
  String checkoutHeaderHelp(Object phone);

  /// No description provided for @homeBenefitDeliveryTitle.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazish bepul'**
  String get homeBenefitDeliveryTitle;

  /// No description provided for @homeBenefitDeliveryText.
  ///
  /// In uz, this message translates to:
  /// **'{threshold} dan ortiq xaridda, aks holda {fee}'**
  String homeBenefitDeliveryText(Object fee, Object threshold);

  /// No description provided for @homeBenefitNearestTitle.
  ///
  /// In uz, this message translates to:
  /// **'Eng yaqin filialdan'**
  String get homeBenefitNearestTitle;

  /// No description provided for @homeBenefitNearestText.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmani sizga eng yaqin filial yig‘adi'**
  String get homeBenefitNearestText;

  /// No description provided for @homeBenefitBranchesTitle.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta filial, 24/7'**
  String homeBenefitBranchesTitle(int count);

  /// No description provided for @homeBenefitBranchesText.
  ///
  /// In uz, this message translates to:
  /// **'Olib ketishga {minutes} daqiqada tayyor'**
  String homeBenefitBranchesText(Object minutes);

  /// No description provided for @homeBenefitSplitTitle.
  ///
  /// In uz, this message translates to:
  /// **'Qadoqni bo‘lib sotamiz'**
  String get homeBenefitSplitTitle;

  /// No description provided for @homeBenefitSplitText.
  ///
  /// In uz, this message translates to:
  /// **'Kerakli miqdorni blister bilan oling'**
  String get homeBenefitSplitText;

  /// No description provided for @homeSeoTitle.
  ///
  /// In uz, this message translates to:
  /// **'DarmonGo — Toshkentdagi onlayn dorixona'**
  String get homeSeoTitle;

  /// No description provided for @homeCatalogCta.
  ///
  /// In uz, this message translates to:
  /// **'Katalogga o‘tish'**
  String get homeCatalogCta;

  /// No description provided for @homeBannersAria.
  ///
  /// In uz, this message translates to:
  /// **'Aksiya bannerlari'**
  String get homeBannersAria;

  /// No description provided for @homeSlideOf.
  ///
  /// In uz, this message translates to:
  /// **'{i} / {n}'**
  String homeSlideOf(Object i, Object n);

  /// No description provided for @homeBannerCta.
  ///
  /// In uz, this message translates to:
  /// **'Batafsil'**
  String get homeBannerCta;

  /// No description provided for @homePrevSlide.
  ///
  /// In uz, this message translates to:
  /// **'Oldingi banner'**
  String get homePrevSlide;

  /// No description provided for @homeNextSlide.
  ///
  /// In uz, this message translates to:
  /// **'Keyingi banner'**
  String get homeNextSlide;

  /// No description provided for @homePrevItems.
  ///
  /// In uz, this message translates to:
  /// **'Oldingi mahsulotlar'**
  String get homePrevItems;

  /// No description provided for @homeNextItems.
  ///
  /// In uz, this message translates to:
  /// **'Keyingi mahsulotlar'**
  String get homeNextItems;

  /// No description provided for @homeSpecial.
  ///
  /// In uz, this message translates to:
  /// **'Maxsus toifalar'**
  String get homeSpecial;

  /// No description provided for @homeAll.
  ///
  /// In uz, this message translates to:
  /// **'Barchasi'**
  String get homeAll;

  /// No description provided for @homeSeeAll.
  ///
  /// In uz, this message translates to:
  /// **'Barchasini ko‘rish'**
  String get homeSeeAll;

  /// No description provided for @homeTabHits.
  ///
  /// In uz, this message translates to:
  /// **'Xitlar'**
  String get homeTabHits;

  /// No description provided for @homeTabPriceDrops.
  ///
  /// In uz, this message translates to:
  /// **'Narxi tushdi'**
  String get homeTabPriceDrops;

  /// No description provided for @homeTabNew.
  ///
  /// In uz, this message translates to:
  /// **'Yangi'**
  String get homeTabNew;

  /// No description provided for @homeTabProductOfDay.
  ///
  /// In uz, this message translates to:
  /// **'Kun mahsuloti'**
  String get homeTabProductOfDay;

  /// No description provided for @homePromosAria.
  ///
  /// In uz, this message translates to:
  /// **'Aksiyalar'**
  String get homePromosAria;

  /// No description provided for @homeBrands.
  ///
  /// In uz, this message translates to:
  /// **'Mashhur brendlar'**
  String get homeBrands;

  /// No description provided for @homeRecommends.
  ///
  /// In uz, this message translates to:
  /// **'DarmonGo tavsiya qiladi'**
  String get homeRecommends;

  /// No description provided for @homeLinkForms.
  ///
  /// In uz, this message translates to:
  /// **'Dori shakllari'**
  String get homeLinkForms;

  /// No description provided for @homeLinkSubstances.
  ///
  /// In uz, this message translates to:
  /// **'Ta’sir qiluvchi moddalar'**
  String get homeLinkSubstances;

  /// No description provided for @homeLinkManufacturers.
  ///
  /// In uz, this message translates to:
  /// **'Ishlab chiqaruvchilar'**
  String get homeLinkManufacturers;

  /// No description provided for @homeLinkBrands.
  ///
  /// In uz, this message translates to:
  /// **'Barcha brendlar'**
  String get homeLinkBrands;

  /// No description provided for @homeAdvantages.
  ///
  /// In uz, this message translates to:
  /// **'Afzalliklarimiz'**
  String get homeAdvantages;

  /// No description provided for @homeAdvQuality.
  ///
  /// In uz, this message translates to:
  /// **'Sifat kafolati'**
  String get homeAdvQuality;

  /// No description provided for @homeAdvLicense.
  ///
  /// In uz, this message translates to:
  /// **'Litsenziyalangan dorixonalar'**
  String get homeAdvLicense;

  /// No description provided for @homeAdvDelivery.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazib berish shartlari'**
  String get homeAdvDelivery;

  /// No description provided for @homeAlphabet.
  ///
  /// In uz, this message translates to:
  /// **'Dorilar alifbo bo‘yicha'**
  String get homeAlphabet;

  /// No description provided for @homeSearchByForm.
  ///
  /// In uz, this message translates to:
  /// **'Dori shakli bo‘yicha qidirish'**
  String get homeSearchByForm;

  /// No description provided for @homeSeoText1.
  ///
  /// In uz, this message translates to:
  /// **'DarmonGo — Toshkentdagi dorixonalar tarmog‘i. Saytda dori va tibbiy mahsulotlarni toping, narxini solishtiring va buyurtmani eng yaqin filialdan oling yoki uyingizgacha yetkazib berishni tanlang.'**
  String get homeSeoText1;

  /// No description provided for @homeSeoText2.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta filial kecha-kunduz ishlaydi, buyurtma {minutes} daqiqada yig‘iladi. {threshold} dan ortiq xaridda yetkazish bepul. Narx barcha filiallarda bir xil va buyurtma berilgach o‘zgarmaydi.'**
  String homeSeoText2(int count, Object minutes, Object threshold);

  /// No description provided for @homeSeoText2Short.
  ///
  /// In uz, this message translates to:
  /// **'Narx barcha filiallarda bir xil va buyurtma berilgach o‘zgarmaydi.'**
  String get homeSeoText2Short;

  /// No description provided for @infoPageGroupHelp.
  ///
  /// In uz, this message translates to:
  /// **'Yordam'**
  String get infoPageGroupHelp;

  /// No description provided for @infoPageGroupDocs.
  ///
  /// In uz, this message translates to:
  /// **'Hujjatlar'**
  String get infoPageGroupDocs;

  /// No description provided for @infoPageGroupCompany.
  ///
  /// In uz, this message translates to:
  /// **'Kompaniya'**
  String get infoPageGroupCompany;

  /// No description provided for @infoPageContacts.
  ///
  /// In uz, this message translates to:
  /// **'Kontaktlar'**
  String get infoPageContacts;

  /// No description provided for @infoPageUpdated.
  ///
  /// In uz, this message translates to:
  /// **'Yangilangan sana: {date}'**
  String infoPageUpdated(Object date);

  /// No description provided for @infoPageToc.
  ///
  /// In uz, this message translates to:
  /// **'Mundarija'**
  String get infoPageToc;

  /// No description provided for @infoPageSeller.
  ///
  /// In uz, this message translates to:
  /// **'Sotuvchi'**
  String get infoPageSeller;

  /// No description provided for @infoPageSellerName.
  ///
  /// In uz, this message translates to:
  /// **'Nomi'**
  String get infoPageSellerName;

  /// No description provided for @infoPageSellerTin.
  ///
  /// In uz, this message translates to:
  /// **'STIR'**
  String get infoPageSellerTin;

  /// No description provided for @infoPageSellerLicense.
  ///
  /// In uz, this message translates to:
  /// **'Litsenziya'**
  String get infoPageSellerLicense;

  /// No description provided for @infoPageSellerAddress.
  ///
  /// In uz, this message translates to:
  /// **'Manzil'**
  String get infoPageSellerAddress;

  /// No description provided for @infoPagePrint.
  ///
  /// In uz, this message translates to:
  /// **'Chop etish'**
  String get infoPagePrint;

  /// No description provided for @infoPageDocPicker.
  ///
  /// In uz, this message translates to:
  /// **'Hujjat: {title}'**
  String infoPageDocPicker(Object title);

  /// No description provided for @infoPageNavLabel.
  ///
  /// In uz, this message translates to:
  /// **'Ma’lumot sahifalari'**
  String get infoPageNavLabel;

  /// No description provided for @infoPageEmpty.
  ///
  /// In uz, this message translates to:
  /// **'—'**
  String get infoPageEmpty;

  /// No description provided for @infoPagePdf.
  ///
  /// In uz, this message translates to:
  /// **'PDF yuklab olish'**
  String get infoPagePdf;

  /// No description provided for @contactsTitle.
  ///
  /// In uz, this message translates to:
  /// **'Kontaktlar'**
  String get contactsTitle;

  /// No description provided for @contactsCallCenter.
  ///
  /// In uz, this message translates to:
  /// **'Aloqa markazi'**
  String get contactsCallCenter;

  /// No description provided for @contactsCallCenterSub.
  ///
  /// In uz, this message translates to:
  /// **'Har kuni, 24 soat'**
  String get contactsCallCenterSub;

  /// No description provided for @contactsAllPharmacies.
  ///
  /// In uz, this message translates to:
  /// **'Barcha dorixonalar manzillari'**
  String get contactsAllPharmacies;

  /// No description provided for @contactsMapLabel.
  ///
  /// In uz, this message translates to:
  /// **'DarmonGo dorixonalari xaritasi'**
  String get contactsMapLabel;

  /// No description provided for @contactsFormTitle.
  ///
  /// In uz, this message translates to:
  /// **'Bizga yozing'**
  String get contactsFormTitle;

  /// No description provided for @contactsFormSub.
  ///
  /// In uz, this message translates to:
  /// **'Shikoyat, taklif yoki savol — javob beramiz.'**
  String get contactsFormSub;

  /// No description provided for @contactsName.
  ///
  /// In uz, this message translates to:
  /// **'Ism'**
  String get contactsName;

  /// No description provided for @contactsNamePh.
  ///
  /// In uz, this message translates to:
  /// **'Ismingiz'**
  String get contactsNamePh;

  /// No description provided for @contactsPhone.
  ///
  /// In uz, this message translates to:
  /// **'Telefon'**
  String get contactsPhone;

  /// No description provided for @contactsTopic.
  ///
  /// In uz, this message translates to:
  /// **'Mavzu'**
  String get contactsTopic;

  /// No description provided for @contactsTopicPh.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma, dori sifati, yetkazib berish…'**
  String get contactsTopicPh;

  /// No description provided for @contactsTopicOrder.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma'**
  String get contactsTopicOrder;

  /// No description provided for @contactsTopicQuality.
  ///
  /// In uz, this message translates to:
  /// **'Dori sifati'**
  String get contactsTopicQuality;

  /// No description provided for @contactsTopicDelivery.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazib berish'**
  String get contactsTopicDelivery;

  /// No description provided for @contactsTopicPartnership.
  ///
  /// In uz, this message translates to:
  /// **'Hamkorlik'**
  String get contactsTopicPartnership;

  /// No description provided for @contactsTopicOther.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa'**
  String get contactsTopicOther;

  /// No description provided for @contactsOrderNumber.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma raqami'**
  String get contactsOrderNumber;

  /// No description provided for @contactsOrderNumberPh.
  ///
  /// In uz, this message translates to:
  /// **'Masalan, DG-240118 (ixtiyoriy)'**
  String get contactsOrderNumberPh;

  /// No description provided for @contactsMessage.
  ///
  /// In uz, this message translates to:
  /// **'Xabar'**
  String get contactsMessage;

  /// No description provided for @contactsMessagePh.
  ///
  /// In uz, this message translates to:
  /// **'Xabaringiz'**
  String get contactsMessagePh;

  /// No description provided for @contactsConsent.
  ///
  /// In uz, this message translates to:
  /// **'Shaxsiy ma’lumotlarimni qayta ishlashga roziman'**
  String get contactsConsent;

  /// No description provided for @contactsSubmit.
  ///
  /// In uz, this message translates to:
  /// **'Yuborish'**
  String get contactsSubmit;

  /// No description provided for @contactsSending.
  ///
  /// In uz, this message translates to:
  /// **'Yuborilmoqda…'**
  String get contactsSending;

  /// No description provided for @contactsSent.
  ///
  /// In uz, this message translates to:
  /// **'Murojaatingiz qabul qilindi'**
  String get contactsSent;

  /// No description provided for @contactsSentText.
  ///
  /// In uz, this message translates to:
  /// **'Tez orada javob beramiz. Murojaat raqami: {id}'**
  String contactsSentText(Object id);

  /// No description provided for @contactsSendAnother.
  ///
  /// In uz, this message translates to:
  /// **'Yana yozish'**
  String get contactsSendAnother;

  /// No description provided for @contactsErrName.
  ///
  /// In uz, this message translates to:
  /// **'Ismingizni kiriting'**
  String get contactsErrName;

  /// No description provided for @contactsErrPhone.
  ///
  /// In uz, this message translates to:
  /// **'Telefon raqamini to‘liq kiriting: +998 XX XXX-XX-XX'**
  String get contactsErrPhone;

  /// No description provided for @contactsErrTopic.
  ///
  /// In uz, this message translates to:
  /// **'Mavzuni tanlang'**
  String get contactsErrTopic;

  /// No description provided for @contactsErrMessage.
  ///
  /// In uz, this message translates to:
  /// **'Xabar kamida 5 ta belgidan iborat bo‘lsin'**
  String get contactsErrMessage;

  /// No description provided for @contactsErrConsent.
  ///
  /// In uz, this message translates to:
  /// **'Davom etish uchun rozilik kerak'**
  String get contactsErrConsent;

  /// No description provided for @contactsErrGeneric.
  ///
  /// In uz, this message translates to:
  /// **'Yuborib bo‘lmadi. Qayta urinib ko‘ring.'**
  String get contactsErrGeneric;

  /// No description provided for @notFoundTitle.
  ///
  /// In uz, this message translates to:
  /// **'Sahifa topilmadi'**
  String get notFoundTitle;

  /// No description provided for @notFoundText.
  ///
  /// In uz, this message translates to:
  /// **'Havola eskirgan yoki manzilda xato bor.'**
  String get notFoundText;

  /// No description provided for @notFoundSearchPh.
  ///
  /// In uz, this message translates to:
  /// **'Dori yoki modda nomini qidiring'**
  String get notFoundSearchPh;

  /// No description provided for @notFoundHome.
  ///
  /// In uz, this message translates to:
  /// **'Bosh sahifa'**
  String get notFoundHome;

  /// No description provided for @notFoundCatalog.
  ///
  /// In uz, this message translates to:
  /// **'Katalog'**
  String get notFoundCatalog;

  /// No description provided for @notFoundPopular.
  ///
  /// In uz, this message translates to:
  /// **'Ko‘p qidiriladi'**
  String get notFoundPopular;

  /// No description provided for @productBadgeNew.
  ///
  /// In uz, this message translates to:
  /// **'Yangi'**
  String get productBadgeNew;

  /// No description provided for @productBadgeHit.
  ///
  /// In uz, this message translates to:
  /// **'Xit'**
  String get productBadgeHit;

  /// No description provided for @productFavorite.
  ///
  /// In uz, this message translates to:
  /// **'Sevimlilarga qo‘shish'**
  String get productFavorite;

  /// No description provided for @productUnfavorite.
  ///
  /// In uz, this message translates to:
  /// **'Sevimlilardan olib tashlash'**
  String get productUnfavorite;

  /// No description provided for @productRxInBranch.
  ///
  /// In uz, this message translates to:
  /// **'Retsept bilan, filialda'**
  String get productRxInBranch;

  /// No description provided for @productOutOfStock.
  ///
  /// In uz, this message translates to:
  /// **'Mavjud emas'**
  String get productOutOfStock;

  /// No description provided for @productInStock.
  ///
  /// In uz, this message translates to:
  /// **'Mavjud'**
  String get productInStock;

  /// No description provided for @productInBranch.
  ///
  /// In uz, this message translates to:
  /// **'{place}da bor'**
  String productInBranch(Object place);

  /// No description provided for @productOtherBranches.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa filiallarda bor'**
  String get productOtherBranches;

  /// No description provided for @productPerUnit.
  ///
  /// In uz, this message translates to:
  /// **'{unit}: {price}'**
  String productPerUnit(Object price, Object unit);

  /// No description provided for @productToCart.
  ///
  /// In uz, this message translates to:
  /// **'Savatga'**
  String get productToCart;

  /// No description provided for @productAddAria.
  ///
  /// In uz, this message translates to:
  /// **'{name} — savatga qo‘shish'**
  String productAddAria(Object name);

  /// No description provided for @productQuickBuy.
  ///
  /// In uz, this message translates to:
  /// **'1 bosishda sotib olish'**
  String get productQuickBuy;

  /// No description provided for @filtersTitle.
  ///
  /// In uz, this message translates to:
  /// **'Filtrlar'**
  String get filtersTitle;

  /// No description provided for @filtersAvailability.
  ///
  /// In uz, this message translates to:
  /// **'Mavjudlik'**
  String get filtersAvailability;

  /// No description provided for @filtersInBranch.
  ///
  /// In uz, this message translates to:
  /// **'{place} filialida bor'**
  String filtersInBranch(Object place);

  /// No description provided for @filtersInBranchAny.
  ///
  /// In uz, this message translates to:
  /// **'Tanlangan filialda bor'**
  String get filtersInBranchAny;

  /// No description provided for @filtersInBranchShort.
  ///
  /// In uz, this message translates to:
  /// **'{place}da bor'**
  String filtersInBranchShort(Object place);

  /// No description provided for @filtersDeliveryAllowed.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazib berish mumkin'**
  String get filtersDeliveryAllowed;

  /// No description provided for @filtersRx.
  ///
  /// In uz, this message translates to:
  /// **'Retsept'**
  String get filtersRx;

  /// No description provided for @filtersOtc.
  ///
  /// In uz, this message translates to:
  /// **'Retseptsiz'**
  String get filtersOtc;

  /// No description provided for @filtersRxOnly.
  ///
  /// In uz, this message translates to:
  /// **'Retsept bilan'**
  String get filtersRxOnly;

  /// No description provided for @filtersPartial.
  ///
  /// In uz, this message translates to:
  /// **'Bo‘lib sotish'**
  String get filtersPartial;

  /// No description provided for @filtersPartialLabel.
  ///
  /// In uz, this message translates to:
  /// **'Blister bilan sotiladi'**
  String get filtersPartialLabel;

  /// No description provided for @filtersSymptom.
  ///
  /// In uz, this message translates to:
  /// **'Simptom'**
  String get filtersSymptom;

  /// No description provided for @filtersForm.
  ///
  /// In uz, this message translates to:
  /// **'Dori shakli'**
  String get filtersForm;

  /// No description provided for @filtersPrice.
  ///
  /// In uz, this message translates to:
  /// **'Narx, so‘m'**
  String get filtersPrice;

  /// No description provided for @filtersBrand.
  ///
  /// In uz, this message translates to:
  /// **'Brend'**
  String get filtersBrand;

  /// No description provided for @filtersCountry.
  ///
  /// In uz, this message translates to:
  /// **'Ishlab chiqaruvchi mamlakat'**
  String get filtersCountry;

  /// No description provided for @filtersPriceFrom.
  ///
  /// In uz, this message translates to:
  /// **'dan'**
  String get filtersPriceFrom;

  /// No description provided for @filtersPriceTo.
  ///
  /// In uz, this message translates to:
  /// **'gacha'**
  String get filtersPriceTo;

  /// No description provided for @filtersPriceFromAria.
  ///
  /// In uz, this message translates to:
  /// **'Eng kam narx'**
  String get filtersPriceFromAria;

  /// No description provided for @filtersPriceToAria.
  ///
  /// In uz, this message translates to:
  /// **'Eng yuqori narx'**
  String get filtersPriceToAria;

  /// No description provided for @filtersPriceFromChip.
  ///
  /// In uz, this message translates to:
  /// **'{price} dan'**
  String filtersPriceFromChip(Object price);

  /// No description provided for @filtersPriceToChip.
  ///
  /// In uz, this message translates to:
  /// **'{price} gacha'**
  String filtersPriceToChip(Object price);

  /// No description provided for @filtersShowMore.
  ///
  /// In uz, this message translates to:
  /// **'Yana ko‘rsatish ({count})'**
  String filtersShowMore(Object count);

  /// No description provided for @filtersShowLess.
  ///
  /// In uz, this message translates to:
  /// **'Kamroq ko‘rsatish'**
  String get filtersShowLess;

  /// No description provided for @filtersClear.
  ///
  /// In uz, this message translates to:
  /// **'Filtrlarni tozalash'**
  String get filtersClear;

  /// No description provided for @filtersClearShort.
  ///
  /// In uz, this message translates to:
  /// **'Tozalash'**
  String get filtersClearShort;

  /// No description provided for @filtersRemoveChip.
  ///
  /// In uz, this message translates to:
  /// **'Filtrni olib tashlash: {label}'**
  String filtersRemoveChip(Object label);

  /// No description provided for @listingProductsCount.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta mahsulot'**
  String listingProductsCount(int count);

  /// No description provided for @listingResultsCount.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta mahsulot topildi'**
  String listingResultsCount(Object count);

  /// No description provided for @listingSortLabel.
  ///
  /// In uz, this message translates to:
  /// **'Saralash:'**
  String get listingSortLabel;

  /// No description provided for @listingSortAria.
  ///
  /// In uz, this message translates to:
  /// **'Saralash tartibi'**
  String get listingSortAria;

  /// No description provided for @listingSortRelevance.
  ///
  /// In uz, this message translates to:
  /// **'Avval mosroqlari'**
  String get listingSortRelevance;

  /// No description provided for @listingSortPopular.
  ///
  /// In uz, this message translates to:
  /// **'Avval mashhurlari'**
  String get listingSortPopular;

  /// No description provided for @listingSortPriceAsc.
  ///
  /// In uz, this message translates to:
  /// **'Avval arzonlari'**
  String get listingSortPriceAsc;

  /// No description provided for @listingSortPriceDesc.
  ///
  /// In uz, this message translates to:
  /// **'Avval qimmatlari'**
  String get listingSortPriceDesc;

  /// No description provided for @listingSortNew.
  ///
  /// In uz, this message translates to:
  /// **'Avval yangilari'**
  String get listingSortNew;

  /// No description provided for @listingSortName.
  ///
  /// In uz, this message translates to:
  /// **'Nomi bo‘yicha'**
  String get listingSortName;

  /// No description provided for @listingSortShortRelevance.
  ///
  /// In uz, this message translates to:
  /// **'Mosroqlari'**
  String get listingSortShortRelevance;

  /// No description provided for @listingSortShortPopular.
  ///
  /// In uz, this message translates to:
  /// **'Mashhurlari'**
  String get listingSortShortPopular;

  /// No description provided for @listingSortShortPriceAsc.
  ///
  /// In uz, this message translates to:
  /// **'Arzonlari'**
  String get listingSortShortPriceAsc;

  /// No description provided for @listingSortShortPriceDesc.
  ///
  /// In uz, this message translates to:
  /// **'Qimmatlari'**
  String get listingSortShortPriceDesc;

  /// No description provided for @listingSortShortNew.
  ///
  /// In uz, this message translates to:
  /// **'Yangilari'**
  String get listingSortShortNew;

  /// No description provided for @listingSortShortName.
  ///
  /// In uz, this message translates to:
  /// **'Nomi bo‘yicha'**
  String get listingSortShortName;

  /// No description provided for @listingViewAria.
  ///
  /// In uz, this message translates to:
  /// **'Ko‘rinish'**
  String get listingViewAria;

  /// No description provided for @listingViewGrid.
  ///
  /// In uz, this message translates to:
  /// **'Plitka'**
  String get listingViewGrid;

  /// No description provided for @listingViewList.
  ///
  /// In uz, this message translates to:
  /// **'Ro‘yxat'**
  String get listingViewList;

  /// No description provided for @listingShow.
  ///
  /// In uz, this message translates to:
  /// **'Ko‘rsatish'**
  String get listingShow;

  /// No description provided for @listingShowCount.
  ///
  /// In uz, this message translates to:
  /// **'Ko‘rsatish — {count} ta'**
  String listingShowCount(Object count);

  /// No description provided for @listingEmptyTitle.
  ///
  /// In uz, this message translates to:
  /// **'Hech narsa topilmadi'**
  String get listingEmptyTitle;

  /// No description provided for @listingEmptyFiltered.
  ///
  /// In uz, this message translates to:
  /// **'Tanlangan filtrlarga mos mahsulot yo‘q. Filtrlarni o‘zgartiring yoki tozalang.'**
  String get listingEmptyFiltered;

  /// No description provided for @listingEmptyText.
  ///
  /// In uz, this message translates to:
  /// **'Bu bo‘limda hozircha mahsulot yo‘q.'**
  String get listingEmptyText;

  /// No description provided for @listingToCatalog.
  ///
  /// In uz, this message translates to:
  /// **'Katalogga o‘tish'**
  String get listingToCatalog;

  /// No description provided for @listingPagination.
  ///
  /// In uz, this message translates to:
  /// **'Sahifalar'**
  String get listingPagination;

  /// No description provided for @listingLoadMore.
  ///
  /// In uz, this message translates to:
  /// **'Yana {count} ta ko‘rsatish'**
  String listingLoadMore(Object count);

  /// No description provided for @listingLoading.
  ///
  /// In uz, this message translates to:
  /// **'Yuklanmoqda…'**
  String get listingLoading;

  /// No description provided for @listingLoadMoreError.
  ///
  /// In uz, this message translates to:
  /// **'Yuklab bo‘lmadi. Qayta urinib ko‘ring.'**
  String get listingLoadMoreError;

  /// No description provided for @listingPageAria.
  ///
  /// In uz, this message translates to:
  /// **'{n}-sahifa'**
  String listingPageAria(Object n);

  /// No description provided for @listingNextPage.
  ///
  /// In uz, this message translates to:
  /// **'Keyingi sahifa'**
  String get listingNextPage;

  /// No description provided for @catalogTitle.
  ///
  /// In uz, this message translates to:
  /// **'Katalog'**
  String get catalogTitle;

  /// No description provided for @catalogDescription.
  ///
  /// In uz, this message translates to:
  /// **'DarmonGo katalogi: dori vositalari, vitaminlar, ona va bola, tibbiy buyumlar va boshqa bo‘limlar.'**
  String get catalogDescription;

  /// No description provided for @catalogSectionsCount.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta bo‘lim'**
  String catalogSectionsCount(int count);

  /// No description provided for @catalogMoreSections.
  ///
  /// In uz, this message translates to:
  /// **'Yana {count} ta bo‘lim'**
  String catalogMoreSections(int count);

  /// No description provided for @catalogProductsShort.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta mahsulot'**
  String catalogProductsShort(int count);

  /// No description provided for @catalogAllProducts.
  ///
  /// In uz, this message translates to:
  /// **'Bo‘limdagi barcha mahsulotlar'**
  String get catalogAllProducts;

  /// No description provided for @catalogCategoryDescription.
  ///
  /// In uz, this message translates to:
  /// **'{name} — DarmonGo onlayn dorixonasida narxlar, mavjudlik va yetkazib berish.'**
  String catalogCategoryDescription(Object name);

  /// No description provided for @catalogDiscountsTitle.
  ///
  /// In uz, this message translates to:
  /// **'Chegirmalar'**
  String get catalogDiscountsTitle;

  /// No description provided for @catalogDiscountsDescription.
  ///
  /// In uz, this message translates to:
  /// **'Narxi tushgan dorilar va mahsulotlar — DarmonGo.'**
  String get catalogDiscountsDescription;

  /// No description provided for @catalogCollectionHits.
  ///
  /// In uz, this message translates to:
  /// **'Xitlar'**
  String get catalogCollectionHits;

  /// No description provided for @catalogCollectionNew.
  ///
  /// In uz, this message translates to:
  /// **'Yangi mahsulotlar'**
  String get catalogCollectionNew;

  /// No description provided for @catalogCollectionPartial.
  ///
  /// In uz, this message translates to:
  /// **'Blister bilan sotiladi'**
  String get catalogCollectionPartial;

  /// No description provided for @directoryBrandsTitle.
  ///
  /// In uz, this message translates to:
  /// **'Brendlar'**
  String get directoryBrandsTitle;

  /// No description provided for @directoryBrandsDescription.
  ///
  /// In uz, this message translates to:
  /// **'Dori va mahsulot brendlari alifbo bo‘yicha — DarmonGo.'**
  String get directoryBrandsDescription;

  /// No description provided for @directoryBrandsCount.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta brend'**
  String directoryBrandsCount(int count);

  /// No description provided for @directoryBrandSearchPh.
  ///
  /// In uz, this message translates to:
  /// **'Brend nomi'**
  String get directoryBrandSearchPh;

  /// No description provided for @directoryPopularBrands.
  ///
  /// In uz, this message translates to:
  /// **'Mashhur brendlar'**
  String get directoryPopularBrands;

  /// No description provided for @directoryAllBrands.
  ///
  /// In uz, this message translates to:
  /// **'Barcha brendlar'**
  String get directoryAllBrands;

  /// No description provided for @directoryLetterNote.
  ///
  /// In uz, this message translates to:
  /// **'«{letter}» harfi'**
  String directoryLetterNote(Object letter);

  /// No description provided for @directorySearchNote.
  ///
  /// In uz, this message translates to:
  /// **'«{q}» bo‘yicha'**
  String directorySearchNote(Object q);

  /// No description provided for @directoryAlphabet.
  ///
  /// In uz, this message translates to:
  /// **'Alifbo'**
  String get directoryAlphabet;

  /// No description provided for @directoryProductsCount.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta mahsulot'**
  String directoryProductsCount(int count);

  /// No description provided for @directoryNothingFound.
  ///
  /// In uz, this message translates to:
  /// **'Hech narsa topilmadi'**
  String get directoryNothingFound;

  /// No description provided for @directoryNothingFoundText.
  ///
  /// In uz, this message translates to:
  /// **'Imloni tekshiring yoki boshqa harfni tanlang.'**
  String get directoryNothingFoundText;

  /// No description provided for @directoryManufacturersTitle.
  ///
  /// In uz, this message translates to:
  /// **'Ishlab chiqaruvchilar'**
  String get directoryManufacturersTitle;

  /// No description provided for @directoryManufacturersDescription.
  ///
  /// In uz, this message translates to:
  /// **'Dori ishlab chiqaruvchilar va mamlakatlar ro‘yxati — DarmonGo.'**
  String get directoryManufacturersDescription;

  /// No description provided for @directoryCountShort.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta'**
  String directoryCountShort(Object count);

  /// No description provided for @directoryManufacturerSearchPh.
  ///
  /// In uz, this message translates to:
  /// **'Ishlab chiqaruvchi nomi'**
  String get directoryManufacturerSearchPh;

  /// No description provided for @directoryCountries.
  ///
  /// In uz, this message translates to:
  /// **'Mamlakatlar'**
  String get directoryCountries;

  /// No description provided for @directoryAllCountries.
  ///
  /// In uz, this message translates to:
  /// **'Barcha mamlakatlar'**
  String get directoryAllCountries;

  /// No description provided for @directorySubstancesTitle.
  ///
  /// In uz, this message translates to:
  /// **'Ta’sir qiluvchi moddalar'**
  String get directorySubstancesTitle;

  /// No description provided for @directorySubstancesCount.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta modda'**
  String directorySubstancesCount(int count);

  /// No description provided for @directorySubstanceSearchPh.
  ///
  /// In uz, this message translates to:
  /// **'Modda nomi, masalan omeprazol'**
  String get directorySubstanceSearchPh;

  /// No description provided for @directorySubstancesIntro.
  ///
  /// In uz, this message translates to:
  /// **'Bir xil ta’sir qiluvchi moddali dorilar — analoglar. Moddani tanlab, narxlarni solishtiring.'**
  String get directorySubstancesIntro;

  /// No description provided for @directoryFormsTitle.
  ///
  /// In uz, this message translates to:
  /// **'Dori shakllari'**
  String get directoryFormsTitle;

  /// No description provided for @directoryFormsDescription.
  ///
  /// In uz, this message translates to:
  /// **'Tabletka, sirop, sprey va boshqa dori shakllari — DarmonGo.'**
  String get directoryFormsDescription;

  /// No description provided for @directoryFormsCount.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta shakl'**
  String directoryFormsCount(int count);

  /// No description provided for @directoryFormItemDescription.
  ///
  /// In uz, this message translates to:
  /// **'{name}: {count} ta mahsulot — DarmonGo onlayn dorixonasi.'**
  String directoryFormItemDescription(Object count, Object name);

  /// No description provided for @directoryBrandsItemDescription.
  ///
  /// In uz, this message translates to:
  /// **'{name}: {count} ta mahsulot — narxlar va mavjudlik, DarmonGo.'**
  String directoryBrandsItemDescription(Object count, Object name);

  /// No description provided for @directoryManufacturersItemDescription.
  ///
  /// In uz, this message translates to:
  /// **'{name} mahsulotlari: {count} ta — narxlar va mavjudlik, DarmonGo.'**
  String directoryManufacturersItemDescription(Object count, Object name);

  /// No description provided for @directorySubstancesItemDescription.
  ///
  /// In uz, this message translates to:
  /// **'{name} ta’sir qiluvchi moddali dorilar: {count} ta — narxlarni solishtiring, DarmonGo.'**
  String directorySubstancesItemDescription(Object count, Object name);

  /// No description provided for @directoryItemCardText.
  ///
  /// In uz, this message translates to:
  /// **'Shakllari: {forms}. DarmonGo’da {count} ta mahsulot, {price}'**
  String directoryItemCardText(int count, Object forms, Object price);

  /// No description provided for @directorySubstanceCard.
  ///
  /// In uz, this message translates to:
  /// **'Ta’sir qiluvchi modda: {name}'**
  String directorySubstanceCard(Object name);

  /// No description provided for @directorySubstanceCardText.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta dori, arzonidan qimmatiga. Shakllari: {forms}. Tanlashdan oldin shifokor bilan maslahatlashing'**
  String directorySubstanceCardText(int count, Object forms);

  /// No description provided for @directoryAlphabetTitle.
  ///
  /// In uz, this message translates to:
  /// **'Dorilar alifbo bo‘yicha'**
  String get directoryAlphabetTitle;

  /// No description provided for @directoryLetterTitle.
  ///
  /// In uz, this message translates to:
  /// **'Dorilar: «{letter}» harfi'**
  String directoryLetterTitle(Object letter);

  /// No description provided for @directoryLetterNoteLong.
  ///
  /// In uz, this message translates to:
  /// **'«{letter}» harfi bilan boshlanadigan dorilar va tovarlar'**
  String directoryLetterNoteLong(Object letter);

  /// No description provided for @directoryNamesCount.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta nom'**
  String directoryNamesCount(int count);

  /// No description provided for @directoryLetterEmpty.
  ///
  /// In uz, this message translates to:
  /// **'«{letter}» harfi bilan boshlanadigan nom yo‘q'**
  String directoryLetterEmpty(Object letter);

  /// No description provided for @directoryMoreNames.
  ///
  /// In uz, this message translates to:
  /// **'Keyingi {count} ta nom'**
  String directoryMoreNames(Object count);

  /// No description provided for @directoryOthers.
  ///
  /// In uz, this message translates to:
  /// **'Boshqalar'**
  String get directoryOthers;

  /// No description provided for @searchPageCrumb.
  ///
  /// In uz, this message translates to:
  /// **'Qidiruv'**
  String get searchPageCrumb;

  /// No description provided for @searchPageTitle.
  ///
  /// In uz, this message translates to:
  /// **'«{q}» bo‘yicha'**
  String searchPageTitle(Object q);

  /// No description provided for @searchPageTitleEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Qidiruv'**
  String get searchPageTitleEmpty;

  /// No description provided for @searchPageResultsCount.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta natija'**
  String searchPageResultsCount(int count);

  /// No description provided for @searchPageEnterQuery.
  ///
  /// In uz, this message translates to:
  /// **'Nimani qidiramiz?'**
  String get searchPageEnterQuery;

  /// No description provided for @searchPageEnterQueryText.
  ///
  /// In uz, this message translates to:
  /// **'Dori, ta’sir qiluvchi modda yoki ishlab chiqaruvchi nomini kamida 2 ta belgi bilan kiriting.'**
  String get searchPageEnterQueryText;

  /// No description provided for @searchPageToCatalog.
  ///
  /// In uz, this message translates to:
  /// **'Katalogga o‘tish'**
  String get searchPageToCatalog;

  /// No description provided for @searchPageTabsAria.
  ///
  /// In uz, this message translates to:
  /// **'Natija turlari'**
  String get searchPageTabsAria;

  /// No description provided for @searchPageTabProducts.
  ///
  /// In uz, this message translates to:
  /// **'Dorilar'**
  String get searchPageTabProducts;

  /// No description provided for @searchPageTabSubstances.
  ///
  /// In uz, this message translates to:
  /// **'Moddalar'**
  String get searchPageTabSubstances;

  /// No description provided for @searchPageTabBrands.
  ///
  /// In uz, this message translates to:
  /// **'Brendlar'**
  String get searchPageTabBrands;

  /// No description provided for @searchPageSubstanceCard.
  ///
  /// In uz, this message translates to:
  /// **'Ta’sir qiluvchi modda: {name}'**
  String searchPageSubstanceCard(Object name);

  /// No description provided for @searchPageSubstanceCardText.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta dori shu moddadan iborat — narxlarni solishtiring va analogni tanlang'**
  String searchPageSubstanceCardText(int count);

  /// No description provided for @searchPageNothing.
  ///
  /// In uz, this message translates to:
  /// **'«{q}» bo‘yicha hech narsa topilmadi'**
  String searchPageNothing(Object q);

  /// No description provided for @searchPageNothingText.
  ///
  /// In uz, this message translates to:
  /// **'Imloni tekshiring yoki ta’sir qiluvchi modda nomi bilan qidiring.'**
  String get searchPageNothingText;

  /// No description provided for @pdpMetaDescription.
  ///
  /// In uz, this message translates to:
  /// **'{name} — {price}. Toshkentdagi DarmonGo dorixonalaridan olib ketish yoki uyga yetkazib berish.'**
  String pdpMetaDescription(Object name, Object price);

  /// No description provided for @pdpBuyAria.
  ///
  /// In uz, this message translates to:
  /// **'Xarid'**
  String get pdpBuyAria;

  /// No description provided for @pdpModeAria.
  ///
  /// In uz, this message translates to:
  /// **'Qanday sotib olasiz'**
  String get pdpModeAria;

  /// No description provided for @pdpPack.
  ///
  /// In uz, this message translates to:
  /// **'Qadoq'**
  String get pdpPack;

  /// No description provided for @pdpOne.
  ///
  /// In uz, this message translates to:
  /// **'1 {unit}'**
  String pdpOne(Object unit);

  /// No description provided for @pdpOnePack.
  ///
  /// In uz, this message translates to:
  /// **'1 qadoq'**
  String get pdpOnePack;

  /// No description provided for @pdpWholePack.
  ///
  /// In uz, this message translates to:
  /// **'Butun qadoq — {price}'**
  String pdpWholePack(Object price);

  /// No description provided for @pdpPackHas.
  ///
  /// In uz, this message translates to:
  /// **'Qadoqda {n} {unit}; 1 {unit} — {price}'**
  String pdpPackHas(Object n, Object price, Object unit);

  /// No description provided for @pdpQtyAria.
  ///
  /// In uz, this message translates to:
  /// **'Miqdor'**
  String get pdpQtyAria;

  /// No description provided for @pdpToCart.
  ///
  /// In uz, this message translates to:
  /// **'Savatga'**
  String get pdpToCart;

  /// No description provided for @pdpOutOfStock.
  ///
  /// In uz, this message translates to:
  /// **'Mavjud emas'**
  String get pdpOutOfStock;

  /// No description provided for @pdpQuickBuy.
  ///
  /// In uz, this message translates to:
  /// **'1 bosishda sotib olish'**
  String get pdpQuickBuy;

  /// No description provided for @pdpInBranch.
  ///
  /// In uz, this message translates to:
  /// **'{place} filialida bor'**
  String pdpInBranch(Object place);

  /// No description provided for @pdpNotInBranch.
  ///
  /// In uz, this message translates to:
  /// **'{place} filialida yo‘q'**
  String pdpNotInBranch(Object place);

  /// No description provided for @pdpStockSplit.
  ///
  /// In uz, this message translates to:
  /// **'{packs} qadoq yoki {units} {unit}'**
  String pdpStockSplit(Object packs, Object unit, Object units);

  /// No description provided for @pdpStockPacks.
  ///
  /// In uz, this message translates to:
  /// **'{packs} qadoq'**
  String pdpStockPacks(Object packs);

  /// No description provided for @pdpOtherBranches.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa filiallarda bor — buyurtmani o‘sha filial yig‘adi'**
  String get pdpOtherBranches;

  /// No description provided for @pdpNowhere.
  ///
  /// In uz, this message translates to:
  /// **'Hozircha hech bir filialda yo‘q'**
  String get pdpNowhere;

  /// No description provided for @pdpPickupFree.
  ///
  /// In uz, this message translates to:
  /// **'Olib ketish — bepul'**
  String get pdpPickupFree;

  /// No description provided for @pdpPickupReady.
  ///
  /// In uz, this message translates to:
  /// **'Bugun, {minutes} daqiqada tayyor'**
  String pdpPickupReady(Object minutes);

  /// No description provided for @pdpPickupOther.
  ///
  /// In uz, this message translates to:
  /// **'Barcha dorilar bor eng yaqin filialdan'**
  String get pdpPickupOther;

  /// No description provided for @pdpDeliveryFee.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazib berish — {fee}'**
  String pdpDeliveryFee(Object fee);

  /// No description provided for @pdpDeliveryFree.
  ///
  /// In uz, this message translates to:
  /// **'{threshold} dan ortiq xaridda bepul'**
  String pdpDeliveryFree(Object threshold);

  /// No description provided for @pdpNoDelivery.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazib berilmaydi'**
  String get pdpNoDelivery;

  /// No description provided for @pdpNoDeliveryRx.
  ///
  /// In uz, this message translates to:
  /// **'Retseptli dori — faqat filialdan olib ketish'**
  String get pdpNoDeliveryRx;

  /// No description provided for @pdpNoDeliveryCold.
  ///
  /// In uz, this message translates to:
  /// **'Sovuq zanjir — faqat filialdan olib ketish'**
  String get pdpNoDeliveryCold;

  /// No description provided for @pdpBranchesMap.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta filialda bor — xaritada ko‘rish'**
  String pdpBranchesMap(int count);

  /// No description provided for @pdpFavorite.
  ///
  /// In uz, this message translates to:
  /// **'Sevimlilarga qo‘shish'**
  String get pdpFavorite;

  /// No description provided for @pdpUnfavorite.
  ///
  /// In uz, this message translates to:
  /// **'Sevimlilarda'**
  String get pdpUnfavorite;

  /// No description provided for @pdpStickySub.
  ///
  /// In uz, this message translates to:
  /// **'{mode}, {qty} dona tanlangan'**
  String pdpStickySub(Object mode, Object qty);

  /// No description provided for @pdpBadgeRx.
  ///
  /// In uz, this message translates to:
  /// **'Retsept bilan'**
  String get pdpBadgeRx;

  /// No description provided for @pdpBadgeOtc.
  ///
  /// In uz, this message translates to:
  /// **'Retseptsiz'**
  String get pdpBadgeOtc;

  /// No description provided for @pdpBadgeSplit.
  ///
  /// In uz, this message translates to:
  /// **'{unit} bilan sotiladi'**
  String pdpBadgeSplit(Object unit);

  /// No description provided for @pdpBadgeCold.
  ///
  /// In uz, this message translates to:
  /// **'Sovuq zanjir'**
  String get pdpBadgeCold;

  /// No description provided for @pdpFactInn.
  ///
  /// In uz, this message translates to:
  /// **'Ta’sir qiluvchi modda'**
  String get pdpFactInn;

  /// No description provided for @pdpFactMaker.
  ///
  /// In uz, this message translates to:
  /// **'Ishlab chiqaruvchi'**
  String get pdpFactMaker;

  /// No description provided for @pdpFactBrand.
  ///
  /// In uz, this message translates to:
  /// **'Brend'**
  String get pdpFactBrand;

  /// No description provided for @pdpFactForm.
  ///
  /// In uz, this message translates to:
  /// **'Dori shakli'**
  String get pdpFactForm;

  /// No description provided for @pdpFactPack.
  ///
  /// In uz, this message translates to:
  /// **'Qadoqda'**
  String get pdpFactPack;

  /// No description provided for @pdpFactPackValue.
  ///
  /// In uz, this message translates to:
  /// **'{n} {unit}'**
  String pdpFactPackValue(Object n, Object unit);

  /// No description provided for @pdpFactStorage.
  ///
  /// In uz, this message translates to:
  /// **'Saqlash sharoiti'**
  String get pdpFactStorage;

  /// No description provided for @pdpFactExpiry.
  ///
  /// In uz, this message translates to:
  /// **'Yaroqlilik muddati'**
  String get pdpFactExpiry;

  /// No description provided for @pdpReadInstruction.
  ///
  /// In uz, this message translates to:
  /// **'Yo‘riqnomani to‘liq o‘qish'**
  String get pdpReadInstruction;

  /// No description provided for @pdpWarnContra.
  ///
  /// In uz, this message translates to:
  /// **'Qarshi ko‘rsatmalar bor. Qo‘llashdan oldin mutaxassis bilan maslahatlashing.'**
  String get pdpWarnContra;

  /// No description provided for @pdpWarnConsult.
  ///
  /// In uz, this message translates to:
  /// **'Qo‘llashdan oldin mutaxassis bilan maslahatlashing.'**
  String get pdpWarnConsult;

  /// No description provided for @pdpTabsAria.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulot haqida'**
  String get pdpTabsAria;

  /// No description provided for @pdpTabDescription.
  ///
  /// In uz, this message translates to:
  /// **'Tavsif'**
  String get pdpTabDescription;

  /// No description provided for @pdpTabInstruction.
  ///
  /// In uz, this message translates to:
  /// **'Yo‘riqnoma'**
  String get pdpTabInstruction;

  /// No description provided for @pdpTabAnalogs.
  ///
  /// In uz, this message translates to:
  /// **'Analoglar'**
  String get pdpTabAnalogs;

  /// No description provided for @pdpTabBranches.
  ///
  /// In uz, this message translates to:
  /// **'Filiallarda'**
  String get pdpTabBranches;

  /// No description provided for @pdpToc.
  ///
  /// In uz, this message translates to:
  /// **'Yo‘riqnoma mundarijasi'**
  String get pdpToc;

  /// No description provided for @pdpInsComposition.
  ///
  /// In uz, this message translates to:
  /// **'Tarkibi'**
  String get pdpInsComposition;

  /// No description provided for @pdpInsIndications.
  ///
  /// In uz, this message translates to:
  /// **'Qo‘llanilishi'**
  String get pdpInsIndications;

  /// No description provided for @pdpInsContraindications.
  ///
  /// In uz, this message translates to:
  /// **'Qarshi ko‘rsatmalar'**
  String get pdpInsContraindications;

  /// No description provided for @pdpInsDosage.
  ///
  /// In uz, this message translates to:
  /// **'Qo‘llash usuli va dozasi'**
  String get pdpInsDosage;

  /// No description provided for @pdpInsSideEffects.
  ///
  /// In uz, this message translates to:
  /// **'Nojo‘ya ta’sirlari'**
  String get pdpInsSideEffects;

  /// No description provided for @pdpInsStorage.
  ///
  /// In uz, this message translates to:
  /// **'Saqlash sharoiti'**
  String get pdpInsStorage;

  /// No description provided for @pdpAnalogsTitle.
  ///
  /// In uz, this message translates to:
  /// **'Analoglar — ta’sir qiluvchi moddasi bir xil'**
  String get pdpAnalogsTitle;

  /// No description provided for @pdpAlsoTitle.
  ///
  /// In uz, this message translates to:
  /// **'Ko‘pincha birga olishadi'**
  String get pdpAlsoTitle;

  /// No description provided for @quickBuyTitle.
  ///
  /// In uz, this message translates to:
  /// **'1 bosishda sotib olish'**
  String get quickBuyTitle;

  /// No description provided for @quickBuyQty.
  ///
  /// In uz, this message translates to:
  /// **'Miqdor'**
  String get quickBuyQty;

  /// No description provided for @quickBuyPickup.
  ///
  /// In uz, this message translates to:
  /// **'Olib ketish'**
  String get quickBuyPickup;

  /// No description provided for @quickBuyPickupValue.
  ///
  /// In uz, this message translates to:
  /// **'DarmonGo {branch}, {minutes} daqiqada tayyor'**
  String quickBuyPickupValue(Object branch, Object minutes);

  /// No description provided for @quickBuyChange.
  ///
  /// In uz, this message translates to:
  /// **'O‘zgartirish'**
  String get quickBuyChange;

  /// No description provided for @quickBuyPhone.
  ///
  /// In uz, this message translates to:
  /// **'Telefon'**
  String get quickBuyPhone;

  /// No description provided for @quickBuyPayment.
  ///
  /// In uz, this message translates to:
  /// **'To‘lov'**
  String get quickBuyPayment;

  /// No description provided for @quickBuyPayAtBranch.
  ///
  /// In uz, this message translates to:
  /// **'Filialda to‘lash'**
  String get quickBuyPayAtBranch;

  /// No description provided for @quickBuyErx.
  ///
  /// In uz, this message translates to:
  /// **'Elektron retsept raqami'**
  String get quickBuyErx;

  /// No description provided for @quickBuyErxPlaceholder.
  ///
  /// In uz, this message translates to:
  /// **'Masalan, 2611-0045-7781'**
  String get quickBuyErxPlaceholder;

  /// No description provided for @quickBuyNotEnoughHere.
  ///
  /// In uz, this message translates to:
  /// **'Tanlangan filialda yetarli emas. Boshqa filialni tanlang yoki miqdorni kamaytiring.'**
  String get quickBuyNotEnoughHere;

  /// No description provided for @quickBuySubmit.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma berish — {total}'**
  String quickBuySubmit(Object total);

  /// No description provided for @quickBuySending.
  ///
  /// In uz, this message translates to:
  /// **'Yuborilmoqda…'**
  String get quickBuySending;

  /// No description provided for @quickBuyNote.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma {hours} soat saqlanadi. Narx buyurtma berilgach o‘zgarmaydi.'**
  String quickBuyNote(Object hours);

  /// No description provided for @orderErrorsNetworkError.
  ///
  /// In uz, this message translates to:
  /// **'Aloqa uzildi. Qayta urinib ko‘ring — buyurtma ikki marta yaratilmaydi.'**
  String get orderErrorsNetworkError;

  /// No description provided for @orderErrorsRxDeliveryNotAllowed.
  ///
  /// In uz, this message translates to:
  /// **'Savatda retseptli dori bor — bu buyurtmani faqat filialdan olib ketish mumkin.'**
  String get orderErrorsRxDeliveryNotAllowed;

  /// No description provided for @orderErrorsInsufficientStock.
  ///
  /// In uz, this message translates to:
  /// **'Hech bir filialda savatdagi barcha dorilar birga yo‘q.'**
  String get orderErrorsInsufficientStock;

  /// No description provided for @orderErrorsDeliveryOutOfZone.
  ///
  /// In uz, this message translates to:
  /// **'Manzil yetkazish hududidan tashqarida.'**
  String get orderErrorsDeliveryOutOfZone;

  /// No description provided for @orderErrorsColdChainPickupOnly.
  ///
  /// In uz, this message translates to:
  /// **'Sovuq zanjir talab qilinadigan dorilar kuryer orqali yetkazilmaydi.'**
  String get orderErrorsColdChainPickupOnly;

  /// No description provided for @orderErrorsPartialSaleNotAllowed.
  ///
  /// In uz, this message translates to:
  /// **'Bu dori faqat butun qadoq bilan sotiladi.'**
  String get orderErrorsPartialSaleNotAllowed;

  /// No description provided for @orderErrorsErxRequired.
  ///
  /// In uz, this message translates to:
  /// **'Elektron retsept raqamini kiriting (kamida 4 belgi).'**
  String get orderErrorsErxRequired;

  /// No description provided for @orderErrorsPaymentMethodNotAllowed.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazib berishda faqat onlayn to‘lov: Payme, Click yoki karta.'**
  String get orderErrorsPaymentMethodNotAllowed;

  /// No description provided for @orderErrorsValidationError.
  ///
  /// In uz, this message translates to:
  /// **'Ma’lumotlarni tekshiring.'**
  String get orderErrorsValidationError;

  /// No description provided for @orderErrorsUnauthorized.
  ///
  /// In uz, this message translates to:
  /// **'Qaytadan kiring.'**
  String get orderErrorsUnauthorized;

  /// No description provided for @orderErrorsNotFound.
  ///
  /// In uz, this message translates to:
  /// **'Topilmadi.'**
  String get orderErrorsNotFound;

  /// No description provided for @orderErrorsRateLimited.
  ///
  /// In uz, this message translates to:
  /// **'Juda ko‘p urinish. Birozdan keyin qayta urinib ko‘ring.'**
  String get orderErrorsRateLimited;

  /// No description provided for @orderErrorsUnknown.
  ///
  /// In uz, this message translates to:
  /// **'Nimadir xato ketdi. Qayta urinib ko‘ring.'**
  String get orderErrorsUnknown;

  /// No description provided for @branchStockMetaTitle.
  ///
  /// In uz, this message translates to:
  /// **'{name} — filiallarda mavjudlik'**
  String branchStockMetaTitle(Object name);

  /// No description provided for @branchStockCrumb.
  ///
  /// In uz, this message translates to:
  /// **'Filiallarda mavjudlik'**
  String get branchStockCrumb;

  /// No description provided for @branchStockTitle.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta filialda bor'**
  String branchStockTitle(int count);

  /// No description provided for @branchStockPrices.
  ///
  /// In uz, this message translates to:
  /// **'Qadoq — {pack}, {unit} — {unitPrice}'**
  String branchStockPrices(Object pack, Object unit, Object unitPrice);

  /// No description provided for @branchStockPackPrice.
  ///
  /// In uz, this message translates to:
  /// **'Qadoq — {pack}'**
  String branchStockPackPrice(Object pack);

  /// No description provided for @branchStockViewAria.
  ///
  /// In uz, this message translates to:
  /// **'Ko‘rinish'**
  String get branchStockViewAria;

  /// No description provided for @branchStockList.
  ///
  /// In uz, this message translates to:
  /// **'Ro‘yxat'**
  String get branchStockList;

  /// No description provided for @branchStockMap.
  ///
  /// In uz, this message translates to:
  /// **'Xarita'**
  String get branchStockMap;

  /// No description provided for @branchStockSearch.
  ///
  /// In uz, this message translates to:
  /// **'Manzil yoki tuman'**
  String get branchStockSearch;

  /// No description provided for @branchStockNearestFirst.
  ///
  /// In uz, this message translates to:
  /// **'Avval eng yaqini'**
  String get branchStockNearestFirst;

  /// No description provided for @branchStockNearest.
  ///
  /// In uz, this message translates to:
  /// **'Eng yaqin'**
  String get branchStockNearest;

  /// No description provided for @branchStockOpen247.
  ///
  /// In uz, this message translates to:
  /// **'Ochiq, 24/7'**
  String get branchStockOpen247;

  /// No description provided for @branchStockOpen.
  ///
  /// In uz, this message translates to:
  /// **'Ochiq'**
  String get branchStockOpen;

  /// No description provided for @branchStockStock.
  ///
  /// In uz, this message translates to:
  /// **'Qoldiq: {value}'**
  String branchStockStock(Object value);

  /// No description provided for @branchStockPickHere.
  ///
  /// In uz, this message translates to:
  /// **'Shu filialdan olish'**
  String get branchStockPickHere;

  /// No description provided for @branchStockMore.
  ///
  /// In uz, this message translates to:
  /// **'Yana {count} ta filial'**
  String branchStockMore(int count);

  /// No description provided for @branchStockEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Bu shartlarga mos filial topilmadi.'**
  String get branchStockEmpty;

  /// No description provided for @branchStockMapLabel.
  ///
  /// In uz, this message translates to:
  /// **'Filiallar xaritasi'**
  String get branchStockMapLabel;

  /// No description provided for @checkoutSummaryTitle.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmangiz'**
  String get checkoutSummaryTitle;

  /// No description provided for @checkoutUntilFree.
  ///
  /// In uz, this message translates to:
  /// **'Yana {amount} dan ortiq xarid qiling — yetkazish bepul bo‘ladi'**
  String checkoutUntilFree(Object amount);

  /// No description provided for @checkoutTotal.
  ///
  /// In uz, this message translates to:
  /// **'Jami'**
  String get checkoutTotal;

  /// No description provided for @checkoutSending.
  ///
  /// In uz, this message translates to:
  /// **'Yuborilmoqda…'**
  String get checkoutSending;

  /// No description provided for @checkoutStepCart.
  ///
  /// In uz, this message translates to:
  /// **'Savat'**
  String get checkoutStepCart;

  /// No description provided for @checkoutStepMethod.
  ///
  /// In uz, this message translates to:
  /// **'Olish usuli'**
  String get checkoutStepMethod;

  /// No description provided for @checkoutStepPay.
  ///
  /// In uz, this message translates to:
  /// **'To‘lov'**
  String get checkoutStepPay;

  /// No description provided for @checkoutStepDone.
  ///
  /// In uz, this message translates to:
  /// **'Tayyor'**
  String get checkoutStepDone;

  /// No description provided for @checkoutStepsAria.
  ///
  /// In uz, this message translates to:
  /// **'Rasmiylashtirish qadamlari'**
  String get checkoutStepsAria;

  /// No description provided for @checkoutStepOf.
  ///
  /// In uz, this message translates to:
  /// **'{n}-qadam: {label}'**
  String checkoutStepOf(Object label, Object n);

  /// No description provided for @checkoutStepsTotal.
  ///
  /// In uz, this message translates to:
  /// **'{count} qadamdan'**
  String checkoutStepsTotal(Object count);

  /// No description provided for @checkoutPickup.
  ///
  /// In uz, this message translates to:
  /// **'Olib ketish'**
  String get checkoutPickup;

  /// No description provided for @checkoutDelivery.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazib berish'**
  String get checkoutDelivery;

  /// No description provided for @checkoutFree.
  ///
  /// In uz, this message translates to:
  /// **'Bepul'**
  String get checkoutFree;

  /// No description provided for @checkoutMethodAria.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmani olish usuli'**
  String get checkoutMethodAria;

  /// No description provided for @checkoutRetry.
  ///
  /// In uz, this message translates to:
  /// **'Qayta urinish'**
  String get checkoutRetry;

  /// No description provided for @checkoutFooterLegal.
  ///
  /// In uz, this message translates to:
  /// **'Ommaviy oferta va maxfiylik siyosati'**
  String get checkoutFooterLegal;

  /// No description provided for @checkoutMetaMethod.
  ///
  /// In uz, this message translates to:
  /// **'Rasmiylashtirish'**
  String get checkoutMetaMethod;

  /// No description provided for @checkoutMethodTitle.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmani qanday olasiz?'**
  String get checkoutMethodTitle;

  /// No description provided for @checkoutRxPickupNote.
  ///
  /// In uz, this message translates to:
  /// **'Savatda retseptli dori bor ({names}). Kuryer uni yetkazmaydi — buyurtmani filialdan olasiz va elektron retseptni ko‘rsatasiz.'**
  String checkoutRxPickupNote(Object names);

  /// No description provided for @checkoutChooseBranchTitle.
  ///
  /// In uz, this message translates to:
  /// **'Filialni tanlang'**
  String get checkoutChooseBranchTitle;

  /// No description provided for @checkoutOnlyFull.
  ///
  /// In uz, this message translates to:
  /// **'Faqat hamma dori bor filiallarni tanlash mumkin'**
  String get checkoutOnlyFull;

  /// No description provided for @checkoutMapBranches.
  ///
  /// In uz, this message translates to:
  /// **'Filiallar xaritasi'**
  String get checkoutMapBranches;

  /// No description provided for @checkoutBranchSearch.
  ///
  /// In uz, this message translates to:
  /// **'Filial nomi yoki manzil'**
  String get checkoutBranchSearch;

  /// No description provided for @checkoutChooseBranch.
  ///
  /// In uz, this message translates to:
  /// **'Filialni tanlang.'**
  String get checkoutChooseBranch;

  /// No description provided for @checkoutNoBranches.
  ///
  /// In uz, this message translates to:
  /// **'Filial topilmadi.'**
  String get checkoutNoBranches;

  /// No description provided for @checkoutNearest.
  ///
  /// In uz, this message translates to:
  /// **'Eng yaqin'**
  String get checkoutNearest;

  /// No description provided for @checkoutOpen247.
  ///
  /// In uz, this message translates to:
  /// **'Ochiq, 24/7'**
  String get checkoutOpen247;

  /// No description provided for @checkoutOpen.
  ///
  /// In uz, this message translates to:
  /// **'Ochiq'**
  String get checkoutOpen;

  /// No description provided for @checkoutMissing.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta mahsulot yo‘q'**
  String checkoutMissing(int count);

  /// No description provided for @checkoutReadyIn.
  ///
  /// In uz, this message translates to:
  /// **'{minutes} daqiqada tayyor'**
  String checkoutReadyIn(Object minutes);

  /// No description provided for @checkoutMoreBranches.
  ///
  /// In uz, this message translates to:
  /// **'Yana {count} ta filial'**
  String checkoutMoreBranches(int count);

  /// No description provided for @checkoutHoldHours.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma {hours} soat saqlanadi'**
  String checkoutHoldHours(Object hours);

  /// No description provided for @checkoutAddressTitle.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazish manzili'**
  String get checkoutAddressTitle;

  /// No description provided for @checkoutSavedAddresses.
  ///
  /// In uz, this message translates to:
  /// **'Saqlangan manzillar'**
  String get checkoutSavedAddresses;

  /// No description provided for @checkoutAddressPlaceholder.
  ///
  /// In uz, this message translates to:
  /// **'Tuman, ko‘cha, uy'**
  String get checkoutAddressPlaceholder;

  /// No description provided for @checkoutMapAddress.
  ///
  /// In uz, this message translates to:
  /// **'Manzil xaritasi'**
  String get checkoutMapAddress;

  /// No description provided for @checkoutPinLabel.
  ///
  /// In uz, this message translates to:
  /// **'Manzil'**
  String get checkoutPinLabel;

  /// No description provided for @checkoutPinMove.
  ///
  /// In uz, this message translates to:
  /// **'Xaritani bosib aniq joyni belgilang'**
  String get checkoutPinMove;

  /// No description provided for @checkoutPinSet.
  ///
  /// In uz, this message translates to:
  /// **'Xaritani bosib manzilni belgilang'**
  String get checkoutPinSet;

  /// No description provided for @checkoutMyLocation.
  ///
  /// In uz, this message translates to:
  /// **'Joylashuvimni aniqlash'**
  String get checkoutMyLocation;

  /// No description provided for @checkoutLocating.
  ///
  /// In uz, this message translates to:
  /// **'Aniqlanmoqda…'**
  String get checkoutLocating;

  /// No description provided for @checkoutLocateDenied.
  ///
  /// In uz, this message translates to:
  /// **'Joylashuvga ruxsat berilmadi — xaritada belgilang.'**
  String get checkoutLocateDenied;

  /// No description provided for @checkoutLocateUnavailable.
  ///
  /// In uz, this message translates to:
  /// **'Joylashuvni aniqlab bo‘lmadi — xaritada belgilang.'**
  String get checkoutLocateUnavailable;

  /// No description provided for @checkoutPinRequired.
  ///
  /// In uz, this message translates to:
  /// **'Manzilni xaritada belgilang.'**
  String get checkoutPinRequired;

  /// No description provided for @checkoutAddressRequired.
  ///
  /// In uz, this message translates to:
  /// **'Manzilni kiriting.'**
  String get checkoutAddressRequired;

  /// No description provided for @checkoutApartment.
  ///
  /// In uz, this message translates to:
  /// **'Xonadon yoki ofis'**
  String get checkoutApartment;

  /// No description provided for @checkoutApartmentPh.
  ///
  /// In uz, this message translates to:
  /// **'Masalan, 45'**
  String get checkoutApartmentPh;

  /// No description provided for @checkoutEntrance.
  ///
  /// In uz, this message translates to:
  /// **'Podyezd'**
  String get checkoutEntrance;

  /// No description provided for @checkoutFloor.
  ///
  /// In uz, this message translates to:
  /// **'Qavat'**
  String get checkoutFloor;

  /// No description provided for @checkoutIntercom.
  ///
  /// In uz, this message translates to:
  /// **'Domofon kodi'**
  String get checkoutIntercom;

  /// No description provided for @checkoutComment.
  ///
  /// In uz, this message translates to:
  /// **'Izoh'**
  String get checkoutComment;

  /// No description provided for @checkoutCommentPh.
  ///
  /// In uz, this message translates to:
  /// **'Kuryer uchun izoh: masalan, qo‘ng‘iroq qilmang, xabar yozing'**
  String get checkoutCommentPh;

  /// No description provided for @checkoutCollectsKm.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmani {place} filiali yig‘adi — {km}'**
  String checkoutCollectsKm(Object km, Object place);

  /// No description provided for @checkoutEta.
  ///
  /// In uz, this message translates to:
  /// **'Taxminiy vaqt: {minutes} daqiqa'**
  String checkoutEta(Object minutes);

  /// No description provided for @checkoutFeeLine.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazish: {fee}, {threshold} dan ortiq — bepul'**
  String checkoutFeeLine(Object fee, Object threshold);

  /// No description provided for @checkoutOutOfZoneTitle.
  ///
  /// In uz, this message translates to:
  /// **'Bu manzilga hozircha yetkaza olmaymiz'**
  String get checkoutOutOfZoneTitle;

  /// No description provided for @checkoutOutOfZoneText.
  ///
  /// In uz, this message translates to:
  /// **'Manzil yetkazish hududidan tashqarida. Buyurtmani eng yaqin filialdan olib ketishingiz mumkin.'**
  String get checkoutOutOfZoneText;

  /// No description provided for @checkoutToPickup.
  ///
  /// In uz, this message translates to:
  /// **'Olib ketishga o‘tish'**
  String get checkoutToPickup;

  /// No description provided for @checkoutOtherAddress.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa manzil'**
  String get checkoutOtherAddress;

  /// No description provided for @checkoutBackToCart.
  ///
  /// In uz, this message translates to:
  /// **'Savatga qaytish'**
  String get checkoutBackToCart;

  /// No description provided for @checkoutRecipient.
  ///
  /// In uz, this message translates to:
  /// **'Qabul qiluvchi'**
  String get checkoutRecipient;

  /// No description provided for @checkoutName.
  ///
  /// In uz, this message translates to:
  /// **'Ism'**
  String get checkoutName;

  /// No description provided for @checkoutPhone.
  ///
  /// In uz, this message translates to:
  /// **'Telefon'**
  String get checkoutPhone;

  /// No description provided for @checkoutOtherRecipient.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmani boshqa odam oladi'**
  String get checkoutOtherRecipient;

  /// No description provided for @checkoutNameRequired.
  ///
  /// In uz, this message translates to:
  /// **'Ismni kiriting.'**
  String get checkoutNameRequired;

  /// No description provided for @checkoutPhoneInvalid.
  ///
  /// In uz, this message translates to:
  /// **'Telefon raqamini to‘liq kiriting.'**
  String get checkoutPhoneInvalid;

  /// No description provided for @checkoutToPayment.
  ///
  /// In uz, this message translates to:
  /// **'To‘lovga o‘tish'**
  String get checkoutToPayment;

  /// No description provided for @checkoutRxNote.
  ///
  /// In uz, this message translates to:
  /// **'Retseptli dorini filialda farmatsevt elektron retsept bo‘yicha tekshiradi.'**
  String get checkoutRxNote;

  /// No description provided for @checkoutPickupNote.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma {hours} soat saqlanadi. Narx buyurtma berilgach o‘zgarmaydi.'**
  String checkoutPickupNote(Object hours);

  /// No description provided for @checkoutDeliveryNote.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazib berish faqat onlayn to‘lov bilan: Payme, Click yoki karta. Kuryerga topshirish kodi buyurtmadan keyin beriladi.'**
  String get checkoutDeliveryNote;

  /// No description provided for @cartPageTitle.
  ///
  /// In uz, this message translates to:
  /// **'Savat'**
  String get cartPageTitle;

  /// No description provided for @cartPageForYou.
  ///
  /// In uz, this message translates to:
  /// **'Siz uchun'**
  String get cartPageForYou;

  /// No description provided for @cartPagePack.
  ///
  /// In uz, this message translates to:
  /// **'Qadoq'**
  String get cartPagePack;

  /// No description provided for @cartPageRxBadge.
  ///
  /// In uz, this message translates to:
  /// **'Rx — faqat filialda'**
  String get cartPageRxBadge;

  /// No description provided for @cartPageRxNeeded.
  ///
  /// In uz, this message translates to:
  /// **'Elektron retsept kerak bo‘ladi'**
  String get cartPageRxNeeded;

  /// No description provided for @cartPageInPlace.
  ///
  /// In uz, this message translates to:
  /// **'{place}da bor'**
  String cartPageInPlace(Object place);

  /// No description provided for @cartPageNotEnoughPlace.
  ///
  /// In uz, this message translates to:
  /// **'{place}da yetarli emas — boshqa filial yig‘adi'**
  String cartPageNotEnoughPlace(Object place);

  /// No description provided for @cartPagePerUnit.
  ///
  /// In uz, this message translates to:
  /// **'{price} / {unit}'**
  String cartPagePerUnit(Object price, Object unit);

  /// No description provided for @cartPageQtyAria.
  ///
  /// In uz, this message translates to:
  /// **'{name} — miqdor'**
  String cartPageQtyAria(Object name);

  /// No description provided for @cartPageSelectAria.
  ///
  /// In uz, this message translates to:
  /// **'{name} — buyurtmaga qo‘shish'**
  String cartPageSelectAria(Object name);

  /// No description provided for @cartPageRemoveAria.
  ///
  /// In uz, this message translates to:
  /// **'{name} — savatdan o‘chirish'**
  String cartPageRemoveAria(Object name);

  /// No description provided for @cartPageSelectAll.
  ///
  /// In uz, this message translates to:
  /// **'Hammasini tanlash'**
  String get cartPageSelectAll;

  /// No description provided for @cartPageRemoveSelected.
  ///
  /// In uz, this message translates to:
  /// **'Tanlanganlarni o‘chirish'**
  String get cartPageRemoveSelected;

  /// No description provided for @cartPageGoods.
  ///
  /// In uz, this message translates to:
  /// **'Tovarlar, {count} dona'**
  String cartPageGoods(Object count);

  /// No description provided for @cartPageToCheckout.
  ///
  /// In uz, this message translates to:
  /// **'Rasmiylashtirishga o‘tish'**
  String get cartPageToCheckout;

  /// No description provided for @cartPageCheckoutShort.
  ///
  /// In uz, this message translates to:
  /// **'Rasmiylashtirish'**
  String get cartPageCheckoutShort;

  /// No description provided for @cartPagePriceFixed.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma berilgach narx o‘zgarmaydi.'**
  String get cartPagePriceFixed;

  /// No description provided for @cartPageFeeEstimated.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazish narxi manzil tanlangach aniqlanadi.'**
  String get cartPageFeeEstimated;

  /// No description provided for @cartPageCollects.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmani {place} filiali yig‘adi — barcha mahsulotlar bor'**
  String cartPageCollects(Object place);

  /// No description provided for @cartPageCollectsFallback.
  ///
  /// In uz, this message translates to:
  /// **'Tanlangan filialda hammasi yo‘q — buyurtmani {place} filiali yig‘adi'**
  String cartPageCollectsFallback(Object place);

  /// No description provided for @cartPageRxTitle.
  ///
  /// In uz, this message translates to:
  /// **'Retseptli dori kuryer orqali yetkazilmaydi'**
  String get cartPageRxTitle;

  /// No description provided for @cartPageRxText.
  ///
  /// In uz, this message translates to:
  /// **'Savatda retseptli dori bor ({names}). Buyurtmani filialdan olasiz va elektron retseptni ko‘rsatasiz.'**
  String cartPageRxText(Object names);

  /// No description provided for @cartPageColdTitle.
  ///
  /// In uz, this message translates to:
  /// **'{name} faqat filialdan olinadi'**
  String cartPageColdTitle(Object name);

  /// No description provided for @cartPageSomeItem.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulot'**
  String get cartPageSomeItem;

  /// No description provided for @cartPageChoosePickup.
  ///
  /// In uz, this message translates to:
  /// **'Olib ketishni tanlash'**
  String get cartPageChoosePickup;

  /// No description provided for @cartPageShortTitle.
  ///
  /// In uz, this message translates to:
  /// **'{name} yetarli emas'**
  String cartPageShortTitle(Object name);

  /// No description provided for @cartPageShortText.
  ///
  /// In uz, this message translates to:
  /// **'Hech bir filialda savatdagi barcha dorilar birga yo‘q. Shu dorini analogga almashtiring yoki savatdan olib tashlang.'**
  String get cartPageShortText;

  /// No description provided for @cartPageRemoveFromCart.
  ///
  /// In uz, this message translates to:
  /// **'Savatdan olib tashlash'**
  String get cartPageRemoveFromCart;

  /// No description provided for @cartPageAnalogsHere.
  ///
  /// In uz, this message translates to:
  /// **'Analoglar:'**
  String get cartPageAnalogsHere;

  /// No description provided for @cartPageReplace.
  ///
  /// In uz, this message translates to:
  /// **'Almashtirish'**
  String get cartPageReplace;

  /// No description provided for @cartPageEmptyTitle.
  ///
  /// In uz, this message translates to:
  /// **'Savat bo‘sh'**
  String get cartPageEmptyTitle;

  /// No description provided for @cartPageEmptyText.
  ///
  /// In uz, this message translates to:
  /// **'Katalogdan dori tanlang — buyurtmani eng yaqin filial yig‘adi.'**
  String get cartPageEmptyText;

  /// No description provided for @cartPageToCatalog.
  ///
  /// In uz, this message translates to:
  /// **'Katalogga o‘tish'**
  String get cartPageToCatalog;

  /// No description provided for @cartPageStickyDelivery.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta mahsulot, yetkazish bilan'**
  String cartPageStickyDelivery(int count);

  /// No description provided for @cartPageStickyPickup.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta mahsulot, olib ketish'**
  String cartPageStickyPickup(int count);

  /// No description provided for @loginMetaTitle.
  ///
  /// In uz, this message translates to:
  /// **'Kirish'**
  String get loginMetaTitle;

  /// No description provided for @loginBrandTitle.
  ///
  /// In uz, this message translates to:
  /// **'Dori eshigingizgacha'**
  String get loginBrandTitle;

  /// No description provided for @loginBrandText.
  ///
  /// In uz, this message translates to:
  /// **'Eng yaqin filialdan tez va ishonchli yetkazib beramiz.'**
  String get loginBrandText;

  /// No description provided for @loginPerk1.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmani eng yaqin filial yig‘adi'**
  String get loginPerk1;

  /// No description provided for @loginPerk2.
  ///
  /// In uz, this message translates to:
  /// **'Holatini xaritada kuzatasiz'**
  String get loginPerk2;

  /// No description provided for @loginPerk3.
  ///
  /// In uz, this message translates to:
  /// **'Retseptlar va cheklar bir joyda'**
  String get loginPerk3;

  /// No description provided for @loginTitle.
  ///
  /// In uz, this message translates to:
  /// **'Kirish yoki ro‘yxatdan o‘tish'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In uz, this message translates to:
  /// **'Telefon raqamingizga SMS orqali kod yuboramiz.'**
  String get loginSubtitle;

  /// No description provided for @loginPhone.
  ///
  /// In uz, this message translates to:
  /// **'Telefon raqami'**
  String get loginPhone;

  /// No description provided for @loginTerms.
  ///
  /// In uz, this message translates to:
  /// **'<offer>Ommaviy oferta</offer> va shaxsiy ma’lumotlarni qayta ishlash shartlariga roziman'**
  String get loginTerms;

  /// No description provided for @loginGetCode.
  ///
  /// In uz, this message translates to:
  /// **'Kod olish'**
  String get loginGetCode;

  /// No description provided for @loginAutoRegister.
  ///
  /// In uz, this message translates to:
  /// **'Raqam yangi bo‘lsa, hisob avtomatik ochiladi — alohida ro‘yxatdan o‘tish shart emas.'**
  String get loginAutoRegister;

  /// No description provided for @loginBack.
  ///
  /// In uz, this message translates to:
  /// **'Orqaga'**
  String get loginBack;

  /// No description provided for @loginCodeTitle.
  ///
  /// In uz, this message translates to:
  /// **'SMS kodni kiriting'**
  String get loginCodeTitle;

  /// No description provided for @loginCodeSent.
  ///
  /// In uz, this message translates to:
  /// **'{phone} raqamiga 4 xonali kod yuborildi.'**
  String loginCodeSent(Object phone);

  /// No description provided for @loginChangePhone.
  ///
  /// In uz, this message translates to:
  /// **'Raqamni o‘zgartirish'**
  String get loginChangePhone;

  /// No description provided for @loginCodeLegend.
  ///
  /// In uz, this message translates to:
  /// **'SMS kod'**
  String get loginCodeLegend;

  /// No description provided for @loginDigit.
  ///
  /// In uz, this message translates to:
  /// **'{n}-raqam'**
  String loginDigit(Object n);

  /// No description provided for @loginResendIn.
  ///
  /// In uz, this message translates to:
  /// **'Kodni qayta yuborish — {time}'**
  String loginResendIn(Object time);

  /// No description provided for @loginResend.
  ///
  /// In uz, this message translates to:
  /// **'Kodni qayta yuborish'**
  String get loginResend;

  /// No description provided for @loginConfirm.
  ///
  /// In uz, this message translates to:
  /// **'Tasdiqlash'**
  String get loginConfirm;

  /// No description provided for @loginNoCode.
  ///
  /// In uz, this message translates to:
  /// **'Kod kelmadimi? Raqam to‘g‘riligini tekshiring.'**
  String get loginNoCode;

  /// No description provided for @loginCodeIncomplete.
  ///
  /// In uz, this message translates to:
  /// **'4 xonali kodni kiriting.'**
  String get loginCodeIncomplete;

  /// No description provided for @loginCodeWrong.
  ///
  /// In uz, this message translates to:
  /// **'Kod noto‘g‘ri. Kodni qayta tekshiring yoki yangisini oling.'**
  String get loginCodeWrong;

  /// No description provided for @loginPhoneInvalid.
  ///
  /// In uz, this message translates to:
  /// **'Telefon raqamini to‘liq kiriting: 90 123-45-67.'**
  String get loginPhoneInvalid;

  /// No description provided for @loginTermsRequired.
  ///
  /// In uz, this message translates to:
  /// **'Davom etish uchun shartlarga rozilik bering.'**
  String get loginTermsRequired;

  /// No description provided for @loginRateLimited.
  ///
  /// In uz, this message translates to:
  /// **'Juda ko‘p urinish. Birozdan keyin qayta urinib ko‘ring.'**
  String get loginRateLimited;

  /// No description provided for @loginNetworkError.
  ///
  /// In uz, this message translates to:
  /// **'Aloqa uzildi. Qayta urinib ko‘ring.'**
  String get loginNetworkError;

  /// No description provided for @loginProfileTitle.
  ///
  /// In uz, this message translates to:
  /// **'Tanishib olaylik'**
  String get loginProfileTitle;

  /// No description provided for @loginProfileText.
  ///
  /// In uz, this message translates to:
  /// **'Ismingiz buyurtma va kuryer uchun kerak bo‘ladi.'**
  String get loginProfileText;

  /// No description provided for @loginName.
  ///
  /// In uz, this message translates to:
  /// **'Ism'**
  String get loginName;

  /// No description provided for @loginNamePlaceholder.
  ///
  /// In uz, this message translates to:
  /// **'Ismingiz'**
  String get loginNamePlaceholder;

  /// No description provided for @loginNameRequired.
  ///
  /// In uz, this message translates to:
  /// **'Ismingizni kiriting.'**
  String get loginNameRequired;

  /// No description provided for @loginLangLabel.
  ///
  /// In uz, this message translates to:
  /// **'Ilova va xabarlar tili'**
  String get loginLangLabel;

  /// No description provided for @loginMarketing.
  ///
  /// In uz, this message translates to:
  /// **'Aksiya va yangiliklar haqida SMS olishga roziman (ixtiyoriy)'**
  String get loginMarketing;

  /// No description provided for @loginContinue.
  ///
  /// In uz, this message translates to:
  /// **'Davom etish'**
  String get loginContinue;

  /// No description provided for @paymentTitle.
  ///
  /// In uz, this message translates to:
  /// **'To‘lov va tasdiqlash'**
  String get paymentTitle;

  /// No description provided for @paymentMethodTitle.
  ///
  /// In uz, this message translates to:
  /// **'To‘lov usuli'**
  String get paymentMethodTitle;

  /// No description provided for @paymentMPayme.
  ///
  /// In uz, this message translates to:
  /// **'Payme'**
  String get paymentMPayme;

  /// No description provided for @paymentMClick.
  ///
  /// In uz, this message translates to:
  /// **'Click'**
  String get paymentMClick;

  /// No description provided for @paymentMCard.
  ///
  /// In uz, this message translates to:
  /// **'Uzcard yoki Humo karta'**
  String get paymentMCard;

  /// No description provided for @paymentMCash.
  ///
  /// In uz, this message translates to:
  /// **'Naqd pul'**
  String get paymentMCash;

  /// No description provided for @paymentSPayme.
  ///
  /// In uz, this message translates to:
  /// **'Ilova orqali tez to‘lov'**
  String get paymentSPayme;

  /// No description provided for @paymentSClick.
  ///
  /// In uz, this message translates to:
  /// **'Ilova orqali tez to‘lov'**
  String get paymentSClick;

  /// No description provided for @paymentSCard.
  ///
  /// In uz, this message translates to:
  /// **'Karta ma’lumotlari xavfsiz sahifada kiritiladi'**
  String get paymentSCard;

  /// No description provided for @paymentSCash.
  ///
  /// In uz, this message translates to:
  /// **'Filialda to‘lash'**
  String get paymentSCash;

  /// No description provided for @paymentCashNote.
  ///
  /// In uz, this message translates to:
  /// **'Naqd pul faqat filialdan olib ketishda qabul qilinadi. Kuryer orqali yetkazishda — faqat onlayn to‘lov.'**
  String get paymentCashNote;

  /// No description provided for @paymentDemoNote.
  ///
  /// In uz, this message translates to:
  /// **'Demo: onlayn to‘lov simulyatsiya qilinadi — buyurtma darhol «to‘langan» bo‘ladi.'**
  String get paymentDemoNote;

  /// No description provided for @paymentErxTitle.
  ///
  /// In uz, this message translates to:
  /// **'Elektron retsept'**
  String get paymentErxTitle;

  /// No description provided for @paymentErxText.
  ///
  /// In uz, this message translates to:
  /// **'{names} retsept bilan beriladi. DMED tizimidagi retsept raqamini kiriting — farmatsevt uni filialda tekshiradi.'**
  String paymentErxText(Object names);

  /// No description provided for @paymentErxPlaceholder.
  ///
  /// In uz, this message translates to:
  /// **'Retsept raqami, masalan 2611-0045-7781'**
  String get paymentErxPlaceholder;

  /// No description provided for @paymentReview.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmani tekshiring'**
  String get paymentReview;

  /// No description provided for @paymentMethodRow.
  ///
  /// In uz, this message translates to:
  /// **'Olish usuli'**
  String get paymentMethodRow;

  /// No description provided for @paymentPickupLine.
  ///
  /// In uz, this message translates to:
  /// **'Olib ketish — DarmonGo {branch}, {minutes} daqiqada tayyor'**
  String paymentPickupLine(Object branch, Object minutes);

  /// No description provided for @paymentDeliveryLine.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazib berish — {address}, taxminan {minutes} daqiqa'**
  String paymentDeliveryLine(Object address, Object minutes);

  /// No description provided for @paymentChange.
  ///
  /// In uz, this message translates to:
  /// **'O‘zgartirish'**
  String get paymentChange;

  /// No description provided for @paymentLineInfo.
  ///
  /// In uz, this message translates to:
  /// **'{mode}, {qty} dona'**
  String paymentLineInfo(Object mode, Object qty);

  /// No description provided for @paymentAgree.
  ///
  /// In uz, this message translates to:
  /// **'<link>Ommaviy oferta</link> va maxfiylik siyosatiga roziman'**
  String get paymentAgree;

  /// No description provided for @paymentPaymentRow.
  ///
  /// In uz, this message translates to:
  /// **'To‘lov'**
  String get paymentPaymentRow;

  /// No description provided for @paymentConfirm.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmani tasdiqlash'**
  String get paymentConfirm;

  /// No description provided for @paymentTtlNote.
  ///
  /// In uz, this message translates to:
  /// **'To‘lov {minutes} daqiqa ichida yakunlanmasa, band qilingan dorilar bo‘shatiladi.'**
  String paymentTtlNote(Object minutes);

  /// No description provided for @paymentGoneTitle.
  ///
  /// In uz, this message translates to:
  /// **'Dori siz to‘lov qilayotganda tugab qoldi'**
  String get paymentGoneTitle;

  /// No description provided for @paymentGoneText.
  ///
  /// In uz, this message translates to:
  /// **'Savatni yangilang — narx va mavjudlik qayta hisoblanadi.'**
  String get paymentGoneText;

  /// No description provided for @paymentRefreshCart.
  ///
  /// In uz, this message translates to:
  /// **'Savatni yangilash'**
  String get paymentRefreshCart;

  /// No description provided for @paymentNetTitle.
  ///
  /// In uz, this message translates to:
  /// **'Aloqa uzildi'**
  String get paymentNetTitle;

  /// No description provided for @paymentNetText.
  ///
  /// In uz, this message translates to:
  /// **'Internet aloqasini tekshiring. Buyurtma ikki marta yaratilmaydi.'**
  String get paymentNetText;

  /// No description provided for @orderStatusAwaitingPayment.
  ///
  /// In uz, this message translates to:
  /// **'To‘lov kutilmoqda'**
  String get orderStatusAwaitingPayment;

  /// No description provided for @orderStatusConfirmed.
  ///
  /// In uz, this message translates to:
  /// **'Qabul qilindi'**
  String get orderStatusConfirmed;

  /// No description provided for @orderStatusPicking.
  ///
  /// In uz, this message translates to:
  /// **'Yig‘ilmoqda'**
  String get orderStatusPicking;

  /// No description provided for @orderStatusReady.
  ///
  /// In uz, this message translates to:
  /// **'Tayyor'**
  String get orderStatusReady;

  /// No description provided for @orderStatusInTransit.
  ///
  /// In uz, this message translates to:
  /// **'Yo‘lda'**
  String get orderStatusInTransit;

  /// No description provided for @orderStatusDelivered.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazildi'**
  String get orderStatusDelivered;

  /// No description provided for @orderStatusCancelled.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilindi'**
  String get orderStatusCancelled;

  /// No description provided for @orderStatusFailed.
  ///
  /// In uz, this message translates to:
  /// **'Amalga oshmadi'**
  String get orderStatusFailed;

  /// No description provided for @orderStatusReturned.
  ///
  /// In uz, this message translates to:
  /// **'Qaytarildi'**
  String get orderStatusReturned;

  /// No description provided for @orderStepAccepted.
  ///
  /// In uz, this message translates to:
  /// **'Qabul qilindi'**
  String get orderStepAccepted;

  /// No description provided for @orderStepPicking.
  ///
  /// In uz, this message translates to:
  /// **'Yig‘ilmoqda'**
  String get orderStepPicking;

  /// No description provided for @orderStepReady.
  ///
  /// In uz, this message translates to:
  /// **'Tayyor'**
  String get orderStepReady;

  /// No description provided for @orderStepTransit.
  ///
  /// In uz, this message translates to:
  /// **'Yo‘lda'**
  String get orderStepTransit;

  /// No description provided for @orderStepDelivered.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazildi'**
  String get orderStepDelivered;

  /// No description provided for @orderStepHanded.
  ///
  /// In uz, this message translates to:
  /// **'Berildi'**
  String get orderStepHanded;

  /// No description provided for @orderApprox.
  ///
  /// In uz, this message translates to:
  /// **'taxm. {time}'**
  String orderApprox(Object time);

  /// No description provided for @orderDetails.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma tafsilotlari'**
  String get orderDetails;

  /// No description provided for @orderAddress.
  ///
  /// In uz, this message translates to:
  /// **'Manzil'**
  String get orderAddress;

  /// No description provided for @orderBranch.
  ///
  /// In uz, this message translates to:
  /// **'Filial'**
  String get orderBranch;

  /// No description provided for @orderApartment.
  ///
  /// In uz, this message translates to:
  /// **'{n}-xonadon'**
  String orderApartment(Object n);

  /// No description provided for @orderPayment.
  ///
  /// In uz, this message translates to:
  /// **'To‘lov'**
  String get orderPayment;

  /// No description provided for @orderPaid.
  ///
  /// In uz, this message translates to:
  /// **'To‘langan — {method}'**
  String orderPaid(Object method);

  /// No description provided for @orderUnpaid.
  ///
  /// In uz, this message translates to:
  /// **'To‘lanmagan — {method}'**
  String orderUnpaid(Object method);

  /// No description provided for @orderRefunded.
  ///
  /// In uz, this message translates to:
  /// **'Pul qaytarildi — {method}'**
  String orderRefunded(Object method);

  /// No description provided for @orderPayAtBranch.
  ///
  /// In uz, this message translates to:
  /// **'Filialda to‘lanadi — naqd'**
  String get orderPayAtBranch;

  /// No description provided for @orderPmPayme.
  ///
  /// In uz, this message translates to:
  /// **'Payme'**
  String get orderPmPayme;

  /// No description provided for @orderPmClick.
  ///
  /// In uz, this message translates to:
  /// **'Click'**
  String get orderPmClick;

  /// No description provided for @orderPmCard.
  ///
  /// In uz, this message translates to:
  /// **'Karta'**
  String get orderPmCard;

  /// No description provided for @orderPmCash.
  ///
  /// In uz, this message translates to:
  /// **'Naqd'**
  String get orderPmCash;

  /// No description provided for @orderDeliveryFee.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazib berish'**
  String get orderDeliveryFee;

  /// No description provided for @orderFree.
  ///
  /// In uz, this message translates to:
  /// **'Bepul'**
  String get orderFree;

  /// No description provided for @orderTotal.
  ///
  /// In uz, this message translates to:
  /// **'Jami'**
  String get orderTotal;

  /// No description provided for @orderAcceptedTitle.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma qabul qilindi'**
  String get orderAcceptedTitle;

  /// No description provided for @orderAcceptedText.
  ///
  /// In uz, this message translates to:
  /// **'№ {number}. SMS orqali xabar beramiz.'**
  String orderAcceptedText(Object number);

  /// No description provided for @orderPickupAt.
  ///
  /// In uz, this message translates to:
  /// **'Olib ketish: DarmonGo {branch}'**
  String orderPickupAt(Object branch);

  /// No description provided for @orderDeliveryTo.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazib berish manzili'**
  String get orderDeliveryTo;

  /// No description provided for @orderReadyAt.
  ///
  /// In uz, this message translates to:
  /// **'Taxminan {time} da tayyor bo‘ladi'**
  String orderReadyAt(Object time);

  /// No description provided for @orderArriveAt.
  ///
  /// In uz, this message translates to:
  /// **'Taxminan {time} da yetkaziladi'**
  String orderArriveAt(Object time);

  /// No description provided for @orderHold.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma {hours} soat saqlanadi'**
  String orderHold(Object hours);

  /// No description provided for @orderCollectsFrom.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmani {branch} filiali yig‘adi'**
  String orderCollectsFrom(Object branch);

  /// No description provided for @orderPickupCode.
  ///
  /// In uz, this message translates to:
  /// **'Olish kodi — filialda ayting'**
  String get orderPickupCode;

  /// No description provided for @orderHandoverCode.
  ///
  /// In uz, this message translates to:
  /// **'Kuryerga topshirish kodi — kuryerga ayting'**
  String get orderHandoverCode;

  /// No description provided for @orderRxReminder.
  ///
  /// In uz, this message translates to:
  /// **'Retseptli dori: filialda elektron retsept tekshiriladi.'**
  String get orderRxReminder;

  /// No description provided for @orderMapLabel.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma xaritasi'**
  String get orderMapLabel;

  /// No description provided for @orderHome.
  ///
  /// In uz, this message translates to:
  /// **'Uy'**
  String get orderHome;

  /// No description provided for @orderTrack.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmani kuzatish'**
  String get orderTrack;

  /// No description provided for @orderContinue.
  ///
  /// In uz, this message translates to:
  /// **'Xaridni davom ettirish'**
  String get orderContinue;

  /// No description provided for @orderThanks.
  ///
  /// In uz, this message translates to:
  /// **'Rahmat! Sog‘ bo‘ling.'**
  String get orderThanks;

  /// No description provided for @orderAppTitle.
  ///
  /// In uz, this message translates to:
  /// **'Holatni ilovada kuzating'**
  String get orderAppTitle;

  /// No description provided for @orderAppSoon.
  ///
  /// In uz, this message translates to:
  /// **'Ilova tez orada — hozircha holat SMS va shu sahifada'**
  String get orderAppSoon;

  /// No description provided for @orderTrackTitle.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma kuzatuvi'**
  String get orderTrackTitle;

  /// No description provided for @orderCrumbProfile.
  ///
  /// In uz, this message translates to:
  /// **'Profil'**
  String get orderCrumbProfile;

  /// No description provided for @orderCrumbOrders.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmalarim'**
  String get orderCrumbOrders;

  /// No description provided for @orderOrderNo.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma № {number}'**
  String orderOrderNo(Object number);

  /// No description provided for @orderHeadCancelled.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma bekor qilindi'**
  String get orderHeadCancelled;

  /// No description provided for @orderHeadDelivered.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma yetkazildi'**
  String get orderHeadDelivered;

  /// No description provided for @orderHeadHanded.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma berildi'**
  String get orderHeadHanded;

  /// No description provided for @orderHeadAwaiting.
  ///
  /// In uz, this message translates to:
  /// **'To‘lov kutilmoqda'**
  String get orderHeadAwaiting;

  /// No description provided for @orderHeadMinutes.
  ///
  /// In uz, this message translates to:
  /// **'Taxminan {minutes} daqiqada yetib keladi'**
  String orderHeadMinutes(Object minutes);

  /// No description provided for @orderHeadReadyCourier.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma tayyor — kuryer olib ketmoqda'**
  String get orderHeadReadyCourier;

  /// No description provided for @orderHeadReadyPickup.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma tayyor — filialdan olib keting'**
  String get orderHeadReadyPickup;

  /// No description provided for @orderHeadArrive.
  ///
  /// In uz, this message translates to:
  /// **'Taxminan {time} da yetib keladi'**
  String orderHeadArrive(Object time);

  /// No description provided for @orderHeadReadyAt.
  ///
  /// In uz, this message translates to:
  /// **'Taxminan {time} da tayyor bo‘ladi'**
  String orderHeadReadyAt(Object time);

  /// No description provided for @orderHoldUntil.
  ///
  /// In uz, this message translates to:
  /// **'{time} gacha saqlanadi'**
  String orderHoldUntil(Object time);

  /// No description provided for @orderYandexRoute.
  ///
  /// In uz, this message translates to:
  /// **'Yandex’da yo‘l'**
  String get orderYandexRoute;

  /// No description provided for @orderPinBranch.
  ///
  /// In uz, this message translates to:
  /// **'Filial'**
  String get orderPinBranch;

  /// No description provided for @orderPinCourier.
  ///
  /// In uz, this message translates to:
  /// **'Kuryer'**
  String get orderPinCourier;

  /// No description provided for @orderMapLive.
  ///
  /// In uz, this message translates to:
  /// **'Kuryer joylashuvi xaritada jonli ko‘rsatiladi'**
  String get orderMapLive;

  /// No description provided for @orderCourier.
  ///
  /// In uz, this message translates to:
  /// **'Kuryer: {name}'**
  String orderCourier(Object name);

  /// No description provided for @orderCourierSub.
  ///
  /// In uz, this message translates to:
  /// **'DarmonGo kuryeri'**
  String get orderCourierSub;

  /// No description provided for @orderTellCourier.
  ///
  /// In uz, this message translates to:
  /// **'Kuryerga ayting:'**
  String get orderTellCourier;

  /// No description provided for @orderTellBranch.
  ///
  /// In uz, this message translates to:
  /// **'Filialda ayting:'**
  String get orderTellBranch;

  /// No description provided for @orderNoCodeNoOrder.
  ///
  /// In uz, this message translates to:
  /// **'Kodsiz buyurtma berilmaydi'**
  String get orderNoCodeNoOrder;

  /// No description provided for @orderHelp.
  ///
  /// In uz, this message translates to:
  /// **'Yordam kerakmi? Qo‘llab-quvvatlash'**
  String get orderHelp;

  /// No description provided for @orderStatusReadyPickup.
  ///
  /// In uz, this message translates to:
  /// **'Olishga tayyor'**
  String get orderStatusReadyPickup;

  /// No description provided for @orderStatusDeliveredPickup.
  ///
  /// In uz, this message translates to:
  /// **'Topshirildi'**
  String get orderStatusDeliveredPickup;

  /// No description provided for @cancelButton.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmani bekor qilish'**
  String get cancelButton;

  /// No description provided for @cancelTitle.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma bekor qilinsinmi?'**
  String get cancelTitle;

  /// No description provided for @cancelText.
  ///
  /// In uz, this message translates to:
  /// **'№ {number}. Band qilingan dorilar filialga qaytariladi.'**
  String cancelText(Object number);

  /// No description provided for @cancelTextPaid.
  ///
  /// In uz, this message translates to:
  /// **'№ {number}. Band qilingan dorilar filialga qaytariladi. Onlayn to‘langan pul kartangizga qaytariladi.'**
  String cancelTextPaid(Object number);

  /// No description provided for @cancelYes.
  ///
  /// In uz, this message translates to:
  /// **'Ha, bekor qilish'**
  String get cancelYes;

  /// No description provided for @cancelNo.
  ///
  /// In uz, this message translates to:
  /// **'Ortga'**
  String get cancelNo;

  /// No description provided for @cancelLateTitle.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmani endi bekor qilib bo‘lmaydi'**
  String get cancelLateTitle;

  /// No description provided for @cancelLateText.
  ///
  /// In uz, this message translates to:
  /// **'Filial yig‘ishni boshlagan. Savollar bo‘lsa, yordam xizmatiga yozing.'**
  String get cancelLateText;

  /// No description provided for @cancelHelp.
  ///
  /// In uz, this message translates to:
  /// **'Yordam'**
  String get cancelHelp;

  /// No description provided for @cancelNetTitle.
  ///
  /// In uz, this message translates to:
  /// **'Aloqa uzildi'**
  String get cancelNetTitle;

  /// No description provided for @cancelFailTitle.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilib bo‘lmadi. Qayta urinib ko‘ring.'**
  String get cancelFailTitle;

  /// No description provided for @cancelRetry.
  ///
  /// In uz, this message translates to:
  /// **'Qayta urinish'**
  String get cancelRetry;

  /// No description provided for @accountProfile.
  ///
  /// In uz, this message translates to:
  /// **'Profil'**
  String get accountProfile;

  /// No description provided for @accountOrders.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmalarim'**
  String get accountOrders;

  /// No description provided for @accountAddresses.
  ///
  /// In uz, this message translates to:
  /// **'Manzillarim'**
  String get accountAddresses;

  /// No description provided for @accountFavorites.
  ///
  /// In uz, this message translates to:
  /// **'Sevimlilar'**
  String get accountFavorites;

  /// No description provided for @accountPrescriptions.
  ///
  /// In uz, this message translates to:
  /// **'Retseptlarim'**
  String get accountPrescriptions;

  /// No description provided for @accountReceipts.
  ///
  /// In uz, this message translates to:
  /// **'Elektron cheklar'**
  String get accountReceipts;

  /// No description provided for @accountNotifications.
  ///
  /// In uz, this message translates to:
  /// **'Bildirishnomalar'**
  String get accountNotifications;

  /// No description provided for @accountSettings.
  ///
  /// In uz, this message translates to:
  /// **'Sozlamalar'**
  String get accountSettings;

  /// No description provided for @accountMenu.
  ///
  /// In uz, this message translates to:
  /// **'Kabinet menyusi'**
  String get accountMenu;

  /// No description provided for @accountNoName.
  ///
  /// In uz, this message translates to:
  /// **'Ism kiritilmagan'**
  String get accountNoName;

  /// No description provided for @accountLogout.
  ///
  /// In uz, this message translates to:
  /// **'Chiqish'**
  String get accountLogout;

  /// No description provided for @accountLogoutFull.
  ///
  /// In uz, this message translates to:
  /// **'Tizimdan chiqish'**
  String get accountLogoutFull;

  /// No description provided for @accountToday.
  ///
  /// In uz, this message translates to:
  /// **'Bugun, {time}'**
  String accountToday(Object time);

  /// No description provided for @accountYesterday.
  ///
  /// In uz, this message translates to:
  /// **'Kecha, {time}'**
  String accountYesterday(Object time);

  /// No description provided for @accountCardDelivery.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazib berish — {address}'**
  String accountCardDelivery(Object address);

  /// No description provided for @accountCardPickup.
  ///
  /// In uz, this message translates to:
  /// **'Olib ketish — DarmonGo {branch}'**
  String accountCardPickup(Object branch);

  /// No description provided for @accountCardPickupCode.
  ///
  /// In uz, this message translates to:
  /// **'Olib ketish — DarmonGo {branch}, kod {code}'**
  String accountCardPickupCode(Object branch, Object code);

  /// No description provided for @accountTotal.
  ///
  /// In uz, this message translates to:
  /// **'Jami'**
  String get accountTotal;

  /// No description provided for @accountTrack.
  ///
  /// In uz, this message translates to:
  /// **'Kuzatish'**
  String get accountTrack;

  /// No description provided for @accountReorder.
  ///
  /// In uz, this message translates to:
  /// **'Qayta buyurtma'**
  String get accountReorder;

  /// No description provided for @accountReceipt.
  ///
  /// In uz, this message translates to:
  /// **'Chek'**
  String get accountReceipt;

  /// No description provided for @accountDetails.
  ///
  /// In uz, this message translates to:
  /// **'Tafsilotlar'**
  String get accountDetails;

  /// No description provided for @accountReorderFailed.
  ///
  /// In uz, this message translates to:
  /// **'Savatga qo‘shib bo‘lmadi. Qayta urinib ko‘ring.'**
  String get accountReorderFailed;

  /// No description provided for @accountNameRequired.
  ///
  /// In uz, this message translates to:
  /// **'Ismingizni kiriting (1–60 belgi)'**
  String get accountNameRequired;

  /// No description provided for @accountSaved.
  ///
  /// In uz, this message translates to:
  /// **'Saqlandi'**
  String get accountSaved;

  /// No description provided for @accountSaveFailed.
  ///
  /// In uz, this message translates to:
  /// **'Saqlab bo‘lmadi. Qayta urinib ko‘ring.'**
  String get accountSaveFailed;

  /// No description provided for @accountEditProfile.
  ///
  /// In uz, this message translates to:
  /// **'Ma’lumotlarni tahrirlash'**
  String get accountEditProfile;

  /// No description provided for @accountPersonal.
  ///
  /// In uz, this message translates to:
  /// **'Shaxsiy ma’lumotlar'**
  String get accountPersonal;

  /// No description provided for @accountName.
  ///
  /// In uz, this message translates to:
  /// **'Ism'**
  String get accountName;

  /// No description provided for @accountPhone.
  ///
  /// In uz, this message translates to:
  /// **'Telefon'**
  String get accountPhone;

  /// No description provided for @accountPhoneHint.
  ///
  /// In uz, this message translates to:
  /// **'Raqamni o‘zgartirish uchun yordam xizmatiga murojaat qiling'**
  String get accountPhoneHint;

  /// No description provided for @accountLang.
  ///
  /// In uz, this message translates to:
  /// **'Til'**
  String get accountLang;

  /// No description provided for @accountSave.
  ///
  /// In uz, this message translates to:
  /// **'Saqlash'**
  String get accountSave;

  /// No description provided for @accountActiveOrders.
  ///
  /// In uz, this message translates to:
  /// **'Faol buyurtmalar'**
  String get accountActiveOrders;

  /// No description provided for @accountAll.
  ///
  /// In uz, this message translates to:
  /// **'Barchasi'**
  String get accountAll;

  /// No description provided for @accountNoActive.
  ///
  /// In uz, this message translates to:
  /// **'Hozir faol buyurtma yo‘q.'**
  String get accountNoActive;

  /// No description provided for @accountToCatalog.
  ///
  /// In uz, this message translates to:
  /// **'Katalogga o‘tish'**
  String get accountToCatalog;

  /// No description provided for @accountOrderTabs.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmalar guruhlari'**
  String get accountOrderTabs;

  /// No description provided for @accountTabActive.
  ///
  /// In uz, this message translates to:
  /// **'Faol'**
  String get accountTabActive;

  /// No description provided for @accountTabCompleted.
  ///
  /// In uz, this message translates to:
  /// **'Yakunlangan'**
  String get accountTabCompleted;

  /// No description provided for @accountTabCancelled.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilingan'**
  String get accountTabCancelled;

  /// No description provided for @accountEmptyActive.
  ///
  /// In uz, this message translates to:
  /// **'Faol buyurtmalar yo‘q'**
  String get accountEmptyActive;

  /// No description provided for @accountEmptyCompleted.
  ///
  /// In uz, this message translates to:
  /// **'Yakunlangan buyurtmalar yo‘q'**
  String get accountEmptyCompleted;

  /// No description provided for @accountEmptyCancelled.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilingan buyurtmalar yo‘q'**
  String get accountEmptyCancelled;

  /// No description provided for @accountEmptyActiveText.
  ///
  /// In uz, this message translates to:
  /// **'Dorilarni katalogdan tanlang — filialdan olib keting yoki uyga buyurtma qiling.'**
  String get accountEmptyActiveText;

  /// No description provided for @accountPrev.
  ///
  /// In uz, this message translates to:
  /// **'Oldingi'**
  String get accountPrev;

  /// No description provided for @accountNext.
  ///
  /// In uz, this message translates to:
  /// **'Keyingi'**
  String get accountNext;

  /// No description provided for @accountEntrance.
  ///
  /// In uz, this message translates to:
  /// **'{n}-podyezd'**
  String accountEntrance(Object n);

  /// No description provided for @accountFloor.
  ///
  /// In uz, this message translates to:
  /// **'{n}-qavat'**
  String accountFloor(Object n);

  /// No description provided for @accountApartmentN.
  ///
  /// In uz, this message translates to:
  /// **'{n}-xonadon'**
  String accountApartmentN(Object n);

  /// No description provided for @accountIntercomN.
  ///
  /// In uz, this message translates to:
  /// **'domofon {n}'**
  String accountIntercomN(Object n);

  /// No description provided for @accountCancelHint.
  ///
  /// In uz, this message translates to:
  /// **'Filial yig‘ishni boshlaguncha buyurtmani bekor qilishingiz mumkin.'**
  String get accountCancelHint;

  /// No description provided for @accountDeliveryTo.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazib berish: {address}'**
  String accountDeliveryTo(Object address);

  /// No description provided for @accountCourierFrom.
  ///
  /// In uz, this message translates to:
  /// **'Kuryer DarmonGo {branch} filialidan olib keladi'**
  String accountCourierFrom(Object branch);

  /// No description provided for @accountOpen247.
  ///
  /// In uz, this message translates to:
  /// **'Ochiq, 24/7'**
  String get accountOpen247;

  /// No description provided for @accountHandoverLine.
  ///
  /// In uz, this message translates to:
  /// **'Kuryerga aytiladigan kod: {code}'**
  String accountHandoverLine(Object code);

  /// No description provided for @accountPickupLineUntil.
  ///
  /// In uz, this message translates to:
  /// **'Olish kodi: {code} — buyurtma {time} gacha saqlanadi'**
  String accountPickupLineUntil(Object code, Object time);

  /// No description provided for @accountPickupLine.
  ///
  /// In uz, this message translates to:
  /// **'Olish kodi: {code} — buyurtma {hours} soat saqlanadi'**
  String accountPickupLine(Object code, Object hours);

  /// No description provided for @accountItems.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmadagi mahsulotlar'**
  String get accountItems;

  /// No description provided for @accountLineMeta.
  ///
  /// In uz, this message translates to:
  /// **'{mode}, {qty} dona'**
  String accountLineMeta(Object mode, Object qty);

  /// No description provided for @accountPayment.
  ///
  /// In uz, this message translates to:
  /// **'To‘lov'**
  String get accountPayment;

  /// No description provided for @accountGoods.
  ///
  /// In uz, this message translates to:
  /// **'Tovarlar, {count} dona'**
  String accountGoods(Object count);

  /// No description provided for @accountPickup.
  ///
  /// In uz, this message translates to:
  /// **'Olib ketish'**
  String get accountPickup;

  /// No description provided for @accountMethod.
  ///
  /// In uz, this message translates to:
  /// **'Usul'**
  String get accountMethod;

  /// No description provided for @accountHelp.
  ///
  /// In uz, this message translates to:
  /// **'Yordam'**
  String get accountHelp;

  /// No description provided for @accountReceiptsLink.
  ///
  /// In uz, this message translates to:
  /// **'Elektron cheklar'**
  String get accountReceiptsLink;

  /// No description provided for @accountReceiptLater.
  ///
  /// In uz, this message translates to:
  /// **'Elektron chek buyurtma topshirilgach shu yerda paydo bo‘ladi.'**
  String get accountReceiptLater;

  /// No description provided for @accountLabelHome.
  ///
  /// In uz, this message translates to:
  /// **'Uy'**
  String get accountLabelHome;

  /// No description provided for @accountLabelWork.
  ///
  /// In uz, this message translates to:
  /// **'Ish'**
  String get accountLabelWork;

  /// No description provided for @accountLabelOther.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa'**
  String get accountLabelOther;

  /// No description provided for @accountDefault.
  ///
  /// In uz, this message translates to:
  /// **'Asosiy'**
  String get accountDefault;

  /// No description provided for @accountOutOfZone.
  ///
  /// In uz, this message translates to:
  /// **'Hududdan tashqarida'**
  String get accountOutOfZone;

  /// No description provided for @accountEdit.
  ///
  /// In uz, this message translates to:
  /// **'Tahrirlash'**
  String get accountEdit;

  /// No description provided for @accountDelete.
  ///
  /// In uz, this message translates to:
  /// **'O‘chirish'**
  String get accountDelete;

  /// No description provided for @accountDeleteTitle.
  ///
  /// In uz, this message translates to:
  /// **'Manzil o‘chirilsinmi?'**
  String get accountDeleteTitle;

  /// No description provided for @accountDeleteYes.
  ///
  /// In uz, this message translates to:
  /// **'Ha, o‘chirish'**
  String get accountDeleteYes;

  /// No description provided for @accountBack.
  ///
  /// In uz, this message translates to:
  /// **'Ortga'**
  String get accountBack;

  /// No description provided for @accountLocating.
  ///
  /// In uz, this message translates to:
  /// **'Joylashuv aniqlanmoqda…'**
  String get accountLocating;

  /// No description provided for @accountLocateDenied.
  ///
  /// In uz, this message translates to:
  /// **'Joylashuvga ruxsat berilmadi. Xaritada nuqtani bosing.'**
  String get accountLocateDenied;

  /// No description provided for @accountLocateUnavailable.
  ///
  /// In uz, this message translates to:
  /// **'Joylashuvni aniqlab bo‘lmadi. Xaritada nuqtani bosing.'**
  String get accountLocateUnavailable;

  /// No description provided for @accountAddressRequired.
  ///
  /// In uz, this message translates to:
  /// **'Manzilni kiriting'**
  String get accountAddressRequired;

  /// No description provided for @accountPinRequired.
  ///
  /// In uz, this message translates to:
  /// **'Xaritada aniq joyni belgilang'**
  String get accountPinRequired;

  /// No description provided for @accountLimitReached.
  ///
  /// In uz, this message translates to:
  /// **'Ko‘pi bilan 10 ta manzil saqlash mumkin'**
  String get accountLimitReached;

  /// No description provided for @accountAddressLabel.
  ///
  /// In uz, this message translates to:
  /// **'Manzil'**
  String get accountAddressLabel;

  /// No description provided for @accountAddressPlaceholder.
  ///
  /// In uz, this message translates to:
  /// **'Tuman, ko‘cha, uy'**
  String get accountAddressPlaceholder;

  /// No description provided for @accountHere.
  ///
  /// In uz, this message translates to:
  /// **'Shu yerda'**
  String get accountHere;

  /// No description provided for @accountMapLabel.
  ///
  /// In uz, this message translates to:
  /// **'Manzilni xaritada belgilash'**
  String get accountMapLabel;

  /// No description provided for @accountMyLocation.
  ///
  /// In uz, this message translates to:
  /// **'Joylashuvim'**
  String get accountMyLocation;

  /// No description provided for @accountPinMove.
  ///
  /// In uz, this message translates to:
  /// **'Pinni surib aniq joyni belgilang'**
  String get accountPinMove;

  /// No description provided for @accountPinSet.
  ///
  /// In uz, this message translates to:
  /// **'Xaritada uyingiz joylashgan nuqtani bosing'**
  String get accountPinSet;

  /// No description provided for @accountInZone.
  ///
  /// In uz, this message translates to:
  /// **'Manzil yetkazish hududida. Eng yaqin filial — {branch}, {km}'**
  String accountInZone(Object branch, Object km);

  /// No description provided for @accountNotInZone.
  ///
  /// In uz, this message translates to:
  /// **'Bu manzil yetkazish hududidan tashqarida. Manzilni saqlash mumkin, buyurtmani esa filialdan olib ketasiz.'**
  String get accountNotInZone;

  /// No description provided for @accountAddressName.
  ///
  /// In uz, this message translates to:
  /// **'Manzil nomi'**
  String get accountAddressName;

  /// No description provided for @accountApartment.
  ///
  /// In uz, this message translates to:
  /// **'Xonadon yoki ofis'**
  String get accountApartment;

  /// No description provided for @accountEntranceL.
  ///
  /// In uz, this message translates to:
  /// **'Podyezd'**
  String get accountEntranceL;

  /// No description provided for @accountFloorL.
  ///
  /// In uz, this message translates to:
  /// **'Qavat'**
  String get accountFloorL;

  /// No description provided for @accountIntercom.
  ///
  /// In uz, this message translates to:
  /// **'Domofon kodi'**
  String get accountIntercom;

  /// No description provided for @accountMakeDefault.
  ///
  /// In uz, this message translates to:
  /// **'Asosiy manzil qilish'**
  String get accountMakeDefault;

  /// No description provided for @accountSaveAddress.
  ///
  /// In uz, this message translates to:
  /// **'Manzilni saqlash'**
  String get accountSaveAddress;

  /// No description provided for @accountAddAddress.
  ///
  /// In uz, this message translates to:
  /// **'Yangi manzil qo‘shish'**
  String get accountAddAddress;

  /// No description provided for @accountAddressCount.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta manzil'**
  String accountAddressCount(int count);

  /// No description provided for @accountNoAddresses.
  ///
  /// In uz, this message translates to:
  /// **'Saqlangan manzil yo‘q'**
  String get accountNoAddresses;

  /// No description provided for @accountNoAddressesText.
  ///
  /// In uz, this message translates to:
  /// **'Manzilni saqlang — keyingi buyurtmada uni qayta kiritmaysiz.'**
  String get accountNoAddressesText;

  /// No description provided for @accountNewAddress.
  ///
  /// In uz, this message translates to:
  /// **'Yangi manzil'**
  String get accountNewAddress;

  /// No description provided for @accountEditAddress.
  ///
  /// In uz, this message translates to:
  /// **'Manzilni tahrirlash'**
  String get accountEditAddress;

  /// No description provided for @accountAddAllToCart.
  ///
  /// In uz, this message translates to:
  /// **'Hammasini savatga'**
  String get accountAddAllToCart;

  /// No description provided for @accountAddedToCart.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta mahsulot savatga qo‘shildi.'**
  String accountAddedToCart(int count);

  /// No description provided for @accountToCart.
  ///
  /// In uz, this message translates to:
  /// **'Savatga o‘tish'**
  String get accountToCart;

  /// No description provided for @accountRxToCart.
  ///
  /// In uz, this message translates to:
  /// **'Dorini savatga qo‘shish'**
  String get accountRxToCart;

  /// No description provided for @accountRxWhere.
  ///
  /// In uz, this message translates to:
  /// **'Qaysi filialda bor'**
  String get accountRxWhere;

  /// No description provided for @accountProductCount.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta mahsulot'**
  String accountProductCount(int count);

  /// No description provided for @accountNoFavorites.
  ///
  /// In uz, this message translates to:
  /// **'Sevimlilar ro‘yxati bo‘sh'**
  String get accountNoFavorites;

  /// No description provided for @accountNoFavoritesText.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulot kartasidagi yurakchani bosing — u shu yerda saqlanadi.'**
  String get accountNoFavoritesText;

  /// No description provided for @accountRxActive.
  ///
  /// In uz, this message translates to:
  /// **'Faol — {date}gacha'**
  String accountRxActive(Object date);

  /// No description provided for @accountRxUsed.
  ///
  /// In uz, this message translates to:
  /// **'Ishlatilgan'**
  String get accountRxUsed;

  /// No description provided for @accountRxExpired.
  ///
  /// In uz, this message translates to:
  /// **'Muddati o‘tgan — {date}'**
  String accountRxExpired(Object date);

  /// No description provided for @accountRxCount.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta faol retsept'**
  String accountRxCount(int count);

  /// No description provided for @accountRxInfo.
  ///
  /// In uz, this message translates to:
  /// **'Elektron retseptlar DMED tizimidan telefon raqamingiz bo‘yicha olinadi. Retseptli dori faqat filialda beriladi.'**
  String get accountRxInfo;

  /// No description provided for @accountNoRx.
  ///
  /// In uz, this message translates to:
  /// **'Elektron retseptlar yo‘q'**
  String get accountNoRx;

  /// No description provided for @accountNoRxText.
  ///
  /// In uz, this message translates to:
  /// **'Shifokor retsept yozganda u shu yerda paydo bo‘ladi.'**
  String get accountNoRxText;

  /// No description provided for @accountRxNo.
  ///
  /// In uz, this message translates to:
  /// **'Retsept № {number}'**
  String accountRxNo(Object number);

  /// No description provided for @accountRxMeta.
  ///
  /// In uz, this message translates to:
  /// **'{date}. Shifokor: {doctor}'**
  String accountRxMeta(Object date, Object doctor);

  /// No description provided for @accountPacks.
  ///
  /// In uz, this message translates to:
  /// **'{count} qadoq'**
  String accountPacks(int count);

  /// No description provided for @accountOpenReceipt.
  ///
  /// In uz, this message translates to:
  /// **'Chekni ochish'**
  String get accountOpenReceipt;

  /// No description provided for @accountReceiptSoon.
  ///
  /// In uz, this message translates to:
  /// **'Tez orada'**
  String get accountReceiptSoon;

  /// No description provided for @accountReceiptCount.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta chek'**
  String accountReceiptCount(int count);

  /// No description provided for @accountNoReceipts.
  ///
  /// In uz, this message translates to:
  /// **'Hozircha cheklar yo‘q'**
  String get accountNoReceipts;

  /// No description provided for @accountNoReceiptsText.
  ///
  /// In uz, this message translates to:
  /// **'Chek buyurtma topshirilgach shu yerda paydo bo‘ladi.'**
  String get accountNoReceiptsText;

  /// No description provided for @accountColDate.
  ///
  /// In uz, this message translates to:
  /// **'Sana'**
  String get accountColDate;

  /// No description provided for @accountColOrder.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma'**
  String get accountColOrder;

  /// No description provided for @accountColBranch.
  ///
  /// In uz, this message translates to:
  /// **'Filial'**
  String get accountColBranch;

  /// No description provided for @accountColSum.
  ///
  /// In uz, this message translates to:
  /// **'Summa'**
  String get accountColSum;

  /// No description provided for @accountReceiptPendingNote.
  ///
  /// In uz, this message translates to:
  /// **'Fiskal chek havolasi kassa dasturi ulangach paydo bo‘ladi.'**
  String get accountReceiptPendingNote;

  /// No description provided for @accountReceiptNote.
  ///
  /// In uz, this message translates to:
  /// **'Chek soliq tizimidagi fiskal chek sahifasida ochiladi.'**
  String get accountReceiptNote;

  /// No description provided for @accountReadAll.
  ///
  /// In uz, this message translates to:
  /// **'Hammasini o‘qilgan deb belgilash'**
  String get accountReadAll;

  /// No description provided for @accountReadAllTitle.
  ///
  /// In uz, this message translates to:
  /// **'Hammasini o‘qilgan deb belgilaysizmi?'**
  String get accountReadAllTitle;

  /// No description provided for @accountReadAllText.
  ///
  /// In uz, this message translates to:
  /// **'Barcha yangi bildirishnomalar o‘qilgan bo‘ladi.'**
  String get accountReadAllText;

  /// No description provided for @accountReadAllYes.
  ///
  /// In uz, this message translates to:
  /// **'Ha, belgilash'**
  String get accountReadAllYes;

  /// No description provided for @accountReadAllFailed.
  ///
  /// In uz, this message translates to:
  /// **'Belgilab bo‘lmadi. Qayta urinib ko‘ring.'**
  String get accountReadAllFailed;

  /// No description provided for @accountDayToday.
  ///
  /// In uz, this message translates to:
  /// **'Bugun'**
  String get accountDayToday;

  /// No description provided for @accountDayYesterday.
  ///
  /// In uz, this message translates to:
  /// **'Kecha'**
  String get accountDayYesterday;

  /// No description provided for @accountUnread.
  ///
  /// In uz, this message translates to:
  /// **'O‘qilmagan'**
  String get accountUnread;

  /// No description provided for @accountNewCount.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta yangi'**
  String accountNewCount(int count);

  /// No description provided for @accountNoNotifications.
  ///
  /// In uz, this message translates to:
  /// **'Bildirishnomalar yo‘q'**
  String get accountNoNotifications;

  /// No description provided for @accountNoNotificationsText.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma holati o‘zgarganda shu yerda xabar beramiz.'**
  String get accountNoNotificationsText;

  /// No description provided for @accountSetSms.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma holati — SMS'**
  String get accountSetSms;

  /// No description provided for @accountSetSmsSub.
  ///
  /// In uz, this message translates to:
  /// **'Qabul qilindi, tayyor, yo‘lda, yetkazildi'**
  String get accountSetSmsSub;

  /// No description provided for @accountSetPush.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma holati — push'**
  String get accountSetPush;

  /// No description provided for @accountSetPushSub.
  ///
  /// In uz, this message translates to:
  /// **'Ilova va brauzer orqali'**
  String get accountSetPushSub;

  /// No description provided for @accountSetMarketing.
  ///
  /// In uz, this message translates to:
  /// **'Aksiya va yangiliklar'**
  String get accountSetMarketing;

  /// No description provided for @accountSetMarketingSub.
  ///
  /// In uz, this message translates to:
  /// **'Haftasiga ko‘pi bilan bir marta'**
  String get accountSetMarketingSub;

  /// No description provided for @branchesTitle.
  ///
  /// In uz, this message translates to:
  /// **'Dorixonalar'**
  String get branchesTitle;

  /// No description provided for @branchesMetaDescription.
  ///
  /// In uz, this message translates to:
  /// **'DarmonGo dorixonalari Toshkentda: manzillar, ish vaqti va xarita. Filialni tanlang — dorini olib keting yoki uyga buyurtma qiling.'**
  String get branchesMetaDescription;

  /// No description provided for @branchesCount.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta filial'**
  String branchesCount(int count);

  /// No description provided for @branchesCount247.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta filial, hammasi 24/7'**
  String branchesCount247(int count);

  /// No description provided for @branchesBranchMeta.
  ///
  /// In uz, this message translates to:
  /// **'{name}: {address}. Ish vaqti, telefon va xarita.'**
  String branchesBranchMeta(Object address, Object name);

  /// No description provided for @branchesNearest.
  ///
  /// In uz, this message translates to:
  /// **'Eng yaqin'**
  String get branchesNearest;

  /// No description provided for @branchesOpen247.
  ///
  /// In uz, this message translates to:
  /// **'Ochiq, 24/7'**
  String get branchesOpen247;

  /// No description provided for @branchesOpen.
  ///
  /// In uz, this message translates to:
  /// **'Ochiq'**
  String get branchesOpen;

  /// No description provided for @branchesServices.
  ///
  /// In uz, this message translates to:
  /// **'Olib ketish va yetkazish'**
  String get branchesServices;

  /// No description provided for @branchesChosen.
  ///
  /// In uz, this message translates to:
  /// **'Tanlangan'**
  String get branchesChosen;

  /// No description provided for @branchesPickHere.
  ///
  /// In uz, this message translates to:
  /// **'Shu filialdan olish'**
  String get branchesPickHere;

  /// No description provided for @branchesLocating.
  ///
  /// In uz, this message translates to:
  /// **'Joylashuv aniqlanmoqda…'**
  String get branchesLocating;

  /// No description provided for @branchesLocateDenied.
  ///
  /// In uz, this message translates to:
  /// **'Joylashuvga ruxsat berilmadi'**
  String get branchesLocateDenied;

  /// No description provided for @branchesLocateUnavailable.
  ///
  /// In uz, this message translates to:
  /// **'Joylashuvni aniqlab bo‘lmadi'**
  String get branchesLocateUnavailable;

  /// No description provided for @branchesYouAreHere.
  ///
  /// In uz, this message translates to:
  /// **'Siz shu yerdasiz'**
  String get branchesYouAreHere;

  /// No description provided for @branchesView.
  ///
  /// In uz, this message translates to:
  /// **'Ko‘rinish'**
  String get branchesView;

  /// No description provided for @branchesList.
  ///
  /// In uz, this message translates to:
  /// **'Ro‘yxat'**
  String get branchesList;

  /// No description provided for @branchesMap.
  ///
  /// In uz, this message translates to:
  /// **'Xarita'**
  String get branchesMap;

  /// No description provided for @branchesSearch.
  ///
  /// In uz, this message translates to:
  /// **'Manzil, tuman yoki filial nomi'**
  String get branchesSearch;

  /// No description provided for @branchesNearestChip.
  ///
  /// In uz, this message translates to:
  /// **'Eng yaqini'**
  String get branchesNearestChip;

  /// No description provided for @branchesDistrict.
  ///
  /// In uz, this message translates to:
  /// **'Tuman'**
  String get branchesDistrict;

  /// No description provided for @branchesNotFound.
  ///
  /// In uz, this message translates to:
  /// **'Bunday filial topilmadi. Boshqa nom yoki tumanni kiriting.'**
  String get branchesNotFound;

  /// No description provided for @branchesMore.
  ///
  /// In uz, this message translates to:
  /// **'Yana {count} ta filial'**
  String branchesMore(int count);

  /// No description provided for @branchesMapLabel.
  ///
  /// In uz, this message translates to:
  /// **'Dorixonalar xaritasi'**
  String get branchesMapLabel;

  /// No description provided for @branchesChoose.
  ///
  /// In uz, this message translates to:
  /// **'Shu filialni tanlash'**
  String get branchesChoose;

  /// No description provided for @branchesDirections.
  ///
  /// In uz, this message translates to:
  /// **'Yo‘nalish olish'**
  String get branchesDirections;

  /// No description provided for @branchesNewTab.
  ///
  /// In uz, this message translates to:
  /// **'(yangi oynada)'**
  String get branchesNewTab;

  /// No description provided for @branchesHours247.
  ///
  /// In uz, this message translates to:
  /// **'Har kuni, 24 soat'**
  String get branchesHours247;

  /// No description provided for @branchesAddress.
  ///
  /// In uz, this message translates to:
  /// **'Manzil'**
  String get branchesAddress;

  /// No description provided for @branchesHours.
  ///
  /// In uz, this message translates to:
  /// **'Ish vaqti'**
  String get branchesHours;

  /// No description provided for @branchesPhone.
  ///
  /// In uz, this message translates to:
  /// **'Telefon'**
  String get branchesPhone;

  /// No description provided for @branchesDelivery.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazish'**
  String get branchesDelivery;

  /// No description provided for @branchesDeliveryText.
  ///
  /// In uz, this message translates to:
  /// **'Atrofdagi manzillarga; narx va vaqt savatda hisoblanadi'**
  String get branchesDeliveryText;

  /// No description provided for @branchesPickup.
  ///
  /// In uz, this message translates to:
  /// **'Olib ketish'**
  String get branchesPickup;

  /// No description provided for @branchesDeliveryBadge.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazib berish'**
  String get branchesDeliveryBadge;

  /// No description provided for @branchesInfo.
  ///
  /// In uz, this message translates to:
  /// **'Filial haqida'**
  String get branchesInfo;

  /// No description provided for @branchesNearby.
  ///
  /// In uz, this message translates to:
  /// **'Yaqin filiallar'**
  String get branchesNearby;

  /// No description provided for @appTabHome.
  ///
  /// In uz, this message translates to:
  /// **'Bosh sahifa'**
  String get appTabHome;

  /// No description provided for @appNotifications.
  ///
  /// In uz, this message translates to:
  /// **'Bildirishnomalar'**
  String get appNotifications;

  /// No description provided for @appNotificationsCount.
  ///
  /// In uz, this message translates to:
  /// **'Bildirishnomalar: {count} ta yangi'**
  String appNotificationsCount(Object count);

  /// No description provided for @appProfileTitle.
  ///
  /// In uz, this message translates to:
  /// **'Profil'**
  String get appProfileTitle;

  /// No description provided for @appGuestTitle.
  ///
  /// In uz, this message translates to:
  /// **'Kirish yoki ro‘yxatdan o‘tish'**
  String get appGuestTitle;

  /// No description provided for @appGuestText.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmalar, manzillar va retseptlar bir joyda.'**
  String get appGuestText;

  /// No description provided for @appGuestLogin.
  ///
  /// In uz, this message translates to:
  /// **'Kirish'**
  String get appGuestLogin;

  /// No description provided for @appHelpGroup.
  ///
  /// In uz, this message translates to:
  /// **'Yordam'**
  String get appHelpGroup;

  /// No description provided for @appPharmacies.
  ///
  /// In uz, this message translates to:
  /// **'Dorixonalar'**
  String get appPharmacies;

  /// No description provided for @appHelpDocs.
  ///
  /// In uz, this message translates to:
  /// **'Yordam va hujjatlar'**
  String get appHelpDocs;

  /// No description provided for @appContactUs.
  ///
  /// In uz, this message translates to:
  /// **'Biz bilan bog‘lanish'**
  String get appContactUs;

  /// No description provided for @appLanguage.
  ///
  /// In uz, this message translates to:
  /// **'Til'**
  String get appLanguage;

  /// No description provided for @appLogout.
  ///
  /// In uz, this message translates to:
  /// **'Chiqish'**
  String get appLogout;

  /// No description provided for @appVersion.
  ///
  /// In uz, this message translates to:
  /// **'DarmonGo, versiya {version}'**
  String appVersion(Object version);

  /// No description provided for @appOfflineTitle.
  ///
  /// In uz, this message translates to:
  /// **'Internet aloqasi yo‘q'**
  String get appOfflineTitle;

  /// No description provided for @appOfflineText.
  ///
  /// In uz, this message translates to:
  /// **'Aloqani tekshirib, qayta urinib ko‘ring. Savatdagi mahsulotlar saqlanib turadi.'**
  String get appOfflineText;

  /// No description provided for @appOfflineBanner.
  ///
  /// In uz, this message translates to:
  /// **'Aloqa uzildi'**
  String get appOfflineBanner;

  /// No description provided for @appUpdateTitle.
  ///
  /// In uz, this message translates to:
  /// **'Ilovani yangilang'**
  String get appUpdateTitle;

  /// No description provided for @appUpdateText.
  ///
  /// In uz, this message translates to:
  /// **'Yangi versiyada xatolar tuzatilgan. Davom etish uchun ilovani yangilang.'**
  String get appUpdateText;

  /// No description provided for @appUpdateButton.
  ///
  /// In uz, this message translates to:
  /// **'Yangilash'**
  String get appUpdateButton;

  /// No description provided for @appLocationDeniedTitle.
  ///
  /// In uz, this message translates to:
  /// **'Joylashuvga ruxsat berilmagan'**
  String get appLocationDeniedTitle;

  /// No description provided for @appLocationDeniedText.
  ///
  /// In uz, this message translates to:
  /// **'Eng yaqin filialni topish uchun ruxsat bering yoki filialni ro‘yxatdan tanlang.'**
  String get appLocationDeniedText;

  /// No description provided for @appOpenSettings.
  ///
  /// In uz, this message translates to:
  /// **'Sozlamalarni ochish'**
  String get appOpenSettings;

  /// No description provided for @appComingSoon.
  ///
  /// In uz, this message translates to:
  /// **'Bu bo‘lim keyingi bosqichda qo‘shiladi'**
  String get appComingSoon;

  /// No description provided for @appNotFoundTitle.
  ///
  /// In uz, this message translates to:
  /// **'Topilmadi'**
  String get appNotFoundTitle;

  /// No description provided for @appNotFoundText.
  ///
  /// In uz, this message translates to:
  /// **'Sahifa o‘chirilgan yoki havola eskirgan.'**
  String get appNotFoundText;

  /// No description provided for @appCallSupport.
  ///
  /// In uz, this message translates to:
  /// **'Qo‘ng‘iroq qilish'**
  String get appCallSupport;

  /// No description provided for @appTopicChoose.
  ///
  /// In uz, this message translates to:
  /// **'Mavzuni tanlang'**
  String get appTopicChoose;

  /// No description provided for @appProductTitle.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulot'**
  String get appProductTitle;

  /// No description provided for @appNotifyTitle.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma holatini o‘tkazib yubormang'**
  String get appNotifyTitle;

  /// No description provided for @appNotifyText.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma tayyor bo‘lganda va kuryer yo‘lga chiqqanda xabar beramiz. Reklama yubormaymiz.'**
  String get appNotifyText;

  /// No description provided for @appNotifyAllow.
  ///
  /// In uz, this message translates to:
  /// **'Ruxsat berish'**
  String get appNotifyAllow;

  /// No description provided for @appNotifyLater.
  ///
  /// In uz, this message translates to:
  /// **'Keyinroq'**
  String get appNotifyLater;

  /// No description provided for @appNotifyChannel.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma holati'**
  String get appNotifyChannel;

  /// No description provided for @appFavoritesGuestText.
  ///
  /// In uz, this message translates to:
  /// **'Yoqqan dorilarni saqlash uchun hisobingizga kiring — ular istalgan qurilmada ko‘rinadi.'**
  String get appFavoritesGuestText;
}

class _LDelegate extends LocalizationsDelegate<L> {
  const _LDelegate();

  @override
  Future<L> load(Locale locale) {
    return SynchronousFuture<L>(lookupL(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ru', 'uz'].contains(locale.languageCode);

  @override
  bool shouldReload(_LDelegate old) => false;
}

L lookupL(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ru':
      return LRu();
    case 'uz':
      return LUz();
  }

  throw FlutterError(
    'L.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
