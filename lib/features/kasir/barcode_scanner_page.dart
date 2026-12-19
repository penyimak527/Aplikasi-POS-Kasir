import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// Halaman scan barcode dengan kamera.
/// Mengembalikan kode yang terbaca lewat `Navigator.pop` (String),
/// atau null bila dibatalkan.
///
/// Catatan: scan kamera memakai paket mobile_scanner dan butuh izin
/// kamera di perangkat. Fitur ini belum diuji di perangkat nyata
/// (hanya ditulis dan dianalisis di VM); sebagai cadangan, halaman
/// ini juga menyediakan input kode manual di bawah pratinjau kamera.
class BarcodeScannerPage extends StatefulWidget {
  const BarcodeScannerPage({super.key});

  @override
  State<BarcodeScannerPage> createState() => _BarcodeScannerPageState();
}

class _BarcodeScannerPageState extends State<BarcodeScannerPage> {
  final _kodeController = TextEditingController();
  bool _sudahDiproses = false;
  String? _errorKamera;

  @override
  void dispose() {
    _kodeController.dispose();
    super.dispose();
  }

  void _kembalikanKode(String kode) {
    if (_sudahDiproses) return;
    _sudahDiproses = true;
    Navigator.of(context).pop(kode.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan Barcode')),
      body: Column(
        children: [
          Expanded(
            child: _errorKamera != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.no_photography_outlined,
                            size: 48,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Kamera tidak bisa dibuka: $_errorKamera',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Gunakan input kode manual di bawah.',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                : MobileScanner(
                    onDetect: (capture) {
                      final kode = capture.barcodes.firstOrNull?.rawValue;
                      if (kode != null && kode.isNotEmpty) {
                        _kembalikanKode(kode);
                      }
                    },
                    onDetectError: (error, stackTrace) {
                      setState(() {
                        _errorKamera = error.toString();
                      });
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Atau masukkan kode secara manual:',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _kodeController,
                        decoration: const InputDecoration(
                          hintText: 'Kode / barcode produk',
                          prefixIcon: Icon(Icons.barcode_reader),
                        ),
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => _cariManual(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: _cariManual,
                      child: const Text('Cari'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _cariManual() {
    final kode = _kodeController.text.trim();
    if (kode.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan kode produk dulu.')),
      );
      return;
    }
    _kembalikanKode(kode);
  }
}
