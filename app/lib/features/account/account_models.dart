// Kabinet (S23–S27b) va dorixonalar (S29) modellari — API javoblari (docs/API_FIGMA.md, sayt `lib/api/types.ts`).
import '../../core/api/models.dart';
import '../catalog/models.dart';
import '../checkout/models.dart';

int _int(Object? v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;
String _str(Object? v) => v is String ? v : '';
bool _bool(Object? v) => v == true;
DateTime _date(Object? v) => (v is String ? DateTime.tryParse(v) : null) ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
DateTime? _dateOrNull(Object? v) => v is String && v.isNotEmpty ? DateTime.tryParse(v) : null;
Map<String, dynamic> _map(Object? v) => v is Map<String, dynamic> ? v : const {};
List<Map<String, dynamic>> _maps(Object? v) => v is List ? v.whereType<Map<String, dynamic>>().toList() : const [];

/// S23 tablari — `GET /orders?group=`.
enum OrderGroup { active, completed, cancelled }

/// `GET /orders` qatori (sayt `OrderSummary`).
class OrderSummary {
  const OrderSummary({
    required this.id,
    required this.number,
    required this.status,
    required this.fulfillment,
    required this.total,
    required this.createdAt,
    this.address = '',
    this.branchName = '',
    this.itemsCount = 0,
    this.pickupCode = '',
    this.canCancel = false,
    this.canTrack = false,
    this.canReorder = false,
  });

  final int id;
  final String number;
  final OrderStatus status;
  final Fulfillment fulfillment;
  final int total;
  final DateTime createdAt;
  final String address;
  final String branchName;
  final int itemsCount;
  final String pickupCode;
  final bool canCancel;
  final bool canTrack;
  final bool canReorder;

  factory OrderSummary.fromJson(Map<String, dynamic> j) => OrderSummary(
        id: _int(j['id']),
        number: _str(j['number']),
        status: OrderStatus.of(j['status']),
        fulfillment: fulfillmentOf(j['fulfillment']),
        total: _int(j['total']),
        createdAt: _date(j['created_at']),
        address: _str(j['address']),
        branchName: _str(j['branch_name']),
        itemsCount: _int(j['items_count']),
        pickupCode: _str(j['pickup_code']),
        canCancel: _bool(j['can_cancel']),
        canTrack: _bool(j['can_track']),
        canReorder: _bool(j['can_reorder']),
      );
}

/// `GET /orders?group=` — sahifa va har bir guruhdagi buyurtmalar soni (tab sonlari).
class OrderPage {
  const OrderPage({required this.items, required this.counts});
  final List<OrderSummary> items;
  final Map<OrderGroup, int> counts;

  int count(OrderGroup g) => counts[g] ?? 0;

  factory OrderPage.fromJson(Map<String, dynamic> j) {
    final c = _map(j['counts']);
    return OrderPage(
      items: _maps(j['items']).map(OrderSummary.fromJson).toList(),
      counts: {for (final g in OrderGroup.values) g: _int(c[g.name])},
    );
  }
}

enum RxStatus { active, used, expired }

/// Retsept qatori: modda, nomi, qadoq soni va sotuvdagi dorilar (eng arzoni birinchi).
class RxItem {
  const RxItem({required this.inn, required this.title, required this.packs, required this.products});
  final String inn;
  final String title;
  final int packs;
  final List<Product> products;

  factory RxItem.fromJson(Map<String, dynamic> j) => RxItem(
        inn: _str(j['inn']),
        title: _str(j['title']),
        packs: _int(j['packs']),
        products: _maps(j['products']).map(Product.fromJson).toList(),
      );
}

/// `GET /me/prescriptions` (DMED’gacha — namunaviy, `source: demo`).
class Prescription {
  const Prescription({
    required this.id,
    required this.number,
    required this.issuedAt,
    required this.validUntil,
    required this.doctor,
    required this.clinic,
    required this.status,
    required this.items,
  });

  final int id;
  final String number;
  final DateTime issuedAt;
  final DateTime validUntil;
  final String doctor;
  final String clinic;
  final RxStatus status;
  final List<RxItem> items;

  factory Prescription.fromJson(Map<String, dynamic> j) => Prescription(
        id: _int(j['id']),
        number: _str(j['number']),
        issuedAt: _date(j['issued_at']),
        validUntil: _date(j['valid_until']),
        doctor: _str(j['doctor']),
        clinic: _str(j['clinic']),
        status: RxStatus.values.where((s) => s.name == j['status']).firstOrNull ?? RxStatus.expired,
        items: _maps(j['items']).map(RxItem.fromJson).toList(),
      );
}

/// `GET /me/receipts` qatori. `fiscalUrl` kassa dasturi ulangach keladi.
class Receipt {
  const Receipt({required this.orderId, required this.orderNumber, required this.date, required this.branchName, required this.total, this.fiscalUrl});
  final int orderId;
  final String orderNumber;
  final DateTime date;
  final String branchName;
  final int total;
  final String? fiscalUrl;

  factory Receipt.fromJson(Map<String, dynamic> j) => Receipt(
        orderId: _int(j['order_id']),
        orderNumber: _str(j['order_number']),
        date: _date(j['date']),
        branchName: _str(j['branch_name']),
        total: _int(j['total']),
        fiscalUrl: _str(j['fiscal_url']).isEmpty ? null : _str(j['fiscal_url']),
      );
}

/// S27b — bitta bildirishnoma (uz/ru matni bilan).
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    this.orderId,
    this.titleRu = '',
    this.bodyRu = '',
    this.readAt,
  });

  final int id;
  final int? orderId;
  final String title;
  final String body;
  final String titleRu;
  final String bodyRu;
  final DateTime createdAt;
  final DateTime? readAt;

  bool get unread => readAt == null;
  String titleFor(String locale) => locale == 'ru' && titleRu.isNotEmpty ? titleRu : title;
  String bodyFor(String locale) => locale == 'ru' && bodyRu.isNotEmpty ? bodyRu : body;

  AppNotification read(DateTime at) =>
      AppNotification(id: id, orderId: orderId, title: title, body: body, titleRu: titleRu, bodyRu: bodyRu, createdAt: createdAt, readAt: readAt ?? at);

  factory AppNotification.fromJson(Map<String, dynamic> j) {
    final o = _int(j['order_id']);
    return AppNotification(
      id: _int(j['id']),
      orderId: o > 0 ? o : null,
      title: _str(j['title']),
      body: _str(j['body']),
      titleRu: _str(j['title_ru']),
      bodyRu: _str(j['body_ru']),
      createdAt: _date(j['created_at']),
      readAt: _dateOrNull(j['read_at']),
    );
  }
}

/// `GET /notifications` — oxirgi 50 ta va o‘qilmaganlar soni.
class NotificationsPage {
  const NotificationsPage({required this.items, required this.unreadCount});
  final List<AppNotification> items;
  final int unreadCount;

  factory NotificationsPage.fromJson(Map<String, dynamic> j) =>
      NotificationsPage(items: _maps(j['items']).map(AppNotification.fromJson).toList(), unreadCount: _int(j['unread_count']));
}

/// S29 — `GET /branches/{id}`: filial, ish vaqti, telefon (bo‘sh bo‘lsa backend umumiy raqamni beradi), xizmatlar, yaqin filiallar.
class BranchDetail {
  const BranchDetail({required this.branch, required this.hours, required this.phone, required this.services, required this.nearby});
  final Branch branch;
  final String hours;
  final String phone;
  final List<String> services;
  final List<Branch> nearby;

  factory BranchDetail.fromJson(Map<String, dynamic> j) => BranchDetail(
        branch: Branch.fromJson(_map(j['branch'])),
        hours: _str(j['hours']),
        phone: _str(j['phone']),
        services: [for (final s in (j['services'] is List ? j['services'] as List : const [])) if (s is String) s],
        nearby: _maps(j['nearby']).map(Branch.fromJson).toList(),
      );
}
