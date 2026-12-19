import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/database_provider.dart';

/// Mode tema aplikasi. Dibaca dari tabel settings (kunci `tema`)
/// saat aplikasi dibuka, dan disimpan kembali setiap kali diubah
/// di Pengaturan.
class ThemeModeNotifier extends AsyncNotifier<ThemeMode> {
  @override
  Future<ThemeMode> build() async {
    final db = ref.watch(databaseProvider);
    final saved = await db.getSetting('tema');
    return switch (saved) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> setTheme(ThemeMode mode) async {
    state = AsyncData(mode);
    final db = ref.read(databaseProvider);
    await db.upsertSetting('tema', mode.name);
  }
}

final themeModeProvider =
    AsyncNotifierProvider<ThemeModeNotifier, ThemeMode>(
      ThemeModeNotifier.new,
    );
