// API modellari (1-bosqich). Maydonlar — web/lib/api/types.ts va backend openapi.yaml bilan bir xil.

int _int(Object? v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;
double _double(Object? v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
String _str(Object? v) => v is String ? v : (v == null ? '' : '$v');
Map<String, dynamic> _map(Object? v) => v is Map<String, dynamic> ? v : const {};
List<dynamic> _list(Object? v) => v is List ? v : const [];

class Branch {
  const Branch({
    required this.id,
    required this.code,
    required this.name,
    required this.district,
    required this.address,
    required this.lat,
    required this.lng,
    required this.status,
    required this.is247,
    this.phone = '',
    this.hours = '',
    this.distanceKm,
  });

  final int id;
  final String code;
  final String name;
  final String district;
  final String address;
  final double lat;
  final double lng;
  final String status;
  final bool is247;
  final String phone;
  final String hours;
  final double? distanceKm;

  bool get isActive => status == 'active';

  factory Branch.fromJson(Map<String, dynamic> j) => Branch(
        id: _int(j['id']),
        code: _str(j['code']),
        name: _str(j['name']),
        district: _str(j['district']),
        address: _str(j['address']),
        lat: _double(j['lat']),
        lng: _double(j['lng']),
        status: _str(j['status']),
        is247: j['is_24_7'] == true,
        phone: _str(j['phone']),
        hours: _str(j['hours']),
        distanceKm: j['distance_km'] is num ? (j['distance_km'] as num).toDouble() : null,
      );
}

class PublicSettings {
  const PublicSettings({
    required this.deliveryFee,
    required this.freeDeliveryThreshold,
    required this.languages,
    required this.paymentDelivery,
    required this.paymentPickup,
    required this.pickupHoldHours,
    required this.prepMinutes,
    required this.rxDeliveryEnabled,
    required this.supportPhone,
    this.reservationTtlMinutes,
  });

  final int deliveryFee;
  final int freeDeliveryThreshold;
  final List<String> languages;
  final List<String> paymentDelivery;
  final List<String> paymentPickup;
  final int pickupHoldHours;
  final int prepMinutes;
  final bool rxDeliveryEnabled;
  final String supportPhone;
  final int? reservationTtlMinutes;

  factory PublicSettings.fromJson(Map<String, dynamic> j) {
    final pm = _map(j['payment_methods']);
    return PublicSettings(
      deliveryFee: _int(j['delivery_fee']),
      freeDeliveryThreshold: _int(j['free_delivery_threshold']),
      languages: _list(j['languages']).map(_str).toList(),
      paymentDelivery: _list(pm['delivery']).map(_str).toList(),
      paymentPickup: _list(pm['pickup']).map(_str).toList(),
      pickupHoldHours: _int(j['pickup_hold_hours']),
      prepMinutes: _int(j['prep_minutes']),
      rxDeliveryEnabled: j['rx_delivery_enabled'] == true,
      supportPhone: _str(j['support_phone']),
      reservationTtlMinutes: j['reservation_ttl_minutes'] is num ? _int(j['reservation_ttl_minutes']) : null,
    );
  }
}

class GeoCheck {
  const GeoCheck({required this.inZone, required this.deliveryFee, required this.freeDeliveryThreshold, this.nearest});

  final bool inZone;
  final int deliveryFee;
  final int freeDeliveryThreshold;
  final Branch? nearest;

  factory GeoCheck.fromJson(Map<String, dynamic> j) => GeoCheck(
        inZone: j['in_zone'] == true,
        deliveryFee: _int(j['delivery_fee']),
        freeDeliveryThreshold: _int(j['free_delivery_threshold']),
        nearest: j['nearest_branch'] is Map<String, dynamic> ? Branch.fromJson(j['nearest_branch'] as Map<String, dynamic>) : null,
      );
}

enum PageGroup { help, docs, company }

class PageLink {
  const PageLink({required this.slug, required this.group, required this.title, required this.titleRu});

  final String slug;
  final String group;
  final String title;
  final String titleRu;

  String titleFor(String locale) => locale == 'ru' && titleRu.isNotEmpty ? titleRu : title;

  factory PageLink.fromJson(Map<String, dynamic> j) =>
      PageLink(slug: _str(j['slug']), group: _str(j['group']), title: _str(j['title']), titleRu: _str(j['title_ru']));
}

class PagesList {
  const PagesList(this.groups);

  final Map<String, List<PageLink>> groups;

  factory PagesList.fromJson(Map<String, dynamic> j) => PagesList({
        for (final e in _map(j['groups']).entries) e.key: _list(e.value).whereType<Map<String, dynamic>>().map(PageLink.fromJson).toList(),
      });

  PageLink? find(String slug) {
    for (final l in groups.values) {
      for (final p in l) {
        if (p.slug == slug) return p;
      }
    }
    return null;
  }
}

class PageSection {
  const PageSection(this.title, this.body);
  final String title;
  final String body;
}

class Seller {
  const Seller({required this.name, required this.tin, required this.license, required this.address, required this.note});
  final String name;
  final String tin;
  final String license;
  final String address;
  final String note;
}

class PageDoc {
  const PageDoc({required this.slug, required this.group, required this.title, required this.updatedAt, required this.sections, this.seller});

  final String slug;
  final String group;
  final String title;
  final DateTime? updatedAt;
  final List<PageSection> sections;
  final Seller? seller;

  factory PageDoc.fromJson(Map<String, dynamic> j) {
    final s = j['seller'];
    return PageDoc(
      slug: _str(j['slug']),
      group: _str(j['group']),
      title: _str(j['title']),
      updatedAt: DateTime.tryParse(_str(j['updated_at'])),
      sections: _list(j['sections']).whereType<Map<String, dynamic>>().map((e) => PageSection(_str(e['title']), _str(e['body']))).toList(),
      seller: s is Map<String, dynamic>
          ? Seller(name: _str(s['name']), tin: _str(s['tin']), license: _str(s['license']), address: _str(s['address']), note: _str(s['note']))
          : null,
    );
  }
}

/// `GET /me` `settings` (S27c): SMS, ilova bildirishnomasi (D-63), aksiyalar.
class MeSettings {
  const MeSettings({this.notifySms = true, this.notifyPush = true, this.marketingOptIn = false});

  final bool notifySms;
  final bool notifyPush;
  final bool marketingOptIn;

  /// API maydon nomi bo‘yicha qiymat (`PATCH /me/settings`).
  bool operator [](String key) => switch (key) {
        'notify_sms' => notifySms,
        'notify_push' => notifyPush,
        _ => marketingOptIn,
      };

  MeSettings copyWith(String key, bool v) => MeSettings(
        notifySms: key == 'notify_sms' ? v : notifySms,
        notifyPush: key == 'notify_push' ? v : notifyPush,
        marketingOptIn: key == 'marketing_opt_in' ? v : marketingOptIn,
      );

  factory MeSettings.fromJson(Map<String, dynamic> j) => MeSettings(
        notifySms: j['notify_sms'] != false,
        notifyPush: j['notify_push'] != false,
        marketingOptIn: j['marketing_opt_in'] == true,
      );
}

class Me {
  const Me({
    required this.id,
    required this.phone,
    required this.name,
    required this.lang,
    required this.profileComplete,
    this.settings = const MeSettings(),
    this.activeOrders = 0,
    this.activePrescriptions = 0,
    this.favorites = 0,
    this.unreadNotifications = 0,
  });

  final int id;
  final String phone;
  final String name;
  final String lang;
  final bool profileComplete;
  final MeSettings settings;
  final int activeOrders;
  final int activePrescriptions;
  final int favorites;
  final int unreadNotifications;

  factory Me.fromJson(Map<String, dynamic> j) {
    final c = _map(j['counts']);
    return Me(
      id: _int(j['id']),
      phone: _str(j['phone']),
      name: _str(j['name']),
      lang: _str(j['lang']),
      profileComplete: j['profile_complete'] == true,
      settings: MeSettings.fromJson(_map(j['settings'])),
      activeOrders: _int(c['active_orders']),
      activePrescriptions: _int(c['active_prescriptions']),
      favorites: _int(c['favorites']),
      unreadNotifications: _int(c['unread_notifications']),
    );
  }

  Me copyWith({String? name, String? lang, MeSettings? settings, int? unreadNotifications}) => Me(
        id: id,
        phone: phone,
        name: name ?? this.name,
        lang: lang ?? this.lang,
        profileComplete: profileComplete,
        settings: settings ?? this.settings,
        activeOrders: activeOrders,
        activePrescriptions: activePrescriptions,
        favorites: favorites,
        unreadNotifications: unreadNotifications ?? this.unreadNotifications,
      );
}
