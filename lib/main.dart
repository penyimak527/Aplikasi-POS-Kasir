import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'data/database/app_database.dart';
import 'data/database/database_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Database lokal dibuat dan diisi data contoh (seed) sebelum
  // aplikasi tampil, supaya Beranda/Kasir/Produk langsung berisi data.
  final database = AppDatabase();
  await database.seedIfEmpty();

  runApp(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(database)],
      child: const PosKasirApp(),
    ),
  );
}

class PosKasirApp extends ConsumerWidget {
  const PosKasirApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider).valueOrNull;

    return MaterialApp.router(
      title: 'POS KASIR',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode ?? ThemeMode.system,
      routerConfig: appRouter,
    );
  }
}
