import 'package:flutter/material.dart';

/// Jumlah total halaman untuk [jumlahItem] dengan [perHalaman] item
/// per halaman. Minimal 1, termasuk bila [jumlahItem] 0.
int hitungTotalHalaman(int jumlahItem, int perHalaman) {
  if (perHalaman <= 0) return 1;
  if (jumlahItem <= 0) return 1;
  return (jumlahItem + perHalaman - 1) ~/ perHalaman;
}

/// Kontrol paginasi bersama: tombol nomor halaman (1, 2, 3, dst —
/// halaman aktif diberi penekanan visual) dengan tombol ‹ ›, plus
/// pilihan jumlah tampil per halaman [10, 20, 30].
///
/// [currentPage] 1-based. Bila halaman sangat banyak, hanya jendela
/// nomor di sekitar halaman aktif yang ditampilkan (halaman pertama
/// dan terakhir selalu terlihat, dipisah elipsis).
class PaginationControls extends StatelessWidget {
  const PaginationControls({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.onPageChanged,
    required this.perPage,
    required this.onPerPageChanged,
  });

  /// Halaman aktif, 1-based.
  final int currentPage;

  /// Jumlah total halaman (>= 1).
  final int totalPages;

  /// Dipanggil dengan nomor halaman baru (1-based) saat pengguna
  /// pindah halaman.
  final ValueChanged<int> onPageChanged;

  /// Jumlah item tampil per halaman saat ini.
  final int perPage;

  /// Dipanggil dengan nilai baru saat pengguna mengganti tampil
  /// per halaman.
  final ValueChanged<int> onPerPageChanged;

  /// Nomor halaman yang ditampilkan. `null` berarti elipsis (…).
  List<int?> _nomorTampil() {
    final total = totalPages < 1 ? 1 : totalPages;
    final aktif = currentPage.clamp(1, total);
    if (total <= 7) {
      return List<int?>.generate(total, (i) => i + 1);
    }
    final nomor = <int>{1, total};
    for (var p = aktif - 2; p <= aktif + 2; p++) {
      if (p > 1 && p < total) nomor.add(p);
    }
    final terurut = nomor.toList()..sort();
    final hasil = <int?>[];
    var sebelumnya = 0;
    for (final p in terurut) {
      if (p - sebelumnya > 1) hasil.add(null);
      hasil.add(p);
      sebelumnya = p;
    }
    return hasil;
  }

  @override
  Widget build(BuildContext context) {
    final total = totalPages < 1 ? 1 : totalPages;
    final aktif = currentPage.clamp(1, total);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    tooltip: 'Halaman sebelumnya',
                    onPressed: aktif > 1
                        ? () => onPageChanged(aktif - 1)
                        : null,
                  ),
                  for (final nomor in _nomorTampil())
                    if (nomor == null)
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 2),
                        child: Text('…'),
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: nomor == aktif
                            ? FilledButton(
                                // Halaman aktif: tetap bisa ditekan
                                // (no-op) supaya tampil penuh, bukan redup.
                                onPressed: () {},
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size(36, 36),
                                  padding: EdgeInsets.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text('$nomor'),
                              )
                            : OutlinedButton(
                                onPressed: () => onPageChanged(nomor),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(36, 36),
                                  padding: EdgeInsets.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text('$nomor'),
                              ),
                      ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    tooltip: 'Halaman berikutnya',
                    onPressed: aktif < total
                        ? () => onPageChanged(aktif + 1)
                        : null,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          const Text('Tampil:'),
          const SizedBox(width: 4),
          DropdownButton<int>(
            value: perPage,
            items: const [
              DropdownMenuItem(value: 10, child: Text('10')),
              DropdownMenuItem(value: 20, child: Text('20')),
              DropdownMenuItem(value: 30, child: Text('30')),
            ],
            onChanged: (value) {
              if (value != null) onPerPageChanged(value);
            },
          ),
        ],
      ),
    );
  }
}
