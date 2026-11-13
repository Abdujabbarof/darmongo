// Lokal bildirishnoma (D-63, 11.11): push/Firebase yo‘q — ilova ochiq turganda buyurtma holati yangilansa, tizim bildirishnomasi.
// Testlarda — `localNotifierProvider` almashtiriladi (platforma kanali yo‘q).
import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract class LocalNotifier {
  /// Bir marta: kanal va bosilganda chaqiriladigan funksiya. Ilova bildirishnoma bosilib ochilgan bo‘lsa — [onTap] darhol chaqiriladi.
  Future<void> init(void Function(String? payload) onTap);

  /// Tizim ruxsati bormi (Android 12 va undan oldin — doim bor).
  Future<bool> enabled();

  /// Ruxsat so‘rash (M9 «Ruxsat berish», S27c «push» yoqilganda).
  Future<bool> requestPermission();

  Future<void> show({required int id, required String title, required String body, required String channelName, String? payload});
}

class PluginNotifier implements LocalNotifier {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const _channel = 'orders';

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
  IOSFlutterLocalNotificationsPlugin? get _ios => _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();

  @override
  Future<void> init(void Function(String? payload) onTap) async {
    if (_ready) return;
    _ready = true;
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_stat_notify'),
          // Ruxsat ochilishda so‘ralmaydi — faqat M9 da (APP_TZ §7).
          iOS: DarwinInitializationSettings(requestAlertPermission: false, requestBadgePermission: false, requestSoundPermission: false),
        ),
        onDidReceiveNotificationResponse: (r) => onTap(r.payload),
      );
      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) onTap(launch!.notificationResponse?.payload);
    } catch (e) {
      debugPrint('Lokal bildirishnoma ishga tushmadi: $e');
    }
  }

  @override
  Future<bool> enabled() async {
    try {
      if (defaultTargetPlatform == TargetPlatform.android) return await _android?.areNotificationsEnabled() ?? false;
      if (defaultTargetPlatform == TargetPlatform.iOS) return (await _ios?.checkPermissions())?.isEnabled ?? false;
    } catch (_) {}
    return false;
  }

  @override
  Future<bool> requestPermission() async {
    try {
      if (defaultTargetPlatform == TargetPlatform.android) return await _android?.requestNotificationsPermission() ?? false;
      if (defaultTargetPlatform == TargetPlatform.iOS) return await _ios?.requestPermissions(alert: true, badge: true, sound: true) ?? false;
    } catch (_) {}
    return false;
  }

  @override
  Future<void> show({required int id, required String title, required String body, required String channelName, String? payload}) async {
    try {
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        payload: payload,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(_channel, channelName, importance: Importance.high, priority: Priority.high, color: const Color(0xFF00838F)),
          iOS: const DarwinNotificationDetails(presentAlert: true, presentBanner: true, presentList: true, presentSound: true),
        ),
      );
    } catch (e) {
      debugPrint('Bildirishnoma ko‘rsatilmadi: $e');
    }
  }
}

final localNotifierProvider = Provider<LocalNotifier>((ref) => PluginNotifier());
