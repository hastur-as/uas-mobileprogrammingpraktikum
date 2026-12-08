import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/game.dart';
import '../models/game_note.dart';
import '../models/screen_arguments.dart';
import '../services/game_service.dart';
import '../services/local_storage_service.dart';
import '../services/notification_service.dart';
import '../widgets/safe_network_image.dart';

class DetailPage extends StatefulWidget {
  const DetailPage({super.key});

  static const routeName = '/detail';

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  final _service = GameService();
  late ScreenArguments _args;
  Future<Game>? _future;
  Game? _loadedGame;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_future == null) {
      _args = ModalRoute.of(context)!.settings.arguments as ScreenArguments;
      _future = _service.fetchDetail(_args.id).then((game) {
        _loadedGame = game;
        return game;
      });
    }
  }

  void _retry() {
    setState(() {
      _future = _service.fetchDetail(_args.id).then((game) {
        _loadedGame = game;
        return game;
      });
    });
  }

  Future<void> _toggleFavorite(Game game) async {
    final added = await AppState.instance.toggleFavorite(game);
    if (added) {
      await NotificationService.instance.notify(
        title: 'Game Favorit Disimpan',
        body: '${game.title} telah disimpan ke daftar favoritmu.',
        category: 'favorite',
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
        ),
      );
  }

  Future<void> _openExternalUrl(String url) async {
    if (url.isEmpty) return;
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka tautan di browser.')),
      );
    }
  }

  Future<void> _copyLink(String url) async {
    await Clipboard.setData(ClipboardData(text: url));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Tautan game disalin ke clipboard.')),
    );
  }

  void _showNoteDialog(Game game, GameNote? existing) {
    final noteController = TextEditingController(text: existing?.note ?? '');
    int rating = existing?.rating ?? 5;

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                existing == null ? 'Tambah Catatan Game' : 'Edit Catatan Game',
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      game.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    const Text('Rating Pribadi:'),
                    Row(
                      children: List.generate(5, (i) {
                        final star = i + 1;
                        return IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 36,
                            minHeight: 36,
                          ),
                          onPressed: () => setDialogState(() => rating = star),
                          icon: Icon(
                            star <= rating ? Icons.star : Icons.star_border,
                            color: Colors.amber,
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: noteController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Catatan / Review Singkat',
                        hintText: 'Contoh: Seru dimainkan bareng teman...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                if (existing != null)
                  TextButton(
                    onPressed: () async {
                      await AppState.instance.deleteNote(game.id);
                      if (!dialogContext.mounted) return;
                      Navigator.pop(dialogContext);
                      if (!mounted) return;
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(content: Text('Catatan game dihapus.')),
                      );
                    },
                    child: const Text(
                      'Hapus',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: () async {
                    final text = noteController.text.trim();
                    if (text.isEmpty) {
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(
                          content: Text('Catatan tidak boleh kosong.'),
                        ),
                      );
                      return;
                    }
                    await AppState.instance.upsertNote(
                      gameId: game.id,
                      gameTitle: game.title,
                      note: text,
                      rating: rating,
                    );
                    if (!dialogContext.mounted) return;
                    Navigator.pop(dialogContext);
                    if (!mounted) return;
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      const SnackBar(content: Text('Catatan game disimpan.')),
                    );
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surfaceContainerLowest,
      appBar: AppBar(
        title: Text(_args.title, overflow: TextOverflow.ellipsis),
        backgroundColor: colorScheme.inversePrimary,
        actions: [
          ListenableBuilder(
            listenable: AppState.instance,
            builder: (context, _) {
              final isFav = AppState.instance.isFavorite(_args.id);
              return IconButton(
                tooltip: isFav ? 'Hapus dari favorit' : 'Simpan ke favorit',
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? Colors.redAccent : null,
                ),
                onPressed: _loadedGame == null
                    ? null
                    : () => _toggleFavorite(_loadedGame!),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<Game>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            final error = snapshot.error;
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
                      error is ApiException
                          ? error.message
                          : 'Terjadi kesalahan yang tidak terduga.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: _retry,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            );
          }
          return _buildContent(snapshot.data!);
        },
      ),
    );
  }

  Widget _buildContent(Game game) {
    final colorScheme = Theme.of(context).colorScheme;
    final images =
        game.screenshots.isNotEmpty ? game.screenshots : [game.thumbnail];
    final sysReq = game.minimumSystemRequirements;

    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final isFav = AppState.instance.isFavorite(game.id);
        final note = AppState.instance.noteForGame(game.id);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(15),
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 190,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: images.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, i) => ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: SafeNetworkImage(
                        url: images[i],
                        width: 300,
                        height: 190,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  game.title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Chip(label: Text(game.genre)),
                    Chip(label: Text(game.platform)),
                    if (game.status.isNotEmpty)
                      Chip(
                        avatar: const Icon(
                          Icons.circle,
                          size: 10,
                          color: Colors.green,
                        ),
                        label: Text(game.status),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                _infoRow('Publisher', game.publisher),
                _infoRow('Developer', game.developer),
                _infoRow('Rilis', game.releaseDate),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: game.gameUrl.isEmpty
                          ? null
                          : () => _openExternalUrl(game.gameUrl),
                      icon: const Icon(Icons.open_in_new, size: 18),
                      label: const Text('Buka Situs Game'),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () => _toggleFavorite(game),
                      icon: Icon(
                        isFav ? Icons.favorite : Icons.favorite_border,
                        color: isFav ? Colors.redAccent : null,
                        size: 18,
                      ),
                      label: Text(isFav ? 'Favorit' : 'Simpan Favorit'),
                    ),
                    if (game.gameUrl.isNotEmpty)
                      OutlinedButton.icon(
                        onPressed: () => _copyLink(game.gameUrl),
                        icon: const Icon(Icons.copy, size: 18),
                        label: const Text('Salin Link'),
                      ),
                  ],
                ),
                const Divider(height: 28),
                const Text(
                  'Deskripsi Game',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  game.description.isNotEmpty
                      ? game.description
                      : game.shortDescription,
                  style: const TextStyle(fontSize: 14, height: 1.5),
                ),
                if (sysReq != null && sysReq.hasAnyValue) ...[
                  const Divider(height: 28),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colorScheme.outlineVariant),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Minimum System Requirements',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _infoRow('OS', sysReq.os),
                        _infoRow('Processor', sysReq.processor),
                        _infoRow('Memory', sysReq.memory),
                        _infoRow('Graphics', sysReq.graphics),
                        _infoRow('Storage', sysReq.storage),
                      ],
                    ),
                  ),
                ],
                const Divider(height: 28),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colorScheme.secondaryContainer.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Catatan & Rating Pribadi',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => _showNoteDialog(game, note),
                            icon: Icon(
                              note == null ? Icons.add : Icons.edit,
                              size: 18,
                            ),
                            label: Text(note == null ? 'Tambah' : 'Edit'),
                          ),
                        ],
                      ),
                      if (note == null)
                        Text(
                          'Belum ada catatan untuk game ini. Tekan Tambah untuk menulis ulasan singkatmu.',
                          style: TextStyle(
                            fontSize: 13,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        )
                      else ...[
                        Row(
                          children: List.generate(
                            5,
                            (i) => Icon(
                              i < note.rating ? Icons.star : Icons.star_border,
                              size: 18,
                              color: Colors.amber,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          note.note,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Center(
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_ios_new, size: 14),
                    label: const Text('Kembali ke daftar'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
