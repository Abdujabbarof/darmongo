// Xarid yo‘li modellari (3-bosqich) — sayt `web/lib/api/types.ts`: ProductPage, Availability, Quote, Shortage, Order, Address.
import '../../core/api/api_client.dart';
import '../../core/api/models.dart';
import '../cart/cart.dart';
import '../catalog/models.dart';

int _int(Object? v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;
double _double(Object? v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
double? _doubleOrNull(Object? v) => v is num ? v.toDouble() : null;
String _str(Object? v) => v is String ? v : '';
bool _bool(Object? v) => v == true;
DateTime? _date(Object? v) => v is String && v.isNotEmpty ? DateTime.tryParse(v) : null;
Map<String, dynamic> _map(Object? v) => v is Map<String, dynamic> ? v : const {};
List<Map<String, dynamic>> _maps(Object? v) => v is List ? v.whereType<Map<String, dynamic>>().toList() : const [];
CartMode _mode(Object? v) => v == 'unit' ? CartMode.unit : CartMode.pack;

enum Fulfillment { pickup, delivery }

Fulfillment fulfillmentOf(Object? v) => v == 'delivery' ? Fulfillment.delivery : Fulfillment.pickup;

/// To‘lov usullari — tartib saytdagidek (S18 ro‘yxati).
enum PaymentMethod { payme, click, card, cash }

PaymentMethod? paymentMethodOf(Object? v) => PaymentMethod.values.where((m) => m.name == v).firstOrNull;

/// API xatosi bo‘lmasa (masalan, JSON buzilgan) — tarmoq xatosi deb qaraladi (sayt `errorCode`).
ApiException apiError(Object e) => e is ApiException ? e : const ApiException(0, 'network_error');

class Instruction {
  const Instruction({
    this.description = '',
    this.composition = '',
    this.indications = '',
    this.contraindications = '',
    this.dosage = '',
    this.sideEffects = '',
    this.storage = '',
  });

  final String description;
  final String composition;
  final String indications;
  final String contraindications;
  final String dosage;
  final String sideEffects;
  final String storage;

  factory Instruction.fromJson(Map<String, dynamic> j) => Instruction(
        description: _str(j['description']),
        composition: _str(j['composition']),
        indications: _str(j['indications']),
        contraindications: _str(j['contraindications']),
        dosage: _str(j['dosage']),
        sideEffects: _str(j['side_effects']),
        storage: _str(j['storage']),
      );
}

class ProductCategoryRef {
  const ProductCategoryRef({required this.slug, required this.nameUz, required this.nameRu});
  final String slug;
  final String nameUz;
  final String nameRu;
}

/// `GET /products/{id}` — S13, S14, M4.
class ProductPage {
  const ProductPage({
    required this.product,
    required this.instruction,
    this.category,
    this.nearestExpiry,
    this.branchesWithStock = 0,
    this.analogs = const [],
    this.alsoBought = const [],
  });

  final Product product;
  final Instruction instruction;
  final ProductCategoryRef? category;
  final DateTime? nearestExpiry;
  final int branchesWithStock;
  final List<Product> analogs;
  final List<Product> alsoBought;

  factory ProductPage.fromJson(Map<String, dynamic> j) {
    final c = j['category'];
    return ProductPage(
      product: Product.fromJson(_map(j['product'])),
      instruction: Instruction.fromJson(_map(j['instruction'])),
      category: c is Map<String, dynamic> ? ProductCategoryRef(slug: _str(c['slug']), nameUz: _str(c['name_uz']), nameRu: _str(c['name_ru'])) : null,
      nearestExpiry: _date(j['nearest_expiry']),
      branchesWithStock: _int(j['branches_with_stock']),
      analogs: _maps(j['analogs']).map(Product.fromJson).toList(),
      alsoBought: _maps(j['also_bought']).map(Product.fromJson).toList(),
    );
  }
}

/// `GET /products/{id}/availability` qatori: filial + undagi qoldiq (birlikda).
class BranchStock {
  const BranchStock(this.branch, this.availableUnits);
  final Branch branch;
  final int availableUnits;

  factory BranchStock.fromJson(Map<String, dynamic> j) => BranchStock(Branch.fromJson(j), _int(j['available_units']));
}

class QuoteLine {
  const QuoteLine({
    required this.productId,
    required this.name,
    required this.mode,
    required this.qty,
    required this.units,
    required this.unitPrice,
    required this.lineTotal,
    required this.isRx,
  });

  final int productId;
  final String name;
  final CartMode mode;
  final int qty;
  final int units;
  final int unitPrice;
  final int lineTotal;
  final bool isRx;

  String get key => '$productId:${mode.name}';

  factory QuoteLine.fromJson(Map<String, dynamic> j) => QuoteLine(
        productId: _int(j['product_id']),
        name: _str(j['name']),
        mode: _mode(j['mode']),
        qty: _int(j['qty']),
        units: _int(j['units']),
        unitPrice: _int(j['unit_price']),
        lineTotal: _int(j['line_total']),
        isRx: _bool(j['is_rx']),
      );
}

/// `POST /checkout/quote` — yakuniy narx faqat shu yerdan (WEB_TZ §3).
class Quote {
  const Quote({
    required this.fulfillment,
    required this.branch,
    required this.lines,
    required this.subtotal,
    required this.deliveryFee,
    required this.freeDeliveryThreshold,
    required this.total,
    required this.distanceKm,
    required this.etaMinutes,
    required this.requiresErx,
    required this.paymentMethods,
    required this.pickupHoldHours,
  });

  final Fulfillment fulfillment;
  final Branch branch;
  final List<QuoteLine> lines;
  final int subtotal;
  final int deliveryFee;
  final int freeDeliveryThreshold;
  final int total;
  final double distanceKm;
  final int etaMinutes;
  final bool requiresErx;
  final List<PaymentMethod> paymentMethods;
  final int pickupHoldHours;

  factory Quote.fromJson(Map<String, dynamic> j) => Quote(
        fulfillment: fulfillmentOf(j['fulfillment']),
        branch: Branch.fromJson(_map(j['branch'])),
        lines: _maps(j['lines']).map(QuoteLine.fromJson).toList(),
        subtotal: _int(j['subtotal']),
        deliveryFee: _int(j['delivery_fee']),
        freeDeliveryThreshold: _int(j['free_delivery_threshold']),
        total: _int(j['total']),
        distanceKm: _double(j['distance_km']),
        etaMinutes: _int(j['eta_minutes']),
        requiresErx: _bool(j['requires_erx']),
        paymentMethods: [for (final m in (j['payment_methods'] is List ? j['payment_methods'] as List : const [])) ?paymentMethodOf(m)],
        pickupHoldHours: _int(j['pickup_hold_hours']),
      );
}

/// `insufficient_stock` xatosi tafsiloti (S15, S40b): yetishmagan mahsulot va shu filialdagi analoglar.
class Shortage {
  const Shortage({required this.productId, required this.name, required this.requiredUnits, required this.bestBranchUnits, this.analogs = const []});

  final int productId;
  final String name;
  final int requiredUnits;
  final int bestBranchUnits;
  final List<Product> analogs;

  factory Shortage.fromJson(Map<String, dynamic> j) => Shortage(
        productId: _int(j['product_id']),
        name: _str(j['name']),
        requiredUnits: _int(j['required_units']),
        bestBranchUnits: _int(j['best_branch_units']),
        analogs: _maps(j['analogs']).map(Product.fromJson).toList(),
      );

  static List<Shortage> fromError(ApiException? e) =>
      e?.code == 'insufficient_stock' ? _maps(e!.details?['items']).map(Shortage.fromJson).toList() : const [];
}

enum OrderStatus {
  awaitingPayment('awaiting_payment'),
  confirmed('confirmed'),
  picking('picking'),
  ready('ready'),
  inTransit('in_transit'),
  delivered('delivered'),
  cancelled('cancelled'),
  failed('failed'),
  returned('returned');

  const OrderStatus(this.wire);
  final String wire;

  static OrderStatus of(Object? v) => OrderStatus.values.firstWhere((s) => s.wire == v, orElse: () => OrderStatus.confirmed);

  /// Yakuniy holatlar — S20 yangilanishi to‘xtaydi (sayt `FINAL`).
  bool get isFinal => this == delivered || this == cancelled || this == failed || this == returned;
  bool get isCancelled => this == cancelled || this == failed || this == returned;
}

class OrderItem {
  const OrderItem({
    required this.productId,
    required this.name,
    required this.mode,
    required this.qty,
    required this.lineTotal,
    required this.isRx,
    this.unitNameUz = '',
    this.unitNameRu = '',
  });

  final int productId;
  final String name;
  final CartMode mode;
  final int qty;
  final int lineTotal;
  final bool isRx;

  /// Bo‘lib sotishdagi birlik nomi (S24 «Blister, 2 dona»).
  final String unitNameUz;
  final String unitNameRu;

  String unitName(String locale) {
    final n = locale == 'ru' ? unitNameRu : unitNameUz;
    return n.isNotEmpty ? n : (locale == 'ru' ? 'блистер' : 'blister');
  }

  factory OrderItem.fromJson(Map<String, dynamic> j) => OrderItem(
        productId: _int(j['product_id']),
        name: _str(j['name']),
        mode: _mode(j['mode']),
        qty: _int(j['qty']),
        lineTotal: _int(j['line_total']),
        isRx: _bool(j['is_rx']),
        unitNameUz: _str(j['unit_name_uz']),
        unitNameRu: _str(j['unit_name_ru']),
      );
}

class OrderEvent {
  const OrderEvent(this.status, this.createdAt);
  final OrderStatus status;
  final DateTime? createdAt;
}

class Courier {
  const Courier({required this.name, required this.lat, required this.lng, required this.remainingMinutes, this.progress = 0, this.simulated = false});
  final String name;
  final double lat;
  final double lng;
  final double remainingMinutes;

  /// Yo‘lning bosib o‘tilgan ulushi (0..1) — simulyatsiyada kuryer xaritadagi yo‘l bo‘ylab shu nuqtada (S20).
  final double progress;

  /// Backend simulyatsiyasi (demo): [lat]/[lng] filial→uy to‘g‘ri chiziqda; haqiqiy kuryerda — GPS nuqtasi.
  final bool simulated;
}

/// `GET /orders/{id}` — S19, S20 (4-bosqichda S24).
class Order {
  const Order({
    required this.id,
    required this.number,
    required this.status,
    required this.fulfillment,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.address,
    required this.etaMinutes,
    required this.createdAt,
    required this.branch,
    required this.items,
    this.destLat,
    this.destLng,
    this.readyAt,
    this.inTransitAt,
    this.deliveredAt,
    this.pickupDeadline,
    this.events = const [],
    this.courier,
    this.pickupCode = '',
    this.handoverCode = '',
    this.apartment = '',
    this.entrance = '',
    this.floor = '',
    this.hasRx = false,
    this.canCancel = false,
  });

  final int id;
  final String number;
  final OrderStatus status;
  final Fulfillment fulfillment;
  final PaymentMethod? paymentMethod;
  final String paymentStatus;
  final int subtotal;
  final int deliveryFee;
  final int total;
  final String address;
  final double? destLat;
  final double? destLng;
  final int etaMinutes;
  final DateTime createdAt;
  final DateTime? readyAt;
  final DateTime? inTransitAt;
  final DateTime? deliveredAt;
  final DateTime? pickupDeadline;
  final Branch branch;
  final List<OrderItem> items;
  final List<OrderEvent> events;
  final Courier? courier;
  final String pickupCode;
  final String handoverCode;
  final String apartment;
  final String entrance;
  final String floor;
  final bool hasRx;
  final bool canCancel;

  bool get isDelivery => fulfillment == Fulfillment.delivery;
  bool get paid => paymentStatus == 'paid';

  /// Taxminiy tayyor bo‘lish / yetib kelish vaqti: yaratilgan vaqt + eta.
  DateTime get eta => createdAt.add(Duration(minutes: etaMinutes));

  /// Olib ketishda — olish kodi, yetkazishda — kuryerga topshirish kodi.
  String get code => isDelivery ? handoverCode : pickupCode;

  DateTime? at(OrderStatus s) => events.where((e) => e.status == s).firstOrNull?.createdAt;

  factory Order.fromJson(Map<String, dynamic> j) {
    final c = j['courier'];
    return Order(
      id: _int(j['id']),
      number: _str(j['number']),
      status: OrderStatus.of(j['status']),
      fulfillment: fulfillmentOf(j['fulfillment']),
      paymentMethod: paymentMethodOf(j['payment_method']),
      paymentStatus: _str(j['payment_status']),
      subtotal: _int(j['subtotal']),
      deliveryFee: _int(j['delivery_fee']),
      total: _int(j['total']),
      address: _str(j['address']),
      destLat: _doubleOrNull(j['dest_lat']),
      destLng: _doubleOrNull(j['dest_lng']),
      etaMinutes: _int(j['eta_minutes']),
      createdAt: _date(j['created_at']) ?? DateTime.now(),
      readyAt: _date(j['ready_at']),
      inTransitAt: _date(j['in_transit_at']),
      deliveredAt: _date(j['delivered_at']),
      pickupDeadline: _date(j['pickup_deadline']),
      branch: Branch.fromJson(_map(j['branch'])),
      items: _maps(j['items']).map(OrderItem.fromJson).toList(),
      events: [for (final e in _maps(j['events'])) OrderEvent(OrderStatus.of(e['status']), _date(e['created_at']))],
      courier: c is Map<String, dynamic>
          ? Courier(
              name: _str(c['name']),
              lat: _double(c['lat']),
              lng: _double(c['lng']),
              remainingMinutes: _double(c['remaining_minutes_estimate']),
              progress: _double(c['progress']).clamp(0, 1).toDouble(),
              simulated: _bool(c['simulated']),
            )
          : null,
      pickupCode: _str(j['pickup_code']),
      handoverCode: _str(j['handover_code']),
      apartment: _str(j['apartment']),
      entrance: _str(j['entrance']),
      floor: _str(j['floor']),
      hasRx: _bool(j['has_rx']),
      canCancel: _bool(j['can_cancel']),
    );
  }
}

/// `GET /me/addresses` — saqlangan manzil (S17 chiplari).
class Address {
  const Address({
    required this.id,
    required this.label,
    required this.address,
    required this.lat,
    required this.lng,
    this.apartment = '',
    this.entrance = '',
    this.floor = '',
    this.intercom = '',
    this.comment = '',
    this.isDefault = false,
    this.inZone = true,
  });

  final int id;
  final String label;
  final String address;
  final double lat;
  final double lng;
  final String apartment;
  final String entrance;
  final String floor;
  final String intercom;
  final String comment;
  final bool isDefault;
  final bool inZone;

  factory Address.fromJson(Map<String, dynamic> j) => Address(
        id: _int(j['id']),
        label: _str(j['label']),
        address: _str(j['address']),
        lat: _double(j['lat']),
        lng: _double(j['lng']),
        apartment: _str(j['apartment']),
        entrance: _str(j['entrance']),
        floor: _str(j['floor']),
        intercom: _str(j['intercom']),
        comment: _str(j['comment']),
        isDefault: _bool(j['is_default']),
        inZone: j['in_zone'] != false,
      );
}
