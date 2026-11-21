// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class LRu extends L {
  LRu([String locale = 'ru']) : super(locale);

  @override
  String get commonHome => 'Главная';

  @override
  String get commonClose => 'Закрыть';

  @override
  String get commonMapPinHint =>
      'Нажмите на метку на карте, чтобы увидеть информацию о филиале';

  @override
  String get commonBack => 'Назад';

  @override
  String get commonRetry => 'Повторить';

  @override
  String get commonLoading => 'Загрузка…';

  @override
  String get commonNetworkError => 'Нет соединения';

  @override
  String get commonNetworkErrorText =>
      'Проверьте подключение к интернету и попробуйте снова.';

  @override
  String get commonAll => 'Все';

  @override
  String get commonSkipToContent => 'Перейти к основному содержанию';

  @override
  String commonKm(Object value) {
    return '$value км';
  }

  @override
  String get commonDecrease => 'Уменьшить';

  @override
  String get commonIncrease => 'Увеличить';

  @override
  String get langLabel => 'Язык';

  @override
  String get langUz => 'O‘z';

  @override
  String get langRu => 'Ру';

  @override
  String get langUzFull => 'O‘zbekcha';

  @override
  String get langRuFull => 'Русский';

  @override
  String get langSwitchTo => 'Сменить язык';

  @override
  String get headerCity => 'Ташкент';

  @override
  String get headerCatalog => 'Каталог';

  @override
  String get headerSearchPlaceholder =>
      'Лекарство, действующее вещество или производитель';

  @override
  String get headerSearchPlaceholderTablet =>
      'Лекарство, вещество или производитель';

  @override
  String get headerSearchPlaceholderMobile => 'Название лекарства или вещества';

  @override
  String get headerSearch => 'Найти';

  @override
  String get headerClear => 'Очистить';

  @override
  String get headerFavorites => 'Избранное';

  @override
  String get headerCart => 'Корзина';

  @override
  String get headerLogin => 'Войти';

  @override
  String get headerProfile => 'Профиль';

  @override
  String get headerMenu => 'Меню';

  @override
  String get headerCall => 'Позвонить';

  @override
  String get headerPharmacies => 'Аптеки';

  @override
  String get headerPrescriptions => 'Мои рецепты';

  @override
  String get headerDelivery => 'Доставка';

  @override
  String get headerHelp => 'Помощь';

  @override
  String get headerDiscounts => 'Скидки';

  @override
  String get headerFreeDelivery => 'Бесплатная доставка';

  @override
  String get headerQuickLinks => 'Быстрые ссылки';

  @override
  String headerCartCount(Object count) {
    return 'В корзине товаров: $count';
  }

  @override
  String get searchProducts => 'Лекарства';

  @override
  String get searchCategories => 'Разделы';

  @override
  String get searchShowAll => 'Все результаты';

  @override
  String get searchNothing => 'Ничего не найдено';

  @override
  String get searchMinChars => 'Введите не менее 2 символов';

  @override
  String get branchChoose => 'Выберите филиал';

  @override
  String branchLabel(Object name) {
    return '$name';
  }

  @override
  String get branchAround => ', 24/7';

  @override
  String branchChangeAria(Object name) {
    return 'Сменить филиал. Сейчас: $name';
  }

  @override
  String get branchTitle => 'Где вы получите заказ?';

  @override
  String get branchPickup => 'Самовывоз';

  @override
  String get branchDelivery => 'Доставка';

  @override
  String get branchLocate => 'Определить местоположение';

  @override
  String get branchLocating => 'Определяем…';

  @override
  String get branchLocateDenied =>
      'Доступ к местоположению не разрешён. Выберите филиал из списка.';

  @override
  String get branchLocateUnavailable =>
      'Не удалось определить местоположение. Выберите филиал из списка.';

  @override
  String get branchSearchPlaceholder => 'Название филиала или адрес';

  @override
  String get branchSelect => 'Выбрать';

  @override
  String get branchEmpty => 'Такой филиал не найден';

  @override
  String get branchListLabel => 'Список филиалов';

  @override
  String get branchDeliveryHint =>
      'Отметьте адрес на карте или определите местоположение — доставим из ближайшего филиала.';

  @override
  String get branchDeliveryPin => 'Нажмите на карту, чтобы отметить адрес';

  @override
  String get branchInZone => 'Доставляем';

  @override
  String branchInZoneText(Object branch, Object km) {
    return 'Ближайший филиал: $branch · $km';
  }

  @override
  String branchDeliveryFee(Object fee, Object threshold) {
    return 'Доставка $fee, при заказе от $threshold — бесплатно';
  }

  @override
  String get branchOutOfZone => 'Адрес вне зоны доставки';

  @override
  String get branchOutOfZoneText =>
      'Выберите самовывоз или отметьте другой адрес.';

  @override
  String get branchToPickup => 'Перейти к самовывозу';

  @override
  String get branchChecking => 'Проверяем…';

  @override
  String branchSelectedDelivery(Object name) {
    return 'Доставка: $name';
  }

  @override
  String get branchOpen247 => '24/7';

  @override
  String get catalogMenuTitle => 'Каталог';

  @override
  String get catalogMenuAllSections => 'Все разделы';

  @override
  String get catalogMenuPromoTitle => 'Товары со сниженной ценой';

  @override
  String get catalogMenuPromoText => 'Скидки на избранные лекарства';

  @override
  String get catalogMenuPromoCta => 'Смотреть';

  @override
  String catalogMenuPhone24(Object phone) {
    return '$phone — ежедневно, круглосуточно';
  }

  @override
  String get catalogMenuOpen => 'Открыть меню каталога';

  @override
  String get cartAdded => 'Добавлено в корзину';

  @override
  String cartAddedShort(Object name) {
    return '$name — в корзине';
  }

  @override
  String get cartOpenCart => 'Открыть корзину';

  @override
  String get cartGoCart => 'В корзину';

  @override
  String get cartCheckout => 'Оформить';

  @override
  String cartInCart(Object count) {
    return 'В корзине товаров: $count';
  }

  @override
  String cartUntilFree(Object amount) {
    return 'Ещё $amount — и доставка бесплатно';
  }

  @override
  String get cartFreeReached => 'Доставка бесплатно';

  @override
  String get cartModePack => 'Упаковка';

  @override
  String get cartModeUnit => 'Блистер';

  @override
  String cartLineInfo(Object mode, Object price, Object qty) {
    return '$mode, $qty шт. — $price';
  }

  @override
  String get footerHours => 'Ежедневно, круглосуточно';

  @override
  String get footerCatalog => 'Каталог';

  @override
  String get footerHelp => 'Помощь';

  @override
  String get footerDocs => 'Документы';

  @override
  String get footerCompany => 'Компания';

  @override
  String get footerPharmacies => 'Аптеки';

  @override
  String get footerContacts => 'Контакты';

  @override
  String get footerLegal =>
      'Курьером доставляются только безрецептурные лекарства и другие товары. Рецептурные препараты выдаются в филиале по электронному рецепту. Цена одинакова во всех филиалах и не меняется после оформления заказа.';

  @override
  String footerCopyright(Object year) {
    return '© $year DarmonGo. Все права защищены.';
  }

  @override
  String get footerPayments => 'Способы оплаты';

  @override
  String get footerAppStore => 'App Store';

  @override
  String get footerGooglePlay => 'Google Play';

  @override
  String get footerAppsSoon => 'Мобильное приложение скоро';

  @override
  String get bottomNavHome => 'Главная';

  @override
  String get bottomNavCatalog => 'Каталог';

  @override
  String get bottomNavCart => 'Корзина';

  @override
  String get bottomNavFavorites => 'Избранное';

  @override
  String get bottomNavProfile => 'Профиль';

  @override
  String get bottomNavLabel => 'Главное меню';

  @override
  String get checkoutHeaderTitle => 'Оформление';

  @override
  String get checkoutHeaderSecure => 'Безопасное оформление';

  @override
  String checkoutHeaderHelp(Object phone) {
    return 'Помощь: $phone';
  }

  @override
  String get homeBenefitDeliveryTitle => 'Бесплатная доставка';

  @override
  String homeBenefitDeliveryText(Object fee, Object threshold) {
    return 'При заказе от $threshold, иначе $fee';
  }

  @override
  String get homeBenefitNearestTitle => 'Из ближайшего филиала';

  @override
  String get homeBenefitNearestText => 'Заказ соберёт ближайший к вам филиал';

  @override
  String homeBenefitBranchesTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count филиала',
      many: '$count филиалов',
      few: '$count филиала',
      one: '$count филиал',
    );
    return '$_temp0, 24/7';
  }

  @override
  String homeBenefitBranchesText(Object minutes) {
    return 'Готов к самовывозу через $minutes минут';
  }

  @override
  String get homeBenefitSplitTitle => 'Продаём упаковку частями';

  @override
  String get homeBenefitSplitText => 'Берите нужное количество блистерами';

  @override
  String get homeSeoTitle => 'DarmonGo — онлайн-аптека в Ташкенте';

  @override
  String get homeCatalogCta => 'Перейти в каталог';

  @override
  String get homeBannersAria => 'Акционные баннеры';

  @override
  String homeSlideOf(Object i, Object n) {
    return '$i из $n';
  }

  @override
  String get homeBannerCta => 'Подробнее';

  @override
  String get homePrevSlide => 'Предыдущий баннер';

  @override
  String get homeNextSlide => 'Следующий баннер';

  @override
  String get homePrevItems => 'Предыдущие товары';

  @override
  String get homeNextItems => 'Следующие товары';

  @override
  String get homeSpecial => 'Специальные подборки';

  @override
  String get homeAll => 'Все';

  @override
  String get homeSeeAll => 'Смотреть все';

  @override
  String get homeTabHits => 'Хиты';

  @override
  String get homeTabPriceDrops => 'Цена снижена';

  @override
  String get homeTabNew => 'Новинки';

  @override
  String get homeTabProductOfDay => 'Товар дня';

  @override
  String get homePromosAria => 'Акции';

  @override
  String get homeBrands => 'Популярные бренды';

  @override
  String get homeRecommends => 'DarmonGo рекомендует';

  @override
  String get homeLinkForms => 'Формы выпуска';

  @override
  String get homeLinkSubstances => 'Действующие вещества';

  @override
  String get homeLinkManufacturers => 'Производители';

  @override
  String get homeLinkBrands => 'Все бренды';

  @override
  String get homeAdvantages => 'Наши преимущества';

  @override
  String get homeAdvQuality => 'Гарантия качества';

  @override
  String get homeAdvLicense => 'Лицензированные аптеки';

  @override
  String get homeAdvDelivery => 'Условия доставки';

  @override
  String get homeAlphabet => 'Лекарства по алфавиту';

  @override
  String get homeSearchByForm => 'Поиск по форме выпуска';

  @override
  String get homeSeoText1 =>
      'DarmonGo — сеть аптек в Ташкенте. Найдите лекарства и медицинские товары, сравните цены и заберите заказ в ближайшей аптеке или оформите доставку до дома.';

  @override
  String homeSeoText2(int count, Object minutes, Object threshold) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count аптек работают',
      few: '$count аптеки работают',
      one: '$count аптека работает',
    );
    return '$_temp0 круглосуточно, заказ собирают за $minutes минут. Доставка бесплатна при заказе от $threshold. Цена одинакова во всех аптеках и не меняется после оформления заказа.';
  }

  @override
  String get homeSeoText2Short =>
      'Цена одинакова во всех аптеках и не меняется после оформления заказа.';

  @override
  String get infoPageGroupHelp => 'Помощь';

  @override
  String get infoPageGroupDocs => 'Документы';

  @override
  String get infoPageGroupCompany => 'Компания';

  @override
  String get infoPageContacts => 'Контакты';

  @override
  String infoPageUpdated(Object date) {
    return 'Дата обновления: $date';
  }

  @override
  String get infoPageToc => 'Содержание';

  @override
  String get infoPageSeller => 'Продавец';

  @override
  String get infoPageSellerName => 'Наименование';

  @override
  String get infoPageSellerTin => 'ИНН';

  @override
  String get infoPageSellerLicense => 'Лицензия';

  @override
  String get infoPageSellerAddress => 'Адрес';

  @override
  String get infoPagePrint => 'Распечатать';

  @override
  String infoPageDocPicker(Object title) {
    return 'Документ: $title';
  }

  @override
  String get infoPageNavLabel => 'Справочные страницы';

  @override
  String get infoPageEmpty => '—';

  @override
  String get infoPagePdf => 'Скачать PDF';

  @override
  String get contactsTitle => 'Контакты';

  @override
  String get contactsCallCenter => 'Контакт-центр';

  @override
  String get contactsCallCenterSub => 'Ежедневно, круглосуточно';

  @override
  String get contactsAllPharmacies => 'Адреса всех аптек';

  @override
  String get contactsMapLabel => 'Карта аптек DarmonGo';

  @override
  String get contactsFormTitle => 'Напишите нам';

  @override
  String get contactsFormSub => 'Жалоба, предложение или вопрос — мы ответим.';

  @override
  String get contactsName => 'Имя';

  @override
  String get contactsNamePh => 'Ваше имя';

  @override
  String get contactsPhone => 'Телефон';

  @override
  String get contactsTopic => 'Тема';

  @override
  String get contactsTopicPh => 'Заказ, качество лекарства, доставка…';

  @override
  String get contactsTopicOrder => 'Заказ';

  @override
  String get contactsTopicQuality => 'Качество лекарства';

  @override
  String get contactsTopicDelivery => 'Доставка';

  @override
  String get contactsTopicPartnership => 'Сотрудничество';

  @override
  String get contactsTopicOther => 'Другое';

  @override
  String get contactsOrderNumber => 'Номер заказа';

  @override
  String get contactsOrderNumberPh => 'Например, DG-240118 (необязательно)';

  @override
  String get contactsMessage => 'Сообщение';

  @override
  String get contactsMessagePh => 'Ваше сообщение';

  @override
  String get contactsConsent => 'Согласен(на) на обработку персональных данных';

  @override
  String get contactsSubmit => 'Отправить';

  @override
  String get contactsSending => 'Отправляем…';

  @override
  String get contactsSent => 'Обращение принято';

  @override
  String contactsSentText(Object id) {
    return 'Скоро ответим. Номер обращения: $id';
  }

  @override
  String get contactsSendAnother => 'Написать ещё';

  @override
  String get contactsErrName => 'Введите имя';

  @override
  String get contactsErrPhone => 'Введите номер полностью: +998 XX XXX-XX-XX';

  @override
  String get contactsErrTopic => 'Выберите тему';

  @override
  String get contactsErrMessage =>
      'Сообщение должно содержать не менее 5 символов';

  @override
  String get contactsErrConsent => 'Для продолжения нужно согласие';

  @override
  String get contactsErrGeneric => 'Не удалось отправить. Попробуйте ещё раз.';

  @override
  String get notFoundTitle => 'Страница не найдена';

  @override
  String get notFoundText => 'Ссылка устарела, или в адресе ошибка.';

  @override
  String get notFoundSearchPh => 'Найдите лекарство или вещество';

  @override
  String get notFoundHome => 'Главная';

  @override
  String get notFoundCatalog => 'Каталог';

  @override
  String get notFoundPopular => 'Часто ищут';

  @override
  String get productBadgeNew => 'Новинка';

  @override
  String get productBadgeHit => 'Хит';

  @override
  String get productFavorite => 'Добавить в избранное';

  @override
  String get productUnfavorite => 'Убрать из избранного';

  @override
  String get productRxInBranch => 'По рецепту, в аптеке';

  @override
  String get productOutOfStock => 'Нет в наличии';

  @override
  String get productInStock => 'В наличии';

  @override
  String productInBranch(Object place) {
    return 'Есть: $place';
  }

  @override
  String get productOtherBranches => 'Есть в других аптеках';

  @override
  String productPerUnit(Object price, Object unit) {
    return '$unit: $price';
  }

  @override
  String get productToCart => 'В корзину';

  @override
  String productAddAria(Object name) {
    return '$name — добавить в корзину';
  }

  @override
  String get productQuickBuy => 'Купить в 1 клик';

  @override
  String get filtersTitle => 'Фильтры';

  @override
  String get filtersAvailability => 'Наличие';

  @override
  String filtersInBranch(Object place) {
    return 'Есть в аптеке $place';
  }

  @override
  String get filtersInBranchAny => 'Есть в выбранной аптеке';

  @override
  String filtersInBranchShort(Object place) {
    return 'Есть: $place';
  }

  @override
  String get filtersDeliveryAllowed => 'Можно доставить';

  @override
  String get filtersRx => 'Рецепт';

  @override
  String get filtersOtc => 'Без рецепта';

  @override
  String get filtersRxOnly => 'По рецепту';

  @override
  String get filtersPartial => 'Продажа частями';

  @override
  String get filtersPartialLabel => 'Продаётся блистерами';

  @override
  String get filtersSymptom => 'Симптом';

  @override
  String get filtersForm => 'Форма выпуска';

  @override
  String get filtersPrice => 'Цена, сум';

  @override
  String get filtersBrand => 'Бренд';

  @override
  String get filtersCountry => 'Страна производителя';

  @override
  String get filtersPriceFrom => 'от';

  @override
  String get filtersPriceTo => 'до';

  @override
  String get filtersPriceFromAria => 'Минимальная цена';

  @override
  String get filtersPriceToAria => 'Максимальная цена';

  @override
  String filtersPriceFromChip(Object price) {
    return 'от $price';
  }

  @override
  String filtersPriceToChip(Object price) {
    return 'до $price';
  }

  @override
  String filtersShowMore(Object count) {
    return 'Показать ещё ($count)';
  }

  @override
  String get filtersShowLess => 'Свернуть';

  @override
  String get filtersClear => 'Сбросить фильтры';

  @override
  String get filtersClearShort => 'Сбросить';

  @override
  String filtersRemoveChip(Object label) {
    return 'Убрать фильтр: $label';
  }

  @override
  String listingProductsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count товаров',
      few: '$count товара',
      one: '$count товар',
    );
    return '$_temp0';
  }

  @override
  String listingResultsCount(Object count) {
    return 'Найдено товаров: $count';
  }

  @override
  String get listingSortLabel => 'Сортировка:';

  @override
  String get listingSortAria => 'Порядок сортировки';

  @override
  String get listingSortRelevance => 'Сначала подходящие';

  @override
  String get listingSortPopular => 'Сначала популярные';

  @override
  String get listingSortPriceAsc => 'Сначала дешёвые';

  @override
  String get listingSortPriceDesc => 'Сначала дорогие';

  @override
  String get listingSortNew => 'Сначала новые';

  @override
  String get listingSortName => 'По названию';

  @override
  String get listingSortShortRelevance => 'Подходящие';

  @override
  String get listingSortShortPopular => 'Популярные';

  @override
  String get listingSortShortPriceAsc => 'Дешёвые';

  @override
  String get listingSortShortPriceDesc => 'Дорогие';

  @override
  String get listingSortShortNew => 'Новые';

  @override
  String get listingSortShortName => 'По названию';

  @override
  String get listingViewAria => 'Вид';

  @override
  String get listingViewGrid => 'Плитка';

  @override
  String get listingViewList => 'Список';

  @override
  String get listingShow => 'Показать';

  @override
  String listingShowCount(Object count) {
    return 'Показать — $count';
  }

  @override
  String get listingEmptyTitle => 'Ничего не найдено';

  @override
  String get listingEmptyFiltered =>
      'Нет товаров с выбранными фильтрами. Измените или сбросьте фильтры.';

  @override
  String get listingEmptyText => 'В этом разделе пока нет товаров.';

  @override
  String get listingToCatalog => 'Перейти в каталог';

  @override
  String get listingPagination => 'Страницы';

  @override
  String listingLoadMore(Object count) {
    return 'Показать ещё $count';
  }

  @override
  String get listingLoading => 'Загрузка…';

  @override
  String get listingLoadMoreError =>
      'Не удалось загрузить. Попробуйте ещё раз.';

  @override
  String listingPageAria(Object n) {
    return 'Страница $n';
  }

  @override
  String get listingNextPage => 'Следующая страница';

  @override
  String get catalogTitle => 'Каталог';

  @override
  String get catalogDescription =>
      'Каталог DarmonGo: лекарства, витамины, мама и малыш, медицинские изделия и другие разделы.';

  @override
  String catalogSectionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count разделов',
      few: '$count раздела',
      one: '$count раздел',
    );
    return '$_temp0';
  }

  @override
  String catalogMoreSections(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count разделов',
      few: '$count раздела',
      one: '$count раздел',
    );
    return 'Ещё $_temp0';
  }

  @override
  String catalogProductsShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count товаров',
      few: '$count товара',
      one: '$count товар',
    );
    return '$_temp0';
  }

  @override
  String get catalogAllProducts => 'Все товары раздела';

  @override
  String catalogCategoryDescription(Object name) {
    return '$name — цены, наличие и доставка в онлайн-аптеке DarmonGo.';
  }

  @override
  String get catalogDiscountsTitle => 'Скидки';

  @override
  String get catalogDiscountsDescription =>
      'Лекарства и товары со сниженной ценой — DarmonGo.';

  @override
  String get catalogCollectionHits => 'Хиты';

  @override
  String get catalogCollectionNew => 'Новинки';

  @override
  String get catalogCollectionPartial => 'Продаются блистерами';

  @override
  String get directoryBrandsTitle => 'Бренды';

  @override
  String get directoryBrandsDescription =>
      'Бренды лекарств и товаров по алфавиту — DarmonGo.';

  @override
  String directoryBrandsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count брендов',
      few: '$count бренда',
      one: '$count бренд',
    );
    return '$_temp0';
  }

  @override
  String get directoryBrandSearchPh => 'Название бренда';

  @override
  String get directoryPopularBrands => 'Популярные бренды';

  @override
  String get directoryAllBrands => 'Все бренды';

  @override
  String directoryLetterNote(Object letter) {
    return 'буква «$letter»';
  }

  @override
  String directorySearchNote(Object q) {
    return 'по запросу «$q»';
  }

  @override
  String get directoryAlphabet => 'Алфавит';

  @override
  String directoryProductsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count товаров',
      few: '$count товара',
      one: '$count товар',
    );
    return '$_temp0';
  }

  @override
  String get directoryNothingFound => 'Ничего не найдено';

  @override
  String get directoryNothingFoundText =>
      'Проверьте написание или выберите другую букву.';

  @override
  String get directoryManufacturersTitle => 'Производители';

  @override
  String get directoryManufacturersDescription =>
      'Производители лекарств и страны — DarmonGo.';

  @override
  String directoryCountShort(Object count) {
    return '$count';
  }

  @override
  String get directoryManufacturerSearchPh => 'Название производителя';

  @override
  String get directoryCountries => 'Страны';

  @override
  String get directoryAllCountries => 'Все страны';

  @override
  String get directorySubstancesTitle => 'Действующие вещества';

  @override
  String directorySubstancesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count веществ',
      few: '$count вещества',
      one: '$count вещество',
    );
    return '$_temp0';
  }

  @override
  String get directorySubstanceSearchPh =>
      'Название вещества, например омепразол';

  @override
  String get directorySubstancesIntro =>
      'Лекарства с одинаковым действующим веществом — аналоги. Выберите вещество и сравните цены.';

  @override
  String get directoryFormsTitle => 'Формы выпуска';

  @override
  String get directoryFormsDescription =>
      'Таблетки, сиропы, спреи и другие формы выпуска — DarmonGo.';

  @override
  String directoryFormsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count форм',
      few: '$count формы',
      one: '$count форма',
    );
    return '$_temp0';
  }

  @override
  String directoryFormItemDescription(Object count, Object name) {
    return '$name: $count — онлайн-аптека DarmonGo.';
  }

  @override
  String directoryBrandsItemDescription(Object count, Object name) {
    return '$name: товаров — $count. Цены и наличие, DarmonGo.';
  }

  @override
  String directoryManufacturersItemDescription(Object count, Object name) {
    return 'Товары $name: $count. Цены и наличие, DarmonGo.';
  }

  @override
  String directorySubstancesItemDescription(Object count, Object name) {
    return 'Лекарства с веществом $name: $count. Сравните цены, DarmonGo.';
  }

  @override
  String directoryItemCardText(int count, Object forms, Object price) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count товаров',
      few: '$count товара',
      one: '$count товар',
    );
    return 'Формы: $forms. В DarmonGo — $_temp0, $price';
  }

  @override
  String directorySubstanceCard(Object name) {
    return 'Действующее вещество: $name';
  }

  @override
  String directorySubstanceCardText(int count, Object forms) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count препаратов',
      few: '$count препарата',
      one: '$count препарат',
    );
    return '$_temp0, от дешёвых к дорогим. Формы: $forms. Перед выбором проконсультируйтесь с врачом';
  }

  @override
  String get directoryAlphabetTitle => 'Лекарства по алфавиту';

  @override
  String directoryLetterTitle(Object letter) {
    return 'Лекарства на букву «$letter»';
  }

  @override
  String directoryLetterNoteLong(Object letter) {
    return 'Лекарства и товары на букву «$letter»';
  }

  @override
  String directoryNamesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count наименований',
      few: '$count наименования',
      one: '$count наименование',
    );
    return '$_temp0';
  }

  @override
  String directoryLetterEmpty(Object letter) {
    return 'Нет наименований на букву «$letter»';
  }

  @override
  String directoryMoreNames(Object count) {
    return 'Следующие $count';
  }

  @override
  String get directoryOthers => 'Другие';

  @override
  String get searchPageCrumb => 'Поиск';

  @override
  String searchPageTitle(Object q) {
    return 'По запросу «$q»';
  }

  @override
  String get searchPageTitleEmpty => 'Поиск';

  @override
  String searchPageResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count результатов',
      few: '$count результата',
      one: '$count результат',
    );
    return '$_temp0';
  }

  @override
  String get searchPageEnterQuery => 'Что ищем?';

  @override
  String get searchPageEnterQueryText =>
      'Введите название лекарства, действующего вещества или производителя — не менее 2 символов.';

  @override
  String get searchPageToCatalog => 'Перейти в каталог';

  @override
  String get searchPageTabsAria => 'Типы результатов';

  @override
  String get searchPageTabProducts => 'Лекарства';

  @override
  String get searchPageTabSubstances => 'Вещества';

  @override
  String get searchPageTabBrands => 'Бренды';

  @override
  String searchPageSubstanceCard(Object name) {
    return 'Действующее вещество: $name';
  }

  @override
  String searchPageSubstanceCardText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count препаратов содержат',
      few: '$count препарата содержат',
      one: '$count препарат содержит',
    );
    return '$_temp0 это вещество — сравните цены и выберите аналог';
  }

  @override
  String searchPageNothing(Object q) {
    return 'По запросу «$q» ничего не найдено';
  }

  @override
  String get searchPageNothingText =>
      'Проверьте написание или ищите по действующему веществу.';

  @override
  String pdpMetaDescription(Object name, Object price) {
    return '$name — $price. Самовывоз из аптек DarmonGo в Ташкенте или доставка на дом.';
  }

  @override
  String get pdpBuyAria => 'Покупка';

  @override
  String get pdpModeAria => 'Как покупаете';

  @override
  String get pdpPack => 'Упаковка';

  @override
  String pdpOne(Object unit) {
    return '1 $unit';
  }

  @override
  String get pdpOnePack => '1 упаковка';

  @override
  String pdpWholePack(Object price) {
    return 'Целая упаковка — $price';
  }

  @override
  String pdpPackHas(Object n, Object price, Object unit) {
    return 'В упаковке $n × $unit; 1 $unit — $price';
  }

  @override
  String get pdpQtyAria => 'Количество';

  @override
  String get pdpToCart => 'В корзину';

  @override
  String get pdpOutOfStock => 'Нет в наличии';

  @override
  String get pdpQuickBuy => 'Купить в 1 клик';

  @override
  String pdpInBranch(Object place) {
    return 'Есть в филиале $place';
  }

  @override
  String pdpNotInBranch(Object place) {
    return 'Нет в филиале $place';
  }

  @override
  String pdpStockSplit(Object packs, Object unit, Object units) {
    return '$packs уп. или $units × $unit';
  }

  @override
  String pdpStockPacks(Object packs) {
    return '$packs уп.';
  }

  @override
  String get pdpOtherBranches =>
      'Есть в других филиалах — заказ соберёт тот филиал';

  @override
  String get pdpNowhere => 'Пока нет ни в одном филиале';

  @override
  String get pdpPickupFree => 'Самовывоз — бесплатно';

  @override
  String pdpPickupReady(Object minutes) {
    return 'Сегодня, готово через $minutes мин';
  }

  @override
  String get pdpPickupOther => 'Из ближайшего филиала, где есть всё';

  @override
  String pdpDeliveryFee(Object fee) {
    return 'Доставка — $fee';
  }

  @override
  String pdpDeliveryFree(Object threshold) {
    return 'Бесплатно при заказе от $threshold';
  }

  @override
  String get pdpNoDelivery => 'Не доставляется';

  @override
  String get pdpNoDeliveryRx => 'Рецептурный препарат — только самовывоз';

  @override
  String get pdpNoDeliveryCold => 'Холодовая цепь — только самовывоз';

  @override
  String pdpBranchesMap(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count филиалах',
      one: '$count филиале',
    );
    return 'Есть в $_temp0 — смотреть на карте';
  }

  @override
  String get pdpFavorite => 'В избранное';

  @override
  String get pdpUnfavorite => 'В избранном';

  @override
  String pdpStickySub(Object mode, Object qty) {
    return '$mode, выбрано: $qty';
  }

  @override
  String get pdpBadgeRx => 'По рецепту';

  @override
  String get pdpBadgeOtc => 'Без рецепта';

  @override
  String pdpBadgeSplit(Object unit) {
    return 'Продаётся поштучно ($unit)';
  }

  @override
  String get pdpBadgeCold => 'Холодовая цепь';

  @override
  String get pdpFactInn => 'Действующее вещество';

  @override
  String get pdpFactMaker => 'Производитель';

  @override
  String get pdpFactBrand => 'Бренд';

  @override
  String get pdpFactForm => 'Форма выпуска';

  @override
  String get pdpFactPack => 'В упаковке';

  @override
  String pdpFactPackValue(Object n, Object unit) {
    return '$n × $unit';
  }

  @override
  String get pdpFactStorage => 'Условия хранения';

  @override
  String get pdpFactExpiry => 'Срок годности';

  @override
  String get pdpReadInstruction => 'Читать инструкцию полностью';

  @override
  String get pdpWarnContra =>
      'Есть противопоказания. Перед применением проконсультируйтесь со специалистом.';

  @override
  String get pdpWarnConsult =>
      'Перед применением проконсультируйтесь со специалистом.';

  @override
  String get pdpTabsAria => 'О товаре';

  @override
  String get pdpTabDescription => 'Описание';

  @override
  String get pdpTabInstruction => 'Инструкция';

  @override
  String get pdpTabAnalogs => 'Аналоги';

  @override
  String get pdpTabBranches => 'В филиалах';

  @override
  String get pdpToc => 'Содержание инструкции';

  @override
  String get pdpInsComposition => 'Состав';

  @override
  String get pdpInsIndications => 'Показания';

  @override
  String get pdpInsContraindications => 'Противопоказания';

  @override
  String get pdpInsDosage => 'Способ применения и дозы';

  @override
  String get pdpInsSideEffects => 'Побочные действия';

  @override
  String get pdpInsStorage => 'Условия хранения';

  @override
  String get pdpAnalogsTitle => 'Аналоги — то же действующее вещество';

  @override
  String get pdpAlsoTitle => 'Часто покупают вместе';

  @override
  String get quickBuyTitle => 'Купить в 1 клик';

  @override
  String get quickBuyQty => 'Количество';

  @override
  String get quickBuyPickup => 'Самовывоз';

  @override
  String quickBuyPickupValue(Object branch, Object minutes) {
    return 'DarmonGo $branch, готово через $minutes мин';
  }

  @override
  String get quickBuyChange => 'Изменить';

  @override
  String get quickBuyPhone => 'Телефон';

  @override
  String get quickBuyPayment => 'Оплата';

  @override
  String get quickBuyPayAtBranch => 'Оплата в филиале';

  @override
  String get quickBuyErx => 'Номер электронного рецепта';

  @override
  String get quickBuyErxPlaceholder => 'Например, 2611-0045-7781';

  @override
  String get quickBuyNotEnoughHere =>
      'В выбранном филиале недостаточно. Выберите другой филиал или уменьшите количество.';

  @override
  String quickBuySubmit(Object total) {
    return 'Заказать — $total';
  }

  @override
  String get quickBuySending => 'Отправляем…';

  @override
  String quickBuyNote(Object hours) {
    return 'Заказ хранится $hours ч. Цена после оформления не меняется.';
  }

  @override
  String get orderErrorsNetworkError =>
      'Связь прервалась. Попробуйте ещё раз — заказ не будет создан дважды.';

  @override
  String get orderErrorsRxDeliveryNotAllowed =>
      'В корзине рецептурный препарат — такой заказ можно только забрать в филиале.';

  @override
  String get orderErrorsInsufficientStock =>
      'Ни в одном филиале нет всех препаратов из корзины сразу.';

  @override
  String get orderErrorsDeliveryOutOfZone => 'Адрес вне зоны доставки.';

  @override
  String get orderErrorsColdChainPickupOnly =>
      'Препараты холодовой цепи курьером не доставляются.';

  @override
  String get orderErrorsPartialSaleNotAllowed =>
      'Этот препарат продаётся только целой упаковкой.';

  @override
  String get orderErrorsErxRequired =>
      'Введите номер электронного рецепта (не менее 4 символов).';

  @override
  String get orderErrorsPaymentMethodNotAllowed =>
      'При доставке — только онлайн-оплата: Payme, Click или карта.';

  @override
  String get orderErrorsValidationError => 'Проверьте данные.';

  @override
  String get orderErrorsUnauthorized => 'Войдите снова.';

  @override
  String get orderErrorsNotFound => 'Не найдено.';

  @override
  String get orderErrorsRateLimited =>
      'Слишком много попыток. Попробуйте чуть позже.';

  @override
  String get orderErrorsUnknown => 'Что-то пошло не так. Попробуйте ещё раз.';

  @override
  String branchStockMetaTitle(Object name) {
    return '$name — наличие в филиалах';
  }

  @override
  String get branchStockCrumb => 'Наличие в филиалах';

  @override
  String branchStockTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count филиалах',
      one: '$count филиале',
    );
    return 'Есть в $_temp0';
  }

  @override
  String branchStockPrices(Object pack, Object unit, Object unitPrice) {
    return 'Упаковка — $pack, $unit — $unitPrice';
  }

  @override
  String branchStockPackPrice(Object pack) {
    return 'Упаковка — $pack';
  }

  @override
  String get branchStockViewAria => 'Вид';

  @override
  String get branchStockList => 'Список';

  @override
  String get branchStockMap => 'Карта';

  @override
  String get branchStockSearch => 'Адрес или район';

  @override
  String get branchStockNearestFirst => 'Сначала ближайшие';

  @override
  String get branchStockNearest => 'Ближайший';

  @override
  String get branchStockOpen247 => 'Открыто, 24/7';

  @override
  String get branchStockOpen => 'Открыто';

  @override
  String branchStockStock(Object value) {
    return 'Остаток: $value';
  }

  @override
  String get branchStockPickHere => 'Забрать здесь';

  @override
  String branchStockMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count филиалов',
      few: '$count филиала',
      one: '$count филиал',
    );
    return 'Ещё $_temp0';
  }

  @override
  String get branchStockEmpty => 'Подходящих филиалов не найдено.';

  @override
  String get branchStockMapLabel => 'Карта филиалов';

  @override
  String get checkoutSummaryTitle => 'Ваш заказ';

  @override
  String checkoutUntilFree(Object amount) {
    return 'Добавьте товаров ещё на $amount — доставка станет бесплатной';
  }

  @override
  String get checkoutTotal => 'Итого';

  @override
  String get checkoutSending => 'Отправляем…';

  @override
  String get checkoutStepCart => 'Корзина';

  @override
  String get checkoutStepMethod => 'Способ получения';

  @override
  String get checkoutStepPay => 'Оплата';

  @override
  String get checkoutStepDone => 'Готово';

  @override
  String get checkoutStepsAria => 'Шаги оформления';

  @override
  String checkoutStepOf(Object label, Object n) {
    return 'Шаг $n: $label';
  }

  @override
  String checkoutStepsTotal(Object count) {
    return 'из $count';
  }

  @override
  String get checkoutPickup => 'Самовывоз';

  @override
  String get checkoutDelivery => 'Доставка';

  @override
  String get checkoutFree => 'Бесплатно';

  @override
  String get checkoutMethodAria => 'Способ получения заказа';

  @override
  String get checkoutRetry => 'Повторить';

  @override
  String get checkoutFooterLegal =>
      'Публичная оферта и политика конфиденциальности';

  @override
  String get checkoutMetaMethod => 'Оформление заказа';

  @override
  String get checkoutMethodTitle => 'Как получите заказ?';

  @override
  String checkoutRxPickupNote(Object names) {
    return 'В корзине рецептурный препарат ($names). Курьер его не доставит — заберите заказ в филиале и покажите электронный рецепт.';
  }

  @override
  String get checkoutChooseBranchTitle => 'Выберите филиал';

  @override
  String get checkoutOnlyFull => 'Можно выбрать только филиал, где есть всё';

  @override
  String get checkoutMapBranches => 'Карта филиалов';

  @override
  String get checkoutBranchSearch => 'Название или адрес филиала';

  @override
  String get checkoutChooseBranch => 'Выберите филиал.';

  @override
  String get checkoutNoBranches => 'Филиал не найден.';

  @override
  String get checkoutNearest => 'Ближайший';

  @override
  String get checkoutOpen247 => 'Открыто, 24/7';

  @override
  String get checkoutOpen => 'Открыто';

  @override
  String checkoutMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count товаров',
      one: '$count товара',
    );
    return 'Нет $_temp0';
  }

  @override
  String checkoutReadyIn(Object minutes) {
    return 'Готово через $minutes мин';
  }

  @override
  String checkoutMoreBranches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count филиалов',
      few: '$count филиала',
      one: '$count филиал',
    );
    return 'Ещё $_temp0';
  }

  @override
  String checkoutHoldHours(Object hours) {
    return 'Заказ хранится $hours ч';
  }

  @override
  String get checkoutAddressTitle => 'Адрес доставки';

  @override
  String get checkoutSavedAddresses => 'Сохранённые адреса';

  @override
  String get checkoutAddressPlaceholder => 'Район, улица, дом';

  @override
  String get checkoutMapAddress => 'Карта адреса';

  @override
  String get checkoutPinLabel => 'Адрес';

  @override
  String get checkoutPinMove => 'Нажмите на карту, чтобы уточнить место';

  @override
  String get checkoutPinSet => 'Отметьте адрес на карте';

  @override
  String get checkoutMyLocation => 'Определить моё местоположение';

  @override
  String get checkoutLocating => 'Определяем…';

  @override
  String get checkoutLocateDenied =>
      'Доступ к геолокации запрещён — отметьте на карте.';

  @override
  String get checkoutLocateUnavailable =>
      'Не удалось определить — отметьте на карте.';

  @override
  String get checkoutPinRequired => 'Отметьте адрес на карте.';

  @override
  String get checkoutAddressRequired => 'Введите адрес.';

  @override
  String get checkoutApartment => 'Квартира или офис';

  @override
  String get checkoutApartmentPh => 'Например, 45';

  @override
  String get checkoutEntrance => 'Подъезд';

  @override
  String get checkoutFloor => 'Этаж';

  @override
  String get checkoutIntercom => 'Код домофона';

  @override
  String get checkoutComment => 'Комментарий';

  @override
  String get checkoutCommentPh =>
      'Комментарий для курьера: например, не звонить, написать';

  @override
  String checkoutCollectsKm(Object km, Object place) {
    return 'Заказ соберёт филиал $place — $km';
  }

  @override
  String checkoutEta(Object minutes) {
    return 'Примерное время: $minutes мин';
  }

  @override
  String checkoutFeeLine(Object fee, Object threshold) {
    return 'Доставка: $fee, от $threshold — бесплатно';
  }

  @override
  String get checkoutOutOfZoneTitle => 'Пока не доставляем по этому адресу';

  @override
  String get checkoutOutOfZoneText =>
      'Адрес вне зоны доставки. Заказ можно забрать в ближайшем филиале.';

  @override
  String get checkoutToPickup => 'Перейти к самовывозу';

  @override
  String get checkoutOtherAddress => 'Другой адрес';

  @override
  String get checkoutBackToCart => 'Вернуться в корзину';

  @override
  String get checkoutRecipient => 'Получатель';

  @override
  String get checkoutName => 'Имя';

  @override
  String get checkoutPhone => 'Телефон';

  @override
  String get checkoutOtherRecipient => 'Заказ получит другой человек';

  @override
  String get checkoutNameRequired => 'Введите имя.';

  @override
  String get checkoutPhoneInvalid => 'Введите номер полностью.';

  @override
  String get checkoutToPayment => 'Перейти к оплате';

  @override
  String get checkoutRxNote =>
      'Рецептурный препарат фармацевт проверит в филиале по электронному рецепту.';

  @override
  String checkoutPickupNote(Object hours) {
    return 'Заказ хранится $hours ч. Цена после оформления не меняется.';
  }

  @override
  String get checkoutDeliveryNote =>
      'Доставка — только с онлайн-оплатой: Payme, Click или карта. Код для курьера выдаётся после заказа.';

  @override
  String get cartPageTitle => 'Корзина';

  @override
  String get cartPageForYou => 'Для вас';

  @override
  String get cartPagePack => 'Упаковка';

  @override
  String get cartPageRxBadge => 'Rx — только в филиале';

  @override
  String get cartPageRxNeeded => 'Понадобится электронный рецепт';

  @override
  String cartPageInPlace(Object place) {
    return 'Есть: $place';
  }

  @override
  String cartPageNotEnoughPlace(Object place) {
    return '$place: недостаточно — соберёт другой филиал';
  }

  @override
  String cartPagePerUnit(Object price, Object unit) {
    return '$price / $unit';
  }

  @override
  String cartPageQtyAria(Object name) {
    return '$name — количество';
  }

  @override
  String cartPageSelectAria(Object name) {
    return '$name — включить в заказ';
  }

  @override
  String cartPageRemoveAria(Object name) {
    return '$name — удалить из корзины';
  }

  @override
  String get cartPageSelectAll => 'Выбрать все';

  @override
  String get cartPageRemoveSelected => 'Удалить выбранные';

  @override
  String cartPageGoods(Object count) {
    return 'Товары, $count шт.';
  }

  @override
  String get cartPageToCheckout => 'Перейти к оформлению';

  @override
  String get cartPageCheckoutShort => 'Оформить';

  @override
  String get cartPagePriceFixed => 'После оформления цена не меняется.';

  @override
  String get cartPageFeeEstimated =>
      'Стоимость доставки уточнится после выбора адреса.';

  @override
  String cartPageCollects(Object place) {
    return 'Заказ соберёт филиал $place — есть все товары';
  }

  @override
  String cartPageCollectsFallback(Object place) {
    return 'В выбранном филиале есть не всё — заказ соберёт филиал $place';
  }

  @override
  String get cartPageRxTitle =>
      'Рецептурные препараты курьером не доставляются';

  @override
  String cartPageRxText(Object names) {
    return 'В корзине рецептурный препарат ($names). Заказ можно забрать в филиале по электронному рецепту.';
  }

  @override
  String cartPageColdTitle(Object name) {
    return '$name — только самовывоз';
  }

  @override
  String get cartPageSomeItem => 'Товар';

  @override
  String get cartPageChoosePickup => 'Выбрать самовывоз';

  @override
  String cartPageShortTitle(Object name) {
    return '$name: недостаточно';
  }

  @override
  String get cartPageShortText =>
      'Ни в одном филиале нет всех препаратов сразу. Замените препарат аналогом или удалите из корзины.';

  @override
  String get cartPageRemoveFromCart => 'Удалить из корзины';

  @override
  String get cartPageAnalogsHere => 'Аналоги:';

  @override
  String get cartPageReplace => 'Заменить';

  @override
  String get cartPageEmptyTitle => 'Корзина пуста';

  @override
  String get cartPageEmptyText =>
      'Выберите препараты в каталоге — заказ соберёт ближайший филиал.';

  @override
  String get cartPageToCatalog => 'Перейти в каталог';

  @override
  String cartPageStickyDelivery(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count товаров',
      few: '$count товара',
      one: '$count товар',
    );
    return '$_temp0, с доставкой';
  }

  @override
  String cartPageStickyPickup(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count товаров',
      few: '$count товара',
      one: '$count товар',
    );
    return '$_temp0, самовывоз';
  }

  @override
  String get loginMetaTitle => 'Вход';

  @override
  String get loginBrandTitle => 'Лекарства до двери';

  @override
  String get loginBrandText =>
      'Быстро и надёжно доставим из ближайшего филиала.';

  @override
  String get loginPerk1 => 'Заказ соберёт ближайший филиал';

  @override
  String get loginPerk2 => 'Статус — на карте';

  @override
  String get loginPerk3 => 'Рецепты и чеки в одном месте';

  @override
  String get loginTitle => 'Вход или регистрация';

  @override
  String get loginSubtitle => 'Отправим код по SMS на ваш номер.';

  @override
  String get loginPhone => 'Номер телефона';

  @override
  String get loginTerms =>
      'Согласен с <offer>публичной офертой</offer> и условиями обработки персональных данных';

  @override
  String get loginGetCode => 'Получить код';

  @override
  String get loginAutoRegister =>
      'Если номер новый, аккаунт создастся автоматически — отдельная регистрация не нужна.';

  @override
  String get loginBack => 'Назад';

  @override
  String get loginCodeTitle => 'Введите код из SMS';

  @override
  String loginCodeSent(Object phone) {
    return 'На номер $phone отправлен 4-значный код.';
  }

  @override
  String get loginChangePhone => 'Изменить номер';

  @override
  String get loginCodeLegend => 'Код из SMS';

  @override
  String loginDigit(Object n) {
    return 'Цифра $n';
  }

  @override
  String loginResendIn(Object time) {
    return 'Отправить код повторно — $time';
  }

  @override
  String get loginResend => 'Отправить код повторно';

  @override
  String get loginConfirm => 'Подтвердить';

  @override
  String get loginNoCode => 'Не пришёл код? Проверьте номер.';

  @override
  String get loginCodeIncomplete => 'Введите 4-значный код.';

  @override
  String get loginCodeWrong => 'Неверный код. Проверьте или запросите новый.';

  @override
  String get loginPhoneInvalid => 'Введите номер полностью: 90 123-45-67.';

  @override
  String get loginTermsRequired => 'Чтобы продолжить, примите условия.';

  @override
  String get loginRateLimited => 'Слишком много попыток. Попробуйте позже.';

  @override
  String get loginNetworkError => 'Связь прервалась. Попробуйте ещё раз.';

  @override
  String get loginProfileTitle => 'Давайте познакомимся';

  @override
  String get loginProfileText => 'Имя нужно для заказа и курьера.';

  @override
  String get loginName => 'Имя';

  @override
  String get loginNamePlaceholder => 'Ваше имя';

  @override
  String get loginNameRequired => 'Введите имя.';

  @override
  String get loginLangLabel => 'Язык приложения и сообщений';

  @override
  String get loginMarketing =>
      'Согласен получать SMS об акциях и новостях (необязательно)';

  @override
  String get loginContinue => 'Продолжить';

  @override
  String get paymentTitle => 'Оплата и подтверждение';

  @override
  String get paymentMethodTitle => 'Способ оплаты';

  @override
  String get paymentMPayme => 'Payme';

  @override
  String get paymentMClick => 'Click';

  @override
  String get paymentMCard => 'Карта Uzcard или Humo';

  @override
  String get paymentMCash => 'Наличные';

  @override
  String get paymentSPayme => 'Быстрая оплата через приложение';

  @override
  String get paymentSClick => 'Быстрая оплата через приложение';

  @override
  String get paymentSCard => 'Данные карты вводятся на защищённой странице';

  @override
  String get paymentSCash => 'Оплата в филиале';

  @override
  String get paymentCashNote =>
      'Наличные принимаются только при самовывозе. При доставке курьером — только онлайн-оплата.';

  @override
  String get paymentDemoNote =>
      'Демо: онлайн-оплата имитируется — заказ сразу становится «оплаченным».';

  @override
  String get paymentErxTitle => 'Электронный рецепт';

  @override
  String paymentErxText(Object names) {
    return '$names отпускается по рецепту. Введите номер рецепта из системы DMED — фармацевт проверит его в филиале.';
  }

  @override
  String get paymentErxPlaceholder => 'Номер рецепта, например 2611-0045-7781';

  @override
  String get paymentReview => 'Проверьте заказ';

  @override
  String get paymentMethodRow => 'Способ получения';

  @override
  String paymentPickupLine(Object branch, Object minutes) {
    return 'Самовывоз — DarmonGo $branch, готово через $minutes мин';
  }

  @override
  String paymentDeliveryLine(Object address, Object minutes) {
    return 'Доставка — $address, примерно $minutes мин';
  }

  @override
  String get paymentChange => 'Изменить';

  @override
  String paymentLineInfo(Object mode, Object qty) {
    return '$mode, $qty шт.';
  }

  @override
  String get paymentAgree =>
      'Согласен с <link>публичной офертой</link> и политикой конфиденциальности';

  @override
  String get paymentPaymentRow => 'Оплата';

  @override
  String get paymentConfirm => 'Подтвердить заказ';

  @override
  String paymentTtlNote(Object minutes) {
    return 'Если оплата не завершится за $minutes мин, бронь препаратов снимается.';
  }

  @override
  String get paymentGoneTitle => 'Препарат закончился, пока вы оформляли заказ';

  @override
  String get paymentGoneText =>
      'Обновите корзину — цена и наличие пересчитаются.';

  @override
  String get paymentRefreshCart => 'Обновить корзину';

  @override
  String get paymentNetTitle => 'Связь прервалась';

  @override
  String get paymentNetText =>
      'Проверьте интернет. Заказ не будет создан дважды.';

  @override
  String get orderStatusAwaitingPayment => 'Ожидает оплаты';

  @override
  String get orderStatusConfirmed => 'Принят';

  @override
  String get orderStatusPicking => 'Собирается';

  @override
  String get orderStatusReady => 'Готов';

  @override
  String get orderStatusInTransit => 'В пути';

  @override
  String get orderStatusDelivered => 'Доставлен';

  @override
  String get orderStatusCancelled => 'Отменён';

  @override
  String get orderStatusFailed => 'Не выполнен';

  @override
  String get orderStatusReturned => 'Возвращён';

  @override
  String get orderStepAccepted => 'Принят';

  @override
  String get orderStepPicking => 'Собирается';

  @override
  String get orderStepReady => 'Готов';

  @override
  String get orderStepTransit => 'В пути';

  @override
  String get orderStepDelivered => 'Доставлен';

  @override
  String get orderStepHanded => 'Выдан';

  @override
  String orderApprox(Object time) {
    return '≈ $time';
  }

  @override
  String get orderDetails => 'Детали заказа';

  @override
  String get orderAddress => 'Адрес';

  @override
  String get orderBranch => 'Филиал';

  @override
  String orderApartment(Object n) {
    return 'кв. $n';
  }

  @override
  String get orderPayment => 'Оплата';

  @override
  String orderPaid(Object method) {
    return 'Оплачено — $method';
  }

  @override
  String orderUnpaid(Object method) {
    return 'Не оплачено — $method';
  }

  @override
  String orderRefunded(Object method) {
    return 'Деньги возвращены — $method';
  }

  @override
  String get orderPayAtBranch => 'Оплата в филиале — наличные';

  @override
  String get orderPmPayme => 'Payme';

  @override
  String get orderPmClick => 'Click';

  @override
  String get orderPmCard => 'Карта';

  @override
  String get orderPmCash => 'Наличные';

  @override
  String get orderDeliveryFee => 'Доставка';

  @override
  String get orderFree => 'Бесплатно';

  @override
  String get orderTotal => 'Итого';

  @override
  String get orderAcceptedTitle => 'Заказ принят';

  @override
  String orderAcceptedText(Object number) {
    return '№ $number. Сообщим по SMS.';
  }

  @override
  String orderPickupAt(Object branch) {
    return 'Самовывоз: DarmonGo $branch';
  }

  @override
  String get orderDeliveryTo => 'Адрес доставки';

  @override
  String orderReadyAt(Object time) {
    return 'Будет готов примерно к $time';
  }

  @override
  String orderArriveAt(Object time) {
    return 'Доставим примерно к $time';
  }

  @override
  String orderHold(Object hours) {
    return 'Заказ хранится $hours ч';
  }

  @override
  String orderCollectsFrom(Object branch) {
    return 'Заказ соберёт филиал $branch';
  }

  @override
  String get orderPickupCode => 'Код получения — назовите в филиале';

  @override
  String get orderHandoverCode => 'Код для курьера — назовите курьеру';

  @override
  String get orderRxReminder =>
      'Рецептурный препарат: в филиале проверят электронный рецепт.';

  @override
  String get orderMapLabel => 'Карта заказа';

  @override
  String get orderHome => 'Дом';

  @override
  String get orderTrack => 'Отследить заказ';

  @override
  String get orderContinue => 'Продолжить покупки';

  @override
  String get orderThanks => 'Спасибо! Будьте здоровы!';

  @override
  String get orderAppTitle => 'Следите за статусом в приложении';

  @override
  String get orderAppSoon =>
      'Приложение скоро — пока статус по SMS и на этой странице';

  @override
  String get orderTrackTitle => 'Отслеживание заказа';

  @override
  String get orderCrumbProfile => 'Профиль';

  @override
  String get orderCrumbOrders => 'Мои заказы';

  @override
  String orderOrderNo(Object number) {
    return 'Заказ № $number';
  }

  @override
  String get orderHeadCancelled => 'Заказ отменён';

  @override
  String get orderHeadDelivered => 'Заказ доставлен';

  @override
  String get orderHeadHanded => 'Заказ выдан';

  @override
  String get orderHeadAwaiting => 'Ожидаем оплату';

  @override
  String orderHeadMinutes(Object minutes) {
    return 'Приедет примерно через $minutes мин';
  }

  @override
  String get orderHeadReadyCourier => 'Заказ готов — курьер забирает';

  @override
  String get orderHeadReadyPickup => 'Заказ готов — заберите в филиале';

  @override
  String orderHeadArrive(Object time) {
    return 'Приедет примерно к $time';
  }

  @override
  String orderHeadReadyAt(Object time) {
    return 'Будет готов примерно к $time';
  }

  @override
  String orderHoldUntil(Object time) {
    return 'Хранится до $time';
  }

  @override
  String get orderYandexRoute => 'Маршрут в Яндексе';

  @override
  String get orderPinBranch => 'Филиал';

  @override
  String get orderPinCourier => 'Курьер';

  @override
  String get orderMapLive => 'Местоположение курьера обновляется на карте';

  @override
  String orderCourier(Object name) {
    return 'Курьер: $name';
  }

  @override
  String get orderCourierSub => 'Курьер DarmonGo';

  @override
  String get orderTellCourier => 'Назовите курьеру:';

  @override
  String get orderTellBranch => 'Назовите в филиале:';

  @override
  String get orderNoCodeNoOrder => 'Без кода заказ не выдаётся';

  @override
  String get orderHelp => 'Нужна помощь? Поддержка';

  @override
  String get orderStatusReadyPickup => 'Готов к выдаче';

  @override
  String get orderStatusDeliveredPickup => 'Выдан';

  @override
  String get cancelButton => 'Отменить заказ';

  @override
  String get cancelTitle => 'Отменить заказ?';

  @override
  String cancelText(Object number) {
    return '№ $number. Забронированные препараты вернутся в филиал.';
  }

  @override
  String cancelTextPaid(Object number) {
    return '№ $number. Забронированные препараты вернутся в филиал. Оплаченная онлайн сумма вернётся на карту.';
  }

  @override
  String get cancelYes => 'Да, отменить';

  @override
  String get cancelNo => 'Назад';

  @override
  String get cancelLateTitle => 'Заказ уже нельзя отменить';

  @override
  String get cancelLateText =>
      'Филиал уже начал сборку. Если есть вопросы, напишите в поддержку.';

  @override
  String get cancelHelp => 'Помощь';

  @override
  String get cancelNetTitle => 'Связь прервалась';

  @override
  String get cancelFailTitle => 'Не удалось отменить. Попробуйте ещё раз.';

  @override
  String get cancelRetry => 'Повторить';

  @override
  String get accountProfile => 'Профиль';

  @override
  String get accountOrders => 'Мои заказы';

  @override
  String get accountAddresses => 'Мои адреса';

  @override
  String get accountFavorites => 'Избранное';

  @override
  String get accountPrescriptions => 'Мои рецепты';

  @override
  String get accountReceipts => 'Электронные чеки';

  @override
  String get accountNotifications => 'Уведомления';

  @override
  String get accountSettings => 'Настройки';

  @override
  String get accountMenu => 'Меню кабинета';

  @override
  String get accountNoName => 'Имя не указано';

  @override
  String get accountLogout => 'Выйти';

  @override
  String get accountLogoutFull => 'Выйти из аккаунта';

  @override
  String accountToday(Object time) {
    return 'Сегодня, $time';
  }

  @override
  String accountYesterday(Object time) {
    return 'Вчера, $time';
  }

  @override
  String accountCardDelivery(Object address) {
    return 'Доставка — $address';
  }

  @override
  String accountCardPickup(Object branch) {
    return 'Самовывоз — DarmonGo $branch';
  }

  @override
  String accountCardPickupCode(Object branch, Object code) {
    return 'Самовывоз — DarmonGo $branch, код $code';
  }

  @override
  String get accountTotal => 'Итого';

  @override
  String get accountTrack => 'Отследить';

  @override
  String get accountReorder => 'Повторить заказ';

  @override
  String get accountReceipt => 'Чек';

  @override
  String get accountDetails => 'Подробнее';

  @override
  String get accountReorderFailed =>
      'Не удалось добавить в корзину. Попробуйте ещё раз.';

  @override
  String get accountNameRequired => 'Введите имя (1–60 символов)';

  @override
  String get accountSaved => 'Сохранено';

  @override
  String get accountSaveFailed => 'Не удалось сохранить. Попробуйте ещё раз.';

  @override
  String get accountEditProfile => 'Редактировать данные';

  @override
  String get accountPersonal => 'Личные данные';

  @override
  String get accountName => 'Имя';

  @override
  String get accountPhone => 'Телефон';

  @override
  String get accountPhoneHint =>
      'Чтобы сменить номер, обратитесь в службу поддержки';

  @override
  String get accountLang => 'Язык';

  @override
  String get accountSave => 'Сохранить';

  @override
  String get accountActiveOrders => 'Активные заказы';

  @override
  String get accountAll => 'Все';

  @override
  String get accountNoActive => 'Сейчас нет активных заказов.';

  @override
  String get accountToCatalog => 'Перейти в каталог';

  @override
  String get accountOrderTabs => 'Группы заказов';

  @override
  String get accountTabActive => 'Активные';

  @override
  String get accountTabCompleted => 'Завершённые';

  @override
  String get accountTabCancelled => 'Отменённые';

  @override
  String get accountEmptyActive => 'Нет активных заказов';

  @override
  String get accountEmptyCompleted => 'Нет завершённых заказов';

  @override
  String get accountEmptyCancelled => 'Нет отменённых заказов';

  @override
  String get accountEmptyActiveText =>
      'Выберите лекарства в каталоге — заберите в аптеке или закажите доставку.';

  @override
  String get accountPrev => 'Назад';

  @override
  String get accountNext => 'Далее';

  @override
  String accountEntrance(Object n) {
    return 'подъезд $n';
  }

  @override
  String accountFloor(Object n) {
    return 'этаж $n';
  }

  @override
  String accountApartmentN(Object n) {
    return 'кв. $n';
  }

  @override
  String accountIntercomN(Object n) {
    return 'домофон $n';
  }

  @override
  String get accountCancelHint =>
      'Заказ можно отменить, пока аптека не начала его собирать.';

  @override
  String accountDeliveryTo(Object address) {
    return 'Доставка: $address';
  }

  @override
  String accountCourierFrom(Object branch) {
    return 'Курьер привезёт из аптеки DarmonGo $branch';
  }

  @override
  String get accountOpen247 => 'Открыто, 24/7';

  @override
  String accountHandoverLine(Object code) {
    return 'Код для курьера: $code';
  }

  @override
  String accountPickupLineUntil(Object code, Object time) {
    return 'Код получения: $code — заказ хранится до $time';
  }

  @override
  String accountPickupLine(Object code, Object hours) {
    return 'Код получения: $code — заказ хранится $hours часа';
  }

  @override
  String get accountItems => 'Товары в заказе';

  @override
  String accountLineMeta(Object mode, Object qty) {
    return '$mode, $qty шт.';
  }

  @override
  String get accountPayment => 'Оплата';

  @override
  String accountGoods(Object count) {
    return 'Товары, $count шт.';
  }

  @override
  String get accountPickup => 'Самовывоз';

  @override
  String get accountMethod => 'Способ';

  @override
  String get accountHelp => 'Помощь';

  @override
  String get accountReceiptsLink => 'Электронные чеки';

  @override
  String get accountReceiptLater =>
      'Электронный чек появится здесь после выдачи заказа.';

  @override
  String get accountLabelHome => 'Дом';

  @override
  String get accountLabelWork => 'Работа';

  @override
  String get accountLabelOther => 'Другое';

  @override
  String get accountDefault => 'Основной';

  @override
  String get accountOutOfZone => 'Вне зоны доставки';

  @override
  String get accountEdit => 'Изменить';

  @override
  String get accountDelete => 'Удалить';

  @override
  String get accountDeleteTitle => 'Удалить адрес?';

  @override
  String get accountDeleteYes => 'Да, удалить';

  @override
  String get accountBack => 'Назад';

  @override
  String get accountLocating => 'Определяем местоположение…';

  @override
  String get accountLocateDenied =>
      'Доступ к геолокации запрещён. Отметьте точку на карте.';

  @override
  String get accountLocateUnavailable =>
      'Не удалось определить местоположение. Отметьте точку на карте.';

  @override
  String get accountAddressRequired => 'Введите адрес';

  @override
  String get accountPinRequired => 'Отметьте точное место на карте';

  @override
  String get accountLimitReached => 'Можно сохранить не более 10 адресов';

  @override
  String get accountAddressLabel => 'Адрес';

  @override
  String get accountAddressPlaceholder => 'Район, улица, дом';

  @override
  String get accountHere => 'Здесь';

  @override
  String get accountMapLabel => 'Отметить адрес на карте';

  @override
  String get accountMyLocation => 'Моё местоположение';

  @override
  String get accountPinMove => 'Нажмите на карту, чтобы уточнить место';

  @override
  String get accountPinSet => 'Нажмите на карте точку, где находится ваш дом';

  @override
  String accountInZone(Object branch, Object km) {
    return 'Адрес в зоне доставки. Ближайшая аптека — $branch, $km';
  }

  @override
  String get accountNotInZone =>
      'Адрес вне зоны доставки. Его можно сохранить, а заказ — забрать в аптеке.';

  @override
  String get accountAddressName => 'Название адреса';

  @override
  String get accountApartment => 'Квартира или офис';

  @override
  String get accountEntranceL => 'Подъезд';

  @override
  String get accountFloorL => 'Этаж';

  @override
  String get accountIntercom => 'Код домофона';

  @override
  String get accountMakeDefault => 'Сделать основным';

  @override
  String get accountSaveAddress => 'Сохранить адрес';

  @override
  String get accountAddAddress => 'Добавить адрес';

  @override
  String accountAddressCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count адресов',
      few: '$count адреса',
      one: '$count адрес',
    );
    return '$_temp0';
  }

  @override
  String get accountNoAddresses => 'Нет сохранённых адресов';

  @override
  String get accountNoAddressesText =>
      'Сохраните адрес — при следующем заказе не придётся вводить его заново.';

  @override
  String get accountNewAddress => 'Новый адрес';

  @override
  String get accountEditAddress => 'Изменить адрес';

  @override
  String get accountAddAllToCart => 'Всё в корзину';

  @override
  String accountAddedToCart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count товаров добавлено',
      few: '$count товара добавлено',
      one: '$count товар добавлен',
    );
    return '$_temp0 в корзину.';
  }

  @override
  String get accountToCart => 'Перейти в корзину';

  @override
  String get accountRxToCart => 'Добавить в корзину';

  @override
  String get accountRxWhere => 'Где есть в наличии';

  @override
  String accountProductCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count товаров',
      few: '$count товара',
      one: '$count товар',
    );
    return '$_temp0';
  }

  @override
  String get accountNoFavorites => 'В избранном пока пусто';

  @override
  String get accountNoFavoritesText =>
      'Нажмите на сердечко в карточке товара — он сохранится здесь.';

  @override
  String accountRxActive(Object date) {
    return 'Действует до $date';
  }

  @override
  String get accountRxUsed => 'Использован';

  @override
  String accountRxExpired(Object date) {
    return 'Истёк — $date';
  }

  @override
  String accountRxCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count действующих рецептов',
      few: '$count действующих рецепта',
      one: '$count действующий рецепт',
    );
    return '$_temp0';
  }

  @override
  String get accountRxInfo =>
      'Электронные рецепты загружаются из системы DMED по номеру телефона. Рецептурные препараты выдаются только в аптеке.';

  @override
  String get accountNoRx => 'Электронных рецептов нет';

  @override
  String get accountNoRxText => 'Когда врач выпишет рецепт, он появится здесь.';

  @override
  String accountRxNo(Object number) {
    return 'Рецепт № $number';
  }

  @override
  String accountRxMeta(Object date, Object doctor) {
    return '$date. Врач: $doctor';
  }

  @override
  String accountPacks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count упаковок',
      few: '$count упаковки',
      one: '$count упаковка',
    );
    return '$_temp0';
  }

  @override
  String get accountOpenReceipt => 'Открыть чек';

  @override
  String get accountReceiptSoon => 'Скоро';

  @override
  String accountReceiptCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count чеков',
      few: '$count чека',
      one: '$count чек',
    );
    return '$_temp0';
  }

  @override
  String get accountNoReceipts => 'Чеков пока нет';

  @override
  String get accountNoReceiptsText => 'Чек появится здесь после выдачи заказа.';

  @override
  String get accountColDate => 'Дата';

  @override
  String get accountColOrder => 'Заказ';

  @override
  String get accountColBranch => 'Аптека';

  @override
  String get accountColSum => 'Сумма';

  @override
  String get accountReceiptPendingNote =>
      'Ссылка на фискальный чек появится после подключения кассовой программы.';

  @override
  String get accountReceiptNote =>
      'Чек открывается на странице фискального чека налоговой системы.';

  @override
  String get accountReadAll => 'Отметить все прочитанными';

  @override
  String get accountReadAllTitle => 'Отметить все как прочитанные?';

  @override
  String get accountReadAllText => 'Все новые уведомления станут прочитанными.';

  @override
  String get accountReadAllYes => 'Да, отметить';

  @override
  String get accountReadAllFailed => 'Не удалось отметить. Попробуйте ещё раз.';

  @override
  String get accountDayToday => 'Сегодня';

  @override
  String get accountDayYesterday => 'Вчера';

  @override
  String get accountUnread => 'Не прочитано';

  @override
  String accountNewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count новых',
      few: '$count новых',
      one: '$count новое',
    );
    return '$_temp0';
  }

  @override
  String get accountNoNotifications => 'Уведомлений нет';

  @override
  String get accountNoNotificationsText =>
      'Здесь появятся сообщения об изменении статуса заказов.';

  @override
  String get accountSetSms => 'Статус заказа — SMS';

  @override
  String get accountSetSmsSub => 'Принят, готов, в пути, доставлен';

  @override
  String get accountSetPush => 'Статус заказа — push';

  @override
  String get accountSetPushSub => 'В приложении и браузере';

  @override
  String get accountSetMarketing => 'Акции и новости';

  @override
  String get accountSetMarketingSub => 'Не чаще раза в неделю';

  @override
  String get branchesTitle => 'Аптеки';

  @override
  String get branchesMetaDescription =>
      'Аптеки DarmonGo в Ташкенте: адреса, режим работы и карта. Выберите аптеку — заберите лекарства или закажите доставку.';

  @override
  String branchesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count аптек',
      few: '$count аптеки',
      one: '$count аптека',
    );
    return '$_temp0';
  }

  @override
  String branchesCount247(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count аптек',
      few: '$count аптеки',
      one: '$count аптека',
    );
    return '$_temp0, все 24/7';
  }

  @override
  String branchesBranchMeta(Object address, Object name) {
    return '$name: $address. Режим работы, телефон и карта.';
  }

  @override
  String get branchesNearest => 'Ближайшая';

  @override
  String get branchesOpen247 => 'Открыто, 24/7';

  @override
  String get branchesOpen => 'Открыто';

  @override
  String get branchesServices => 'Самовывоз и доставка';

  @override
  String get branchesChosen => 'Выбрана';

  @override
  String get branchesPickHere => 'Забрать отсюда';

  @override
  String get branchesLocating => 'Определяем местоположение…';

  @override
  String get branchesLocateDenied => 'Доступ к геолокации запрещён';

  @override
  String get branchesLocateUnavailable =>
      'Не удалось определить местоположение';

  @override
  String get branchesYouAreHere => 'Вы здесь';

  @override
  String get branchesView => 'Вид';

  @override
  String get branchesList => 'Список';

  @override
  String get branchesMap => 'Карта';

  @override
  String get branchesSearch => 'Адрес, район или название аптеки';

  @override
  String get branchesNearestChip => 'Ближайшие';

  @override
  String get branchesDistrict => 'Район';

  @override
  String get branchesNotFound =>
      'Аптека не найдена. Попробуйте другое название или район.';

  @override
  String branchesMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count аптек',
      few: '$count аптеки',
      one: '$count аптека',
    );
    return 'Ещё $_temp0';
  }

  @override
  String get branchesMapLabel => 'Карта аптек';

  @override
  String get branchesChoose => 'Выбрать эту аптеку';

  @override
  String get branchesDirections => 'Построить маршрут';

  @override
  String get branchesNewTab => '(в новом окне)';

  @override
  String get branchesHours247 => 'Ежедневно, круглосуточно';

  @override
  String get branchesAddress => 'Адрес';

  @override
  String get branchesHours => 'Режим работы';

  @override
  String get branchesPhone => 'Телефон';

  @override
  String get branchesDelivery => 'Доставка';

  @override
  String get branchesDeliveryText =>
      'По ближайшим адресам; стоимость и время рассчитываются в корзине';

  @override
  String get branchesPickup => 'Самовывоз';

  @override
  String get branchesDeliveryBadge => 'Доставка';

  @override
  String get branchesInfo => 'Об аптеке';

  @override
  String get branchesNearby => 'Аптеки рядом';

  @override
  String get appTabHome => 'Главная';

  @override
  String get appNotifications => 'Уведомления';

  @override
  String appNotificationsCount(Object count) {
    return 'Уведомления: $count новых';
  }

  @override
  String get appProfileTitle => 'Профиль';

  @override
  String get appGuestTitle => 'Вход или регистрация';

  @override
  String get appGuestText => 'Заказы, адреса и рецепты в одном месте.';

  @override
  String get appGuestLogin => 'Войти';

  @override
  String get appHelpGroup => 'Помощь';

  @override
  String get appPharmacies => 'Аптеки';

  @override
  String get appHelpDocs => 'Помощь и документы';

  @override
  String get appContactUs => 'Связаться с нами';

  @override
  String get appLanguage => 'Язык';

  @override
  String get appLogout => 'Выйти';

  @override
  String appVersion(Object version) {
    return 'DarmonGo, версия $version';
  }

  @override
  String get appOfflineTitle => 'Нет подключения к интернету';

  @override
  String get appOfflineText =>
      'Проверьте подключение и попробуйте снова. Товары в корзине сохранятся.';

  @override
  String get appOfflineBanner => 'Нет связи';

  @override
  String get appUpdateTitle => 'Обновите приложение';

  @override
  String get appUpdateText =>
      'В новой версии исправлены ошибки. Чтобы продолжить, обновите приложение.';

  @override
  String get appUpdateButton => 'Обновить';

  @override
  String get appLocationDeniedTitle => 'Нет доступа к геолокации';

  @override
  String get appLocationDeniedText =>
      'Разрешите доступ, чтобы найти ближайший филиал, или выберите филиал из списка.';

  @override
  String get appOpenSettings => 'Открыть настройки';

  @override
  String get appComingSoon => 'Этот раздел появится на следующем этапе';

  @override
  String get appNotFoundTitle => 'Не найдено';

  @override
  String get appNotFoundText => 'Страница удалена или ссылка устарела.';

  @override
  String get appCallSupport => 'Позвонить';

  @override
  String get appTopicChoose => 'Выберите тему';

  @override
  String get appProductTitle => 'Товар';

  @override
  String get appNotifyTitle => 'Не пропустите статус заказа';

  @override
  String get appNotifyText =>
      'Сообщим, когда заказ будет готов и курьер выедет. Рекламу не присылаем.';

  @override
  String get appNotifyAllow => 'Разрешить';

  @override
  String get appNotifyLater => 'Позже';

  @override
  String get appNotifyChannel => 'Статус заказа';

  @override
  String get appFavoritesGuestText =>
      'Войдите, чтобы сохранять понравившиеся товары — они будут доступны на любом устройстве.';
}
