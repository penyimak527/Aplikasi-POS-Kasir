import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';
import '../../data/database/database_provider.dart';

/// Form tambah / edit kontak (Pelanggan atau Supplier).
/// Wajib: Nama. Telepon, alamat, dan catatan opsional.
class ContactFormPage extends ConsumerStatefulWidget {
  const ContactFormPage({
    super.key,
    required this.jenis,
    this.customer,
    this.supplier,
  });

  /// 'pelanggan' atau 'supplier'.
  final String jenis;

  /// Terisi saat edit pelanggan; null saat tambah baru.
  final Customer? customer;

  /// Terisi saat edit supplier; null saat tambah baru.
  final Supplier? supplier;

  @override
  ConsumerState<ContactFormPage> createState() => _ContactFormPageState();
}

class _ContactFormPageState extends ConsumerState<ContactFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaController;
  late final TextEditingController _teleponController;
  late final TextEditingController _alamatController;
  late final TextEditingController _catatanController;
  bool _menyimpan = false;

  bool get _isPelanggan => widget.jenis == 'pelanggan';
  bool get _isEdit =>
      widget.customer != null || widget.supplier != null;

  @override
  void initState() {
    super.initState();
    final nama = widget.customer?.nama ?? widget.supplier?.nama ?? '';
    final telepon =
        widget.customer?.telepon ?? widget.supplier?.telepon ?? '';
    final alamat = widget.customer?.alamat ?? widget.supplier?.alamat ?? '';
    final catatan =
        widget.customer?.catatan ?? widget.supplier?.catatan ?? '';
    _namaController = TextEditingController(text: nama);
    _teleponController = TextEditingController(text: telepon);
    _alamatController = TextEditingController(text: alamat);
    _catatanController = TextEditingController(text: catatan);
  }

  @override
  void dispose() {
    _namaController.dispose();
    _teleponController.dispose();
    _alamatController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  String? _opsional(TextEditingController controller) {
    final teks = controller.text.trim();
    return teks.isEmpty ? null : teks;
  }

  @override
  Widget build(BuildContext context) {
    final judul = _isEdit
        ? 'Edit ${_isPelanggan ? 'Pelanggan' : 'Supplier'}'
        : 'Tambah ${_isPelanggan ? 'Pelanggan' : 'Supplier'}';
    return Scaffold(
      appBar: AppBar(title: Text(judul)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _namaController,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText:
                    'Nama ${_isPelanggan ? 'Pelanggan' : 'Supplier'} *',
                hintText: _isPelanggan
                    ? 'Contoh: Budi Santoso'
                    : 'Contoh: Supplier Sembako Jaya',
                prefixIcon: const Icon(Icons.person_outlined),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nama wajib diisi.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _teleponController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Telepon',
                hintText: 'Opsional',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _alamatController,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Alamat',
                hintText: 'Opsional',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _catatanController,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Catatan',
                hintText: 'Opsional',
                prefixIcon: Icon(Icons.note_outlined),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _menyimpan ? null : _simpan,
              child: _menyimpan
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(_isEdit ? 'Simpan Perubahan' : 'Simpan Kontak'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _menyimpan = true);
    final db = ref.read(databaseProvider);
    try {
      if (_isPelanggan) {
        if (widget.customer == null) {
          await db.insertCustomer(
            nama: _namaController.text,
            telepon: _opsional(_teleponController),
            alamat: _opsional(_alamatController),
            catatan: _opsional(_catatanController),
          );
        } else {
          await db.updateCustomer(
            id: widget.customer!.id,
            nama: _namaController.text,
            telepon: _opsional(_teleponController),
            alamat: _opsional(_alamatController),
            catatan: _opsional(_catatanController),
          );
        }
      } else {
        if (widget.supplier == null) {
          await db.insertSupplier(
            nama: _namaController.text,
            telepon: _opsional(_teleponController),
            alamat: _opsional(_alamatController),
            catatan: _opsional(_catatanController),
          );
        } else {
          await db.updateSupplier(
            id: widget.supplier!.id,
            nama: _namaController.text,
            telepon: _opsional(_teleponController),
            alamat: _opsional(_alamatController),
            catatan: _opsional(_catatanController),
          );
        }
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Kontak tersimpan.')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _menyimpan = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan kontak: $e')),
        );
      }
    }
  }
}
