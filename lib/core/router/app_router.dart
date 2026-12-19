import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/home_page.dart';
import '../../features/hutang/hutang_page.dart';
import '../../features/kasir/kasir_page.dart';
import '../../features/keuangan/keuangan_page.dart';
import '../../features/kontak/kontak_page.dart';
import '../../features/laporan/laporan_page.dart';
import '../../features/menu/menu_page.dart';
import '../../features/menu/settings_page.dart';
import '../../features/pembelian/pembelian_page.dart';
import '../../features/produk/produk_page.dart';
import '../../features/produksi/produksi_page.dart';
import '../../features/retur/retur_page.dart';
import '../../features/stok/stok_page.dart';
import '../../features/transaksi/transaksi_page.dart';

/// Navigasi aplikasi: GoRouter dengan bottom navigation 5 menu.
/// Sub-halaman Menu tinggal di cabang Menu, jadi bottom navigation
/// tetap terlihat saat membuka Stok, Laporan, Pengaturan, dll.
final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return ScaffoldWithNavBar(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/', builder: (context, state) => const HomePage()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/kasir',
              builder: (context, state) => const KasirPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/produk',
              builder: (context, state) => const ProdukPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/transaksi',
              builder: (context, state) => const TransaksiPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/menu',
              builder: (context, state) => const MenuPage(),
              routes: [
                GoRoute(
                  path: 'stok',
                  builder: (context, state) => const StokPage(),
                ),
                GoRoute(
                  path: 'pembelian',
                  builder: (context, state) => const PembelianPage(),
                ),
                GoRoute(
                  path: 'produksi',
                  builder: (context, state) => const ProduksiPage(),
                ),
                GoRoute(
                  path: 'retur',
                  builder: (context, state) => const ReturPage(),
                ),
                GoRoute(
                  path: 'hutang',
                  builder: (context, state) => const HutangPage(),
                ),
                GoRoute(
                  path: 'kontak',
                  builder: (context, state) => const KontakPage(),
                ),
                GoRoute(
                  path: 'keuangan',
                  builder: (context, state) => const KeuanganPage(),
                ),
                GoRoute(
                  path: 'laporan',
                  builder: (context, state) => const LaporanPage(),
                ),
                GoRoute(
                  path: 'pengaturan',
                  builder: (context, state) => const SettingsPage(),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);

class ScaffoldWithNavBar extends StatelessWidget {
  const ScaffoldWithNavBar({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: navigationShell.goBranch,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.point_of_sale_outlined),
            selectedIcon: Icon(Icons.point_of_sale),
            label: 'Kasir',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Produk',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Transaksi',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view),
            label: 'Menu',
          ),
        ],
      ),
    );
  }
}
