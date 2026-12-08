import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:uas/main.dart';
import 'package:uas/models/game.dart';
import 'package:uas/models/giveaway.dart';
import 'package:uas/services/local_storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppState.instance.init();
  });

  test('Game.fromJson dan toJson memetakan detail & system requirements', () {
    final json = <String, dynamic>{
      'id': 452,
      'title': 'Call of Duty: Warzone',
      'thumbnail': 'https://www.freetogame.com/g/452/thumbnail.jpg',
      'status': 'Live',
      'short_description': 'Battle royale free-to-play.',
      'description': 'Deskripsi lengkap game.',
      'game_url': 'https://www.freetogame.com/open/call-of-duty-warzone',
      'genre': 'Shooter',
      'platform': 'Windows',
      'publisher': 'Activision',
      'developer': 'Infinity Ward',
      'release_date': '2020-03-10',
      'freetogame_profile_url': 'https://www.freetogame.com/call-of-duty-warzone',
      'minimum_system_requirements': {
        'os': 'Windows 10 64-Bit',
        'processor': 'Intel Core i3',
        'memory': '8GB RAM',
        'graphics': 'GTX 1650',
        'storage': '175GB',
      },
      'screenshots': [
        {'id': 1, 'image': 'https://example.com/shot1.jpg'},
      ],
    };

    final game = Game.fromJson(json);
    expect(game.id, 452);
    expect(game.status, 'Live');
    expect(game.minimumSystemRequirements?.os, 'Windows 10 64-Bit');
    expect(game.screenshots, ['https://example.com/shot1.jpg']);

    final roundtrip = Game.fromJson(game.toJson());
    expect(roundtrip.title, game.title);
    expect(roundtrip.minimumSystemRequirements?.memory, '8GB RAM');
    expect(roundtrip.screenshots, game.screenshots);
  });

  test('Giveaway.fromJson memetakan data promo dengan aman', () {
    final giveaway = Giveaway.fromJson({
      'id': 1294,
      'title': 'Die Young Giveaway',
      'worth': '\$19.99',
      'thumbnail': 'https://example.com/thumb.jpg',
      'image': 'https://example.com/img.jpg',
      'description': 'Game gratis.',
      'instructions': '1. Klaim.',
      'open_giveaway_url': 'https://example.com/open',
      'published_date': '2026-12-03',
      'type': 'Game',
      'platforms': 'PC',
      'end_date': 'N/A',
      'users': 63600,
      'status': 'Active',
    });

    expect(giveaway.id, 1294);
    expect(giveaway.worth, '\$19.99');
    expect(giveaway.users, 63600);
  });

  test('AppState mendukung favorit, CRUD catatan, dan notifikasi', () async {
    const game = Game(
      id: 1,
      title: 'Test Game',
      thumbnail: '',
      shortDescription: 'Desc',
      genre: 'RPG',
      platform: 'PC',
      publisher: 'Pub',
      developer: 'Dev',
      releaseDate: '2026-01-01',
      description: 'Full',
      screenshots: [],
    );

    final added = await AppState.instance.toggleFavorite(game);
    expect(added, isTrue);
    expect(AppState.instance.isFavorite(1), isTrue);

    await AppState.instance.upsertNote(
      gameId: 1,
      gameTitle: 'Test Game',
      note: 'Seru dimainkan',
      rating: 5,
    );
    expect(AppState.instance.noteForGame(1)?.note, 'Seru dimainkan');

    await AppState.instance.deleteNote(1);
    expect(AppState.instance.noteForGame(1), isNull);

    await AppState.instance.addNotification(
      title: 'Tes Notifikasi',
      body: 'Isi pesan',
    );
    expect(
      AppState.instance.notifications.any((n) => n.title == 'Tes Notifikasi'),
      isTrue,
    );
  });

  testWidgets('MyApp menampilkan NavigationBar dengan 4 tab utama',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump();

    expect(find.text('Katalog'), findsOneWidget);
    expect(find.text('Giveaway'), findsOneWidget);
    expect(find.text('Favorit'), findsOneWidget);
    expect(find.text('Preferensi'), findsOneWidget);

    await tester.tap(find.text('Preferensi'));
    await tester.pump();
    expect(find.text('Preferensi & Lokasi'), findsOneWidget);
    expect(find.byIcon(Icons.my_location), findsOneWidget);
  });
}
