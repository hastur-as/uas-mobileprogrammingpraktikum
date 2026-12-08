import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'local_storage_service.dart';

/// Mengelola notifikasi lokal Android sekaligus mencatat riwayat notifikasi aplikasi.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  int _nextId = 100;

  static const _channelId = 'katalog_game_channel';
  static const _channelName = 'Notifikasi Katalog Game';
  static const _channelDesc =
      'Pengingat game favorit, promo giveaway, dan informasi aplikasi';

  Future<void> init() async {
    if (_initialized) return;

    tz.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
    } catch (_) {
      // Gunakan default tz.local bila lokasi tidak ditemukan.
    }

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings();
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
    );

    try {
      await _plugin.initialize(settings: settings);
    } catch (_) {
      // Abaikan pada environment unit test atau platform yang belum terkonfigurasi.
    }

    _initialized = true;
  }

  Future<bool> requestPermission() async {
    await init();
    if (kIsWeb) return false;
    if (defaultTargetPlatform == TargetPlatform.android) {
      final androidImpl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final granted = await androidImpl?.requestNotificationsPermission();
      return granted ?? true;
    }
    return true;
  }

  NotificationDetails _details() {
    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
      importance: Importance.high,
      priority: Priority.high,
    );
    const darwinDetails = DarwinNotificationDetails();
    return const NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
      macOS: darwinDetails,
    );
  }

  /// Menampilkan notifikasi sistem (bila aktif) dan menyimpannya ke pusat notifikasi.
  Future<void> notify({
    required String title,
    required String body,
    String category = 'system',
    bool showSystemNotification = true,
  }) async {
    await AppState.instance.addNotification(
      title: title,
      body: body,
      category: category,
    );

    if (!showSystemNotification || !AppState.instance.notificationsEnabled) {
      return;
    }

    await init();
    try {
      await _plugin.show(
        id: _nextId++,
        title: title,
        body: body,
        notificationDetails: _details(),
      );
    } catch (_) {
      // Tetap aman pada unit test atau platform desktop tanpa runtime notifikasi.
    }
  }

  /// Menjadwalkan pengingat lokal beberapa detik/menit ke depan.
  Future<void> scheduleReminder({
    required Duration delay,
    required String title,
    required String body,
  }) async {
    await init();
    await requestPermission();

    final scheduledTime = tz.TZDateTime.now(tz.local).add(delay);
    try {
      await _plugin.zonedSchedule(
        id: _nextId++,
        title: title,
        body: body,
        scheduledDate: scheduledTime,
        notificationDetails: _details(),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (_) {
      // Fallback bila platform tidak mendukung zonedSchedule.
    }

    await AppState.instance.addNotification(
      title: 'Pengingat Dijadwalkan: $title',
      body: '$body (akan muncul dalam ${delay.inSeconds} detik).',
      category: 'reminder',
    );
  }
}
