import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/game.dart';
import '../models/game_note.dart';
import '../models/screen_arguments.dart';
import '../services/local_storage_service.dart';
import '../widgets/game_item.dart';
import '../widgets/notification_bell_button.dart';
import 'detail_page.dart';

/// Halaman baru: Daftar Game Favorit & CRUD Catatan Pribadi Game.
class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  Future<void> _removeFavorite(Game game) async {
    await AppState.instance.toggleFavorite(game);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('${game.title} dihapus dari favorit.')),
      );
  }

  void _showNoteFormDialog({GameNote? existing}) {
    final titleController = TextEditingController(
      text: existing?.gameTitle ?? '',
    );
    final noteController = TextEditingController(text: existing?.note ?? '');
    int rating = existing?.rating ?? 5;
    final isEdit = existing != null;

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(isEdit ? 'Edit Catatan Game' : 'Tambah Catatan Game'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: titleController,
                      readOnly: isEdit,
                      decoration: const InputDecoration(
                        labelText: 'Nama Game',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text('Rating:'),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(5, (i) {
                          final star = i + 1;
                          return IconButton(
                            style: IconButton.styleFrom(
                              padding: const EdgeInsets.all(4),
                              minimumSize: const Size(36, 36),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            onPressed: () =>
                                setDialogState(() => rating = star),
                            icon: Icon(
                              star <= rating ? Icons.star : Icons.star_border,
                              color: Colors.amber,
                              size: 28,
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: noteController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Catatan / Review',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: () async {
                    final title = titleController.text.trim();
                    final note = noteController.text.trim();
                    if (title.isEmpty || note.isEmpty) {
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(
                          content: Text('Nama game dan catatan wajib diisi.'),
                        ),
                      );
                      return;
                    }
                    final gameId =
                        existing?.gameId ??
                        DateTime.now().millisecondsSinceEpoch;
                    await AppState.instance.upsertNote(
                      gameId: gameId,
                      gameTitle: title,
                      note: note,
                      rating: rating,
                    );
                    if (!dialogContext.mounted) return;
                    Navigator.pop(dialogContext);
                    if (!mounted) return;
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isEdit
                              ? 'Catatan berhasil diperbarui.'
                              : 'Catatan berhasil ditambahkan.',
                        ),
                      ),
                    );
                  },
                  child: Text(isEdit ? 'Update' : 'Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _confirmDeleteNote(GameNote note) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Catatan'),
        content: Text(
          'Apakah kamu yakin ingin menghapus catatan untuk "${note.gameTitle}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await AppState.instance.deleteNote(note.gameId);
              if (!dialogContext.mounted) return;
              Navigator.pop(dialogContext);
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Catatan game dihapus.')),
              );
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: colorScheme.surfaceContainerLowest,
        appBar: AppBar(
          title: const Text('Favorit & Catatan'),
          backgroundColor: colorScheme.inversePrimary,
          actions: const [NotificationBellButton()],
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.favorite_outline), text: 'Favorit'),
              Tab(icon: Icon(Icons.sticky_note_2_outlined), text: 'Catatan'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showNoteFormDialog(),
          icon: const Icon(Icons.note_add_outlined),
          label: const Text('Catatan Baru'),
        ),
        body: ListenableBuilder(
          listenable: AppState.instance,
          builder: (context, _) {
            final favorites = AppState.instance.favorites;
            final notes = AppState.instance.notes;

            return TabBarView(
              children: [
                favorites.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.favorite_border,
                                size: 56,
                                color: colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Belum ada game favorit.\nTekan ikon hati pada katalog atau halaman detail untuk menyimpannya.',
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: favorites.length,
                        itemBuilder: (context, index) {
                          final game = favorites[index];
                          return GameItem(
                            game: game,
                            isFavorite: true,
                            hasNote:
                                AppState.instance.noteForGame(game.id) != null,
                            onFavoriteTap: () => _removeFavorite(game),
                            onTap: () => Navigator.pushNamed(
                              context,
                              DetailPage.routeName,
                              arguments: ScreenArguments(game.id, game.title),
                            ),
                          );
                        },
                      ),
                notes.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.sticky_note_2_outlined,
                                size: 56,
                                color: colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Belum ada catatan game.\nTekan "Catatan Baru" atau tambahkan dari halaman detail game.',
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 84),
                        itemCount: notes.length,
                        itemBuilder: (context, index) {
                          final note = notes[index];
                          final dateLabel = DateFormat('dd MMM yyyy, HH:mm')
                              .format(note.updatedAt);
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          note.gameTitle,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      PopupMenuButton<String>(
                                        onSelected: (value) {
                                          if (value == 'edit') {
                                            _showNoteFormDialog(existing: note);
                                          } else if (value == 'delete') {
                                            _confirmDeleteNote(note);
                                          }
                                        },
                                        itemBuilder: (context) => const [
                                          PopupMenuItem(
                                            value: 'edit',
                                            child: Text('Edit'),
                                          ),
                                          PopupMenuItem(
                                            value: 'delete',
                                            child: Text('Hapus'),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  Row(
                                    children: List.generate(
                                      5,
                                      (i) => Icon(
                                        i < note.rating
                                            ? Icons.star
                                            : Icons.star_border,
                                        size: 18,
                                        color: Colors.amber,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    note.note,
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Diperbarui: $dateLabel',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ],
            );
          },
        ),
      ),
    );
  }
}
