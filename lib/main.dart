import 'package:flutter/material.dart';

import 'pages/detail_page.dart';
import 'pages/main_shell.dart';
import 'pages/notifications_page.dart';
import 'services/local_storage_service.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppState.instance.init();
  await NotificationService.instance.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF0081C9);

    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        return MaterialApp(
          title: 'Katalog Game Gratis',
          debugShowCheckedModeBanner: false,
          themeMode:
              AppState.instance.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: seed,
              brightness: Brightness.light,
            ),
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: seed,
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),
          initialRoute: MainShell.routeName,
          routes: {
            MainShell.routeName: (context) => const MainShell(),
            DetailPage.routeName: (context) => const DetailPage(),
            NotificationsPage.routeName: (context) => const NotificationsPage(),
          },
        );
      },
    );
  }
}
