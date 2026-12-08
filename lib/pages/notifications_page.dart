import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/notification_item.dart';
import '../services/giveaway_service.dart';
import '../services/local_storage_service.dart';
import '../services/notification_service.dart';

/// Halaman Pusat Notifikasi & Pengingat Game.
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  static const routeName = '/notifications';

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final _giveawayService = GiveawayService();
  bool _checkingPromo = false;

  Future<void> _sendTestNotification() async {
    await NotificationService.instance.requestPermission();
    await NotificationService.instance.notify(
      title: 'Rekomendasi Game Gratis Hari Ini',
      body:
          'Cek katalog FreeToGame & tab Giveaway untuk klaim game gratis terbaru!',
      category: 'system',
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Notifikasi uji berhasil dikirim.')),
    );
  }

  Future<void> _scheduleReminder() async {
    await NotificationService.instance.scheduleReminder(
      delay: const Duration(seconds: 5),
      title: 'Waktunya Cek Katalog Game!',
      body: 'Ada game gratis & promo giveaway baru yang siap kamu jelajahi.',
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pengingat dijadwalkan untuk muncul dalam 5 detik.'),
      ),
    );
  }

  Future<void> _checkLatestPromo() async {
    setState(() => _checkingPromo = true);
    try {
      final list = await _giveawayService.fetchGiveaways(sortBy: 'date');
      if (!mounted) return;
      if (list.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Belum ada promo giveaway baru.')),
        );
        return;
      }
      final top = list.first;
      await NotificationService.instance.notify(
        title: 'Giveaway Aktif: ${top.title}',
        body:
            'Platform: ${top.platforms} • Nilai: ${top.worth}. Buka tab Giveaway untuk klaim!',
        category: 'giveaway',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Promo ditemukan: ${top.title}')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengecek promo: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _checkingPromo = false);
      }
    }
  }

  IconData _iconForCategory(String category) {
    switch (category) {
      case 'giveaway':
        return Icons.card_giftcard;
      case 'favorite':
        return Icons.favorite;
      case 'reminder':
        return Icons.alarm;
      default:
        return Icons.notifications_active;
    }
  }

  Color _colorForCategory(String category, ColorScheme scheme) {
    switch (category) {
      case 'giveaway':
        return Colors.green;
      case 'favorite':
        return Colors.redAccent;
      case 'reminder':
        return Colors.orange;
      default:
        return scheme.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pusat Notifikasi'),
        backgroundColor: colorScheme.inversePrimary,
        actions: [
          IconButton(
            tooltip: 'Tandai semua dibaca',
            icon: const Icon(Icons.done_all),
            onPressed: () {
              AppState.instance.markAllNotificationsRead();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Semua notifikasi ditandai sudah dibaca.'),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Hapus semua',
            icon: const Icon(Icons.delete_sweep_outlined),
            onPressed: () {
              AppState.instance.clearNotifications();
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: AppState.instance,
        builder: (context, _) {
          final items = AppState.instance.notifications;

          return Column(
            children: [
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: colorScheme.outlineVariant,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Aksi Cepat Notifikasi & Pengingat',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Status notifikasi sistem: ${AppState.instance.notificationsEnabled ? "Aktif" : "Nonaktif"}',
                      style: TextStyle(
                        fontSize: 12,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: _sendTestNotification,
                          icon: const Icon(Icons.send, size: 18),
                          label: const Text('Kirim Sekarang'),
                        ),
                        FilledButton.tonalIcon(
                          onPressed: _scheduleReminder,
                          icon: const Icon(Icons.timer_outlined, size: 18),
                          label: const Text('Pengingat 5 Detik'),
                        ),
                        OutlinedButton.icon(
                          onPressed: _checkingPromo ? null : _checkLatestPromo,
                          icon: _checkingPromo
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.card_giftcard, size: 18),
                          label: const Text('Cek Promo API'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.notifications_off_outlined,
                              size: 52,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(height: 10),
                            const Text('Belum ada riwayat notifikasi.'),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final NotificationItem item = items[index];
                          final accent =
                              _colorForCategory(item.category, colorScheme);
                          final timeLabel = DateFormat('dd MMM yyyy, HH:mm')
                              .format(item.createdAt);

                          return Card(
                            elevation: item.isRead ? 0 : 2,
                            color: item.isRead
                                ? colorScheme.surface
                                : colorScheme.primaryContainer
                                    .withValues(alpha: 0.35),
                            child: ListTile(
                              onTap: () => AppState.instance
                                  .markNotificationRead(item.id),
                              leading: CircleAvatar(
                                backgroundColor: accent.withValues(alpha: 0.15),
                                child: Icon(
                                  _iconForCategory(item.category),
                                  color: accent,
                                ),
                              ),
                              title: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.title,
                                      style: TextStyle(
                                        fontWeight: item.isRead
                                            ? FontWeight.w500
                                            : FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  if (!item.isRead)
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: colorScheme.primary,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                ],
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.body),
                                    const SizedBox(height: 4),
                                    Text(
                                      timeLabel,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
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
}
