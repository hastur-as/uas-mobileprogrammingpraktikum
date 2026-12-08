import 'package:flutter/material.dart';

import '../pages/notifications_page.dart';
import '../services/local_storage_service.dart';

/// Tombol lonceng AppBar dengan badge jumlah notifikasi belum dibaca.
class NotificationBellButton extends StatelessWidget {
  const NotificationBellButton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final unread = AppState.instance.unreadNotificationCount;
        return IconButton(
          tooltip: 'Pusat Notifikasi',
          onPressed: () {
            Navigator.pushNamed(context, NotificationsPage.routeName);
          },
          icon: Badge(
            isLabelVisible: unread > 0,
            label: Text(unread > 99 ? '99+' : '$unread'),
            child: const Icon(Icons.notifications_outlined),
          ),
        );
      },
    );
  }
}
