import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/game.dart';
import '../models/game_note.dart';
import '../models/notification_item.dart';

/// Pengelola state aplikasi dan penyimpanan lokal persisten via SharedPreferences.
class AppState extends ChangeNotifier {
  AppState._();
  static final AppState instance = AppState._();

  static const _favoritesKey = 'uas_favorites_v1';
  static const _notesKey = 'uas_notes_v1';
  static const _notificationsKey = 'uas_notifications_v1';
  static const _darkModeKey = 'uas_dark_mode_v1';
  static const _notifEnabledKey = 'uas_notif_enabled_v1';
  static const _locationLabelKey = 'uas_location_label_v1';
  static const _regionKey = 'uas_recommended_region_v1';
  static const _coordsKey = 'uas_location_coords_v1';

  SharedPreferences? _prefs;
  bool _initialized = false;

  List<Game> _favorites = [];
  List<GameNote> _notes = [];
  List<NotificationItem> _notifications = [];
  bool _isDarkMode = false;
  bool _notificationsEnabled = true;
  String? _locationLabel;
  String? _recommendedRegion;
  String? _coordinatesText;

  List<Game> get favorites => List.unmodifiable(_favorites);
  List<GameNote> get notes => List.unmodifiable(_notes);
  List<NotificationItem> get notifications => List.unmodifiable(_notifications);
  bool get isDarkMode => _isDarkMode;
  bool get notificationsEnabled => _notificationsEnabled;
  String? get locationLabel => _locationLabel;
  String? get recommendedRegion => _recommendedRegion;
  String? get coordinatesText => _coordinatesText;
  int get unreadNotificationCount =>
      _notifications.where((item) => !item.isRead).length;

  Future<void> init() async {
    if (_initialized) return;
    _prefs = await SharedPreferences.getInstance();
    _loadFromPrefs();
    _initialized = true;
    notifyListeners();
  }

  void _loadFromPrefs() {
    final prefs = _prefs;
    if (prefs == null) return;

    _isDarkMode = prefs.getBool(_darkModeKey) ?? false;
    _notificationsEnabled = prefs.getBool(_notifEnabledKey) ?? true;
    _locationLabel = prefs.getString(_locationLabelKey);
    _recommendedRegion = prefs.getString(_regionKey);
    _coordinatesText = prefs.getString(_coordsKey);

    final favRaw = prefs.getString(_favoritesKey);
    if (favRaw != null && favRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(favRaw) as List<dynamic>;
        _favorites = decoded
            .map((e) => Game.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        _favorites = [];
      }
    }

    final notesRaw = prefs.getString(_notesKey);
    if (notesRaw != null && notesRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(notesRaw) as List<dynamic>;
        _notes = decoded
            .map((e) => GameNote.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        _notes = [];
      }
    }

    final notifRaw = prefs.getString(_notificationsKey);
    if (notifRaw != null && notifRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(notifRaw) as List<dynamic>;
        _notifications = decoded
            .map((e) => NotificationItem.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        _notifications = [];
      }
    }

    if (_notifications.isEmpty) {
      _notifications = [
        NotificationItem(
          id: 'welcome-1',
          title: 'Selamat datang di Katalog Game Gratis (UAS)',
          body:
              'Jelajahi game FreeToGame, pantau promo giveaway aktif, simpan favorit, dan aktifkan pengingat notifikasi.',
          category: 'system',
          createdAt: DateTime.now(),
        ),
      ];
      _saveNotifications();
    }
  }

  bool isFavorite(int gameId) => _favorites.any((g) => g.id == gameId);

  Future<bool> toggleFavorite(Game game) async {
    final index = _favorites.indexWhere((g) => g.id == game.id);
    final bool added;
    if (index >= 0) {
      _favorites.removeAt(index);
      added = false;
    } else {
      _favorites.insert(0, game);
      added = true;
    }
    await _prefs?.setString(
      _favoritesKey,
      jsonEncode(_favorites.map((g) => g.toJson()).toList()),
    );
    notifyListeners();
    return added;
  }

  GameNote? noteForGame(int gameId) {
    for (final n in _notes) {
      if (n.gameId == gameId) return n;
    }
    return null;
  }

  Future<void> upsertNote({
    required int gameId,
    required String gameTitle,
    required String note,
    required int rating,
  }) async {
    final updated = GameNote(
      gameId: gameId,
      gameTitle: gameTitle,
      note: note.trim(),
      rating: rating.clamp(1, 5),
      updatedAt: DateTime.now(),
    );
    _notes.removeWhere((n) => n.gameId == gameId);
    _notes.insert(0, updated);
    await _saveNotes();
    notifyListeners();
  }

  Future<void> deleteNote(int gameId) async {
    _notes.removeWhere((n) => n.gameId == gameId);
    await _saveNotes();
    notifyListeners();
  }

  Future<void> _saveNotes() async {
    await _prefs?.setString(
      _notesKey,
      jsonEncode(_notes.map((n) => n.toJson()).toList()),
    );
  }

  Future<void> setDarkMode(bool value) async {
    _isDarkMode = value;
    await _prefs?.setBool(_darkModeKey, value);
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool value) async {
    _notificationsEnabled = value;
    await _prefs?.setBool(_notifEnabledKey, value);
    notifyListeners();
  }

  Future<void> saveLocation({
    required String label,
    required String region,
    required String coordinates,
  }) async {
    _locationLabel = label;
    _recommendedRegion = region;
    _coordinatesText = coordinates;
    await _prefs?.setString(_locationLabelKey, label);
    await _prefs?.setString(_regionKey, region);
    await _prefs?.setString(_coordsKey, coordinates);
    notifyListeners();
  }

  Future<void> addNotification({
    required String title,
    required String body,
    String category = 'system',
  }) async {
    final item = NotificationItem(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      body: body,
      category: category,
      createdAt: DateTime.now(),
    );
    _notifications.insert(0, item);
    if (_notifications.length > 50) {
      _notifications = _notifications.sublist(0, 50);
    }
    await _saveNotifications();
    notifyListeners();
  }

  Future<void> markNotificationRead(String id) async {
    _notifications = _notifications
        .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
        .toList();
    await _saveNotifications();
    notifyListeners();
  }

  Future<void> markAllNotificationsRead() async {
    _notifications =
        _notifications.map((n) => n.copyWith(isRead: true)).toList();
    await _saveNotifications();
    notifyListeners();
  }

  Future<void> clearNotifications() async {
    _notifications = [];
    await _saveNotifications();
    notifyListeners();
  }

  Future<void> _saveNotifications() async {
    await _prefs?.setString(
      _notificationsKey,
      jsonEncode(_notifications.map((n) => n.toJson()).toList()),
    );
  }
}
