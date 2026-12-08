import 'package:flutter/material.dart';

import '../services/local_storage_service.dart';
import '../services/location_service.dart';
import '../services/notification_service.dart';
import '../widgets/notification_bell_button.dart';
import 'notifications_page.dart';

/// Halaman baru: Preferensi Aplikasi, Deteksi Lokasi/Region GPS, Pengaturan Notifikasi, dan Ringkasan UAS.
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _locationService = LocationService();
  bool _detectingLocation = false;
  String? _locationError;

  Future<void> _detectLocation() async {
    setState(() {
      _detectingLocation = true;
      _locationError = null;
    });

    try {
      final result = await _locationService.detectLocation();
      await AppState.instance.saveLocation(
        label: result.displayLabel,
        region: result.recommendedRegion,
        coordinates: result.coordinatesText,
      );
      await NotificationService.instance.notify(
        title: 'Lokasi & Region Server Diperbarui',
        body:
            'Lokasi: ${result.displayLabel} • Rekomendasi Server: ${result.recommendedRegion}',
        category: 'system',
        showSystemNotification: false,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lokasi terdeteksi: ${result.displayLabel}'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _locationError = e.toString().replaceAll('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() => _detectingLocation = false);
      }
    }
  }

  Future<void> _toggleNotifications(bool enabled) async {
    if (enabled) {
      await NotificationService.instance.requestPermission();
    }
    await AppState.instance.setNotificationsEnabled(enabled);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          enabled
              ? 'Notifikasi lokal diaktifkan.'
              : 'Notifikasi lokal dinonaktifkan.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surfaceContainerLowest,
      appBar: AppBar(
        title: const Text('Preferensi & Lokasi'),
        backgroundColor: colorScheme.inversePrimary,
        actions: const [
          NotificationBellButton(),
        ],
      ),
      body: ListenableBuilder(
        listenable: AppState.instance,
        builder: (context, _) {
          final state = AppState.instance;

          return ListView(
            padding: const EdgeInsets.all(14),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.location_on, color: colorScheme.primary),
                          const SizedBox(width: 8),
                          const Text(
                            'Lokasi & Rekomendasi Server',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Gunakan GPS perangkat untuk mendeteksi wilayah dan menampilkan rekomendasi server game terdekat.',
                        style: TextStyle(
                          fontSize: 13,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (_locationError != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Text(
                            _locationError!,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                      if (state.locationLabel != null) ...[
                        _kvRow('Wilayah', state.locationLabel!),
                        _kvRow(
                          'Koordinat',
                          state.coordinatesText ?? '-',
                        ),
                        _kvRow(
                          'Server Saran',
                          state.recommendedRegion ?? '-',
                        ),
                        const SizedBox(height: 10),
                      ],
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed:
                              _detectingLocation ? null : _detectLocation,
                          icon: _detectingLocation
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.my_location),
                          label: Text(
                            _detectingLocation
                                ? 'Mendeteksi lokasi...'
                                : 'Deteksi Lokasi Saat Ini',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: const Icon(Icons.dark_mode_outlined),
                      title: const Text('Mode Gelap (Dark Mode)'),
                      subtitle: const Text(
                        'Mengubah tema tampilan aplikasi secara langsung',
                      ),
                      value: state.isDarkMode,
                      onChanged: (val) => AppState.instance.setDarkMode(val),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary:
                          const Icon(Icons.notifications_active_outlined),
                      title: const Text('Notifikasi Lokal Android'),
                      subtitle: const Text(
                        'Aktifkan notifikasi sistem untuk pengingat & promo',
                      ),
                      value: state.notificationsEnabled,
                      onChanged: _toggleNotifications,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.notifications_none),
                      title: const Text('Buka Pusat Notifikasi & Uji Alarm'),
                      subtitle: Text(
                        '${state.notifications.length} riwayat (${state.unreadNotificationCount} belum dibaca)',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          NotificationsPage.routeName,
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Ringkasan Pengembangan UTS → UAS',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _bullet(
                        'Halaman baru: Giveaway & Promo Game (API GamerPower), Favorit & Catatan (CRUD), Pusat Notifikasi, serta Preferensi & Lokasi GPS.',
                      ),
                      _bullet(
                        'Filter dinamis tambahan di Beranda: Platform (All/PC/Browser), Pengurutan (Relevansi/Terbaru/Populer/A-Z), Pull-to-Refresh, dan Pilih Game Acak.',
                      ),
                      _bullet(
                        'Informasi detail diperluas: Badge Status, Minimum System Requirements, tombol buka/salin tautan game, favorit, dan catatan/rating pribadi.',
                      ),
                      _bullet(
                        'Notifikasi: Notifikasi lokal Android (instan & terjadwal) plus pusat riwayat notifikasi dengan badge unread.',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _kvRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _bullet(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('•  '),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}
