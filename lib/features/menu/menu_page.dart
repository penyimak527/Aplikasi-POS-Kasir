import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Menu: grid semua fitur lain, sesuai konsep Tahap 1.
class MenuPage extends StatelessWidget {
  const MenuPage({super.key});

  static const _items = [
    _MenuItem('Stok', Icons.inventory_2_outlined, '/menu/stok'),
    _MenuItem('Pembelian', Icons.local_shipping_outlined, '/menu/pembelian'),
    _MenuItem('Produksi', Icons.bakery_dining_outlined, '/menu/produksi'),
    _MenuItem('Retur Penjualan', Icons.undo_outlined, '/menu/retur'),
    _MenuItem('Hutang & Piutang', Icons.account_balance_wallet_outlined, '/menu/hutang'),
    _MenuItem('Kontak', Icons.contacts_outlined, '/menu/kontak'),
    _MenuItem('Keuangan', Icons.savings_outlined, '/menu/keuangan'),
    _MenuItem('Laporan', Icons.bar_chart_outlined, '/menu/laporan'),
    _MenuItem('Pengaturan', Icons.settings_outlined, '/menu/pengaturan'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Menu'),
            Text(
              'Toko Serba Ada',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.normal),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.0,
            ),
            itemCount: _items.length,
            itemBuilder: (context, index) {
              final item = _items[index];
              return Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => context.go(item.route),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(item.icon, size: 32),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          item.label,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.storefront_outlined, size: 40),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'POS KASIR',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'Satu aplikasi kasir untuk berbagai jenis usaha. '
                          'Retail, produksi, makanan & minuman, produk dan jasa.',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuItem {
  const _MenuItem(this.label, this.icon, this.route);

  final String label;
  final IconData icon;
  final String route;
}
