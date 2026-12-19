import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';
import '../../data/database/database_provider.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/pagination_controls.dart';
import 'contact_form_page.dart';

/// Kontak: satu halaman dua tab (Pelanggan / Supplier) dari tabel
/// `customers` / `suppliers`. Pelanggan yang dibuat otomatis dari
/// Kasir kredit muncul di sini. Tambah/edit lewat form; hapus hanya
/// bila kontak belum pernah dipakai transaksi (supaya riwayat
/// tetap utuh).
class KontakPage extends ConsumerStatefulWidget {
  const KontakPage({super.key});

  @override
  ConsumerState<KontakPage> createState() => _KontakPageState();
}

class _KontakPageState extends ConsumerState<KontakPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  String _query = '';
  int _halamanPelanggan = 1;
  int _halamanSupplier = 1;
  int _perHalaman = 10;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _bukaForm({Customer? customer, Supplier? supplier}) {
    final isPelanggan = _tabController.index == 0;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ContactFormPage(
          jenis: isPelanggan ? 'pelanggan' : 'supplier',
          customer: customer,
          supplier: supplier,
        ),
      ),
    );
  }

  Future<void> _hapus({Customer? customer, Supplier? supplier}) async {
    final nama = customer?.nama ?? supplier?.nama ?? '';
    final isPelanggan = customer != null;
    final yakin = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus kontak?'),
        content: Text(
          '$nama akan dihapus. Kontak yang sudah dipakai di '
          'transaksi tidak bisa dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true) return;
    try {
      final db = ref.read(databaseProvider);
      final pelanggan = customer;
      final pemasok = supplier;
      if (isPelanggan && pelanggan != null) {
        await db.deleteCustomer(pelanggan.id);
      } else if (pemasok != null) {
        await db.deleteSupplier(pemasok.id);
      }
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Kontak dihapus.')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Gagal menghapus: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final customersAsync = ref.watch(customersProvider);
    final suppliersAsync = ref.watch(suppliersProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kontak'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Pelanggan'),
            Tab(text: 'Supplier'),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Cari nama / telepon...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) => setState(() {
                _query = value;
                _halamanPelanggan = 1;
                _halamanSupplier = 1;
              }),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _DaftarKontak<Customer>(
                  asyncValue: customersAsync,
                  query: _query,
                  currentPage: _halamanPelanggan,
                  perPage: _perHalaman,
                  onPageChanged: (page) =>
                      setState(() => _halamanPelanggan = page),
                  onPerPageChanged: (value) => setState(() {
                    _perHalaman = value;
                    _halamanPelanggan = 1;
                    _halamanSupplier = 1;
                  }),
                  emptyIcon: Icons.person_outlined,
                  emptyTitle: 'Belum ada pelanggan',
                  emptyMessage:
                      'Pelanggan dari penjualan kredit akan muncul di sini. '
                      'Tambahkan pelanggan baru dengan tombol +.',
                  onTap: (c) => _bukaForm(customer: c),
                  onDelete: (c) => _hapus(customer: c),
                ),
                _DaftarKontak<Supplier>(
                  asyncValue: suppliersAsync,
                  query: _query,
                  currentPage: _halamanSupplier,
                  perPage: _perHalaman,
                  onPageChanged: (page) =>
                      setState(() => _halamanSupplier = page),
                  onPerPageChanged: (value) => setState(() {
                    _perHalaman = value;
                    _halamanPelanggan = 1;
                    _halamanSupplier = 1;
                  }),
                  emptyIcon: Icons.local_shipping_outlined,
                  emptyTitle: 'Belum ada supplier',
                  emptyMessage:
                      'Supplier dari pembelian akan muncul di sini. '
                      'Tambahkan supplier baru dengan tombol +.',
                  onTap: (s) => _bukaForm(supplier: s),
                  onDelete: (s) => _hapus(supplier: s),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _bukaForm(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Kontak'),
      ),
    );
  }
}

class _DaftarKontak<T> extends StatelessWidget {
  const _DaftarKontak({
    required this.asyncValue,
    required this.query,
    required this.currentPage,
    required this.perPage,
    required this.onPageChanged,
    required this.onPerPageChanged,
    required this.emptyIcon,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.onTap,
    required this.onDelete,
  });

  final AsyncValue<List<T>> asyncValue;
  final String query;
  final int currentPage;
  final int perPage;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<int> onPerPageChanged;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptyMessage;
  final void Function(T item) onTap;
  final void Function(T item) onDelete;

  String _nama(T item) =>
      item is Customer ? item.nama : (item as Supplier).nama;
  String? _telepon(T item) =>
      item is Customer ? item.telepon : (item as Supplier).telepon;
  String? _alamat(T item) =>
      item is Customer ? item.alamat : (item as Supplier).alamat;

  @override
  Widget build(BuildContext context) {
    return asyncValue.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('Gagal memuat kontak: $error')),
      data: (items) {
        final q = query.toLowerCase();
        final tersaring = items.where((item) {
          if (q.isEmpty) return true;
          return _nama(item).toLowerCase().contains(q) ||
              (_telepon(item) ?? '').toLowerCase().contains(q);
        }).toList();
        if (tersaring.isEmpty) {
          return EmptyState(
            icon: emptyIcon,
            title: emptyTitle,
            message: emptyMessage,
          );
        }
        final totalHalaman = hitungTotalHalaman(tersaring.length, perPage);
        final halamanAktif = currentPage.clamp(1, totalHalaman);
        final tampil = tersaring
            .skip((halamanAktif - 1) * perPage)
            .take(perPage)
            .toList();
        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: tampil.length,
                itemBuilder: (context, index) {
                  final item = tampil[index];
                  final telepon = _telepon(item);
                  final alamat = _alamat(item);
                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    child: ListTile(
                      leading: const Icon(Icons.person_outlined),
                      title: Text(_nama(item)),
                      subtitle: Text(
                        [
                          if (telepon != null && telepon.isNotEmpty) telepon,
                          if (alamat != null && alamat.isNotEmpty) alamat,
                        ].join(' • ').ifEmpty('Tidak ada telepon/alamat'),
                      ),
                      trailing: IconButton(
                        tooltip: 'Hapus kontak',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => onDelete(item),
                      ),
                      onTap: () => onTap(item),
                    ),
                  );
                },
              ),
            ),
            // Padding bawah supaya kontrol tidak tertutup
            // FloatingActionButton di kanan bawah.
            Padding(
              padding: const EdgeInsets.only(bottom: 72),
              child: PaginationControls(
                currentPage: halamanAktif,
                totalPages: totalHalaman,
                onPageChanged: onPageChanged,
                perPage: perPage,
                onPerPageChanged: onPerPageChanged,
              ),
            ),
          ],
        );
      },
    );
  }
}

extension on String {
  String ifEmpty(String pengganti) => isEmpty ? pengganti : this;
}
