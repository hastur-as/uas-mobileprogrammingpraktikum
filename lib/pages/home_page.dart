import 'dart:math';

import 'package:flutter/material.dart';

import '../models/game.dart';
import '../models/screen_arguments.dart';
import '../services/game_service.dart';
import '../services/local_storage_service.dart';
import '../services/notification_service.dart';
import '../widgets/game_item.dart';
import '../widgets/notification_bell_button.dart';
import 'detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  static const routeName = '/';

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _categories = [
    'mmorpg',
    'shooter',
    'strategy',
    'moba',
    'battle-royale',
    'racing',
    'sports',
    'card',
    'survival',
    'fantasy',
    'anime',
    'pvp',
  ];

  static const _platforms = <String, String>{
    'all': 'Semua Platform',
    'pc': 'PC (Windows)',
    'browser': 'Web Browser',
  };

  static const _sortOptions = <String, String>{
    'relevance': 'Relevansi',
    'release-date': 'Terbaru',
    'popularity': 'Populer',
    'alphabetical': 'Judul (A-Z)',
  };

  final _service = GameService();
  final _searchController = TextEditingController();
  late Future<List<Game>> _future;
  List<Game> _lastLoadedGames = [];
  String? _category;
  String _platform = 'all';
  String _sortBy = 'relevance';
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _load() {
    _future = _service
        .fetchGames(category: _category, platform: _platform, sortBy: _sortBy)
        .then((games) {
          _lastLoadedGames = games;
          return games;
        });
  }

  void _selectCategory(String? category) {
    if (category == _category) return;
    setState(() {
      _category = category;
      _load();
    });
  }

  void _selectPlatform(String? platform) {
    if (platform == null || platform == _platform) return;
    setState(() {
      _platform = platform;
      _load();
    });
  }

  void _selectSort(String? sortBy) {
    if (sortBy == null || sortBy == _sortBy) return;
    setState(() {
      _sortBy = sortBy;
      _load();
    });
  }

  void _openRandomGame() {
    if (_lastLoadedGames.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tunggu daftar game selesai dimuat.')),
      );
      return;
    }
    final picked = _lastLoadedGames[Random().nextInt(_lastLoadedGames.length)];
    Navigator.pushNamed(
      context,
      DetailPage.routeName,
      arguments: ScreenArguments(picked.id, picked.title),
    );
  }

  Future<void> _toggleFavorite(Game game) async {
    final added = await AppState.instance.toggleFavorite(game);
    if (added) {
      await NotificationService.instance.notify(
        title: 'Ditambahkan ke Favorit',
        body: '${game.title} (${game.genre}) disimpan ke daftar favorit.',
        category: 'favorite',
        showSystemNotification: false,
      );
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            added
                ? '${game.title} ditambahkan ke favorit.'
                : '${game.title} dihapus dari favorit.',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  String _errorText(Object? error) {
    return error is ApiException
        ? error.message
        : 'Terjadi kesalahan yang tidak terduga.';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surfaceContainerLowest,
      appBar: AppBar(
        title: const Text('Katalog Game Gratis'),
        backgroundColor: colorScheme.inversePrimary,
        actions: [
          IconButton(
            tooltip: 'Pilih Game Acak',
            icon: const Icon(Icons.casino_outlined),
            onPressed: _openRandomGame,
          ),
          const NotificationBellButton(),
          IconButton(
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(_load),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: AppState.instance,
        builder: (context, _) {
          final region = AppState.instance.recommendedRegion;
          final locationLabel = AppState.instance.locationLabel;

          return Column(
            children: [
              if (locationLabel != null && region != null)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '$locationLabel • Server: $region',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Cari judul game...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: colorScheme.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide(color: colorScheme.outlineVariant),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide(color: colorScheme.outlineVariant),
                    ),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          ),
                  ),
                  onChanged: (v) =>
                      setState(() => _query = v.trim().toLowerCase()),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _platform,
                        isDense: true,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: 'Platform',
                          filled: true,
                          fillColor: colorScheme.surface,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        items: _platforms.entries
                            .map(
                              (e) => DropdownMenuItem(
                                value: e.key,
                                child: Text(
                                  e.value,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: _selectPlatform,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _sortBy,
                        isDense: true,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: 'Urutkan',
                          filled: true,
                          fillColor: colorScheme.surface,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        items: _sortOptions.entries
                            .map(
                              (e) => DropdownMenuItem(
                                value: e.key,
                                child: Text(
                                  e.value,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: _selectSort,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 46,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    _chip(
                      'Semua',
                      _category == null,
                      () => _selectCategory(null),
                    ),
                    for (final c in _categories)
                      _chip(c, _category == c, () => _selectCategory(c)),
                  ],
                ),
              ),
              Expanded(
                child: FutureBuilder<List<Game>>(
                  future: _future,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 12),
                            Text('Memuat data game...'),
                          ],
                        ),
                      );
                    }
                    if (snapshot.hasError) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.error_outline,
                                size: 48,
                                color: Colors.red,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _errorText(snapshot.error),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton.icon(
                                onPressed: () => setState(_load),
                                icon: const Icon(Icons.refresh),
                                label: const Text('Coba lagi'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    final all = snapshot.data ?? [];
                    final games = all
                        .where((g) => g.title.toLowerCase().contains(_query))
                        .toList();

                    if (games.isEmpty) {
                      return Center(
                        child: Text(
                          _query.isEmpty
                              ? 'Belum ada game pada filter ini.'
                              : 'Game "$_query" tidak ditemukan.',
                        ),
                      );
                    }

                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Menampilkan ${games.length} dari ${all.length} game',
                              style: TextStyle(
                                color: colorScheme.onSurfaceVariant,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: RefreshIndicator(
                            onRefresh: () async {
                              setState(_load);
                              await _future;
                            },
                            child: ListView.builder(
                              padding: const EdgeInsets.all(12),
                              itemCount: games.length,
                              itemBuilder: (context, index) {
                                final game = games[index];
                                return GameItem(
                                  game: game,
                                  isFavorite: AppState.instance.isFavorite(
                                    game.id,
                                  ),
                                  hasNote:
                                      AppState.instance.noteForGame(game.id) !=
                                      null,
                                  onFavoriteTap: () => _toggleFavorite(game),
                                  onTap: () => Navigator.pushNamed(
                                    context,
                                    DetailPage.routeName,
                                    arguments: ScreenArguments(
                                      game.id,
                                      game.title,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
      ),
    );
  }
}
