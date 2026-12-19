import 'dart:ffi';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_kasir/data/database/app_database.dart';

import 'seed_contoh.dart';
import 'package:sqlite3/src/ffi/load_library.dart';

void main() {
  setUpAll(() {
    open.overrideForAll(() => DynamicLibrary.open('libsqlite3.so.0'));
  });

  late AppDatabase db;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await seedContoh(db);
  });

  tearDown(() async {
    await db.close();
  });

  Future<Product> produkByNama(String nama) async {
    final products = await db.select(db.products).get();
    return products.firstWhere((p) => p.nama == nama);
  }

  Future<int> kasSaldo() async {
    final akun = await (db.select(
      db.cashAccounts,
    )..where((a) => a.nama.equals('Kas'))).getSingle();
    return akun.saldo;
  }

  Future<Debt> hutangPertama() async {
    return (await db.select(db.debts).get()).firstWhere(
      (d) => d.tipe == 'hutang',
    );
  }

  Future<Debt> piutangPertama() async {
    return (await db.select(db.debts).get()).firstWhere(
      (d) => d.tipe == 'piutang',
    );
  }

  Future<int> buatHutang() async {
    final indomie = await produkByNama('Indomie Goreng');
    final supplier = (await db.select(db.suppliers).get()).firstWhere(
      (s) => s.nama == 'Supplier Sembako Jaya',
    );
    return db.createPurchase(
      items: [
        PurchaseItemInput(
          productId: indomie.id,
          jumlah: 10,
          hargaBeli: 2400,
        ),
      ],
      metode: 'kredit',
      supplierId: supplier.id,
    );
  }

  Future<int> buatPiutang() async {
    final roti = await produkByNama('Roti Coklat');
    return db.createSale(
      items: [
        SaleItemInput(
          productId: roti.id,
          nama: roti.nama,
          harga: roti.hargaJual,
          jumlah: 2,
        ),
      ],
      diskon: 0,
      metode: 'kredit',
      pelangganNama: 'Budi',
    );
  }

  group('bayar hutang', () {
    test('bayar sebagian mengurangi sisa dan kas, status tetap belum lunas',
        () async {
      await buatHutang();
      // Kas diisi dulu lewat pemasukan manual supaya saldonya jelas.
      final kas = await (db.select(
        db.cashAccounts,
      )..where((a) => a.nama.equals('Kas'))).getSingle();
      await db.recordCashMovement(
        akunId: kas.id,
        tipe: 'masuk',
        kategori: 'lainnya',
        jumlah: 50000,
        catatan: 'Modal awal',
      );
      expect(await kasSaldo(), 50000);

      final hutang = await hutangPertama();
      await db.payDebt(
        debtId: hutang.id,
        jumlah: 10000,
        metode: 'tunai',
      );

      final sesudah = await (db.select(
        db.debts,
      )..where((d) => d.id.equals(hutang.id))).getSingle();
      expect(sesudah.total, 24000);
      expect(sesudah.sudahDibayar, 10000);
      expect(sesudah.sisa, 14000);
      expect(sesudah.status, 'belum_lunas');
      expect(await kasSaldo(), 40000);

      final payments = await db.getDebtPayments(hutang.id);
      expect(payments.length, 1);
      expect(payments.first.jumlah, 10000);
      expect(payments.first.metode, 'tunai');

      final kasGerakan = await db.select(db.cashMovements).get();
      expect(kasGerakan.length, 2);
      expect(kasGerakan.last.tipe, 'keluar');
      expect(kasGerakan.last.kategori, 'bayar_hutang');
      expect(kasGerakan.last.jumlah, 10000);
    });

    test('lunasi hutang mengubah status dan statusBayar pembelian', () async {
      final purchaseId = await buatHutang();
      final hutang = await hutangPertama();
      await db.payDebt(debtId: hutang.id, jumlah: 24000, metode: 'tunai');

      final sesudah = await (db.select(
        db.debts,
      )..where((d) => d.id.equals(hutang.id))).getSingle();
      expect(sesudah.sisa, 0);
      expect(sesudah.sudahDibayar, 24000);
      expect(sesudah.status, 'lunas');

      final purchase = await (db.select(
        db.purchases,
      )..where((p) => p.id.equals(purchaseId))).getSingle();
      expect(purchase.statusBayar, 'lunas');
      // Saldo kas boleh negatif: kas awal 0 - 24000.
      expect(await kasSaldo(), -24000);
    });

    test('bayar melebihi sisa tercatat sebesar sisa dan melunasi hutang',
        () async {
      await buatHutang();
      final hutang = await hutangPertama();
      expect(
        () => db.payDebt(debtId: hutang.id, jumlah: 0),
        throwsStateError,
      );
      // Nominal 24001 > sisa 24000: tercatat 24000, hutang lunas,
      // kelebihan 1 hanya tampil sebagai kembalian di UI.
      await db.payDebt(debtId: hutang.id, jumlah: 24001);
      final sesudah = await (db.select(
        db.debts,
      )..where((d) => d.id.equals(hutang.id))).getSingle();
      expect(sesudah.sudahDibayar, 24000);
      expect(sesudah.sisa, 0);
      expect(sesudah.status, 'lunas');
      final payments = await db.getDebtPayments(hutang.id);
      expect(payments.length, 1);
      expect(payments.single.jumlah, 24000);
      // Kas bergerak sebesar sisa, bukan nominal yang diketik.
      expect(await kasSaldo(), -24000);
      // Bayar hutang yang sudah lunas tetap ditolak.
      expect(
        () => db.payDebt(debtId: hutang.id, jumlah: 1000),
        throwsStateError,
      );
    });
  });

  group('terima piutang', () {
    test('terima sebagian menambah kas dan mengurangi sisa piutang',
        () async {
      await buatPiutang();
      final piutang = await piutangPertama();
      expect(piutang.total, 10000);
      expect(piutang.sisa, 10000);

      await db.payDebt(
        debtId: piutang.id,
        jumlah: 4000,
        metode: 'transfer',
      );

      final sesudah = await (db.select(
        db.debts,
      )..where((d) => d.id.equals(piutang.id))).getSingle();
      expect(sesudah.sudahDibayar, 4000);
      expect(sesudah.sisa, 6000);
      expect(sesudah.status, 'belum_lunas');
      expect(await kasSaldo(), 4000);

      final payments = await db.getDebtPayments(piutang.id);
      expect(payments.length, 1);
      expect(payments.first.metode, 'transfer');
    });

    test('lunasi piutang mengubah status menjadi lunas', () async {
      await buatPiutang();
      final piutang = await piutangPertama();
      await db.payDebt(debtId: piutang.id, jumlah: 10000);
      final sesudah = await (db.select(
        db.debts,
      )..where((d) => d.id.equals(piutang.id))).getSingle();
      expect(sesudah.sisa, 0);
      expect(sesudah.status, 'lunas');
      expect(await kasSaldo(), 10000);
    });
  });

  group('kontak', () {
    test('pelanggan dari kasir kredit muncul di daftar pelanggan', () async {
      await buatPiutang();
      final pelanggan = await db.select(db.customers).get();
      expect(pelanggan.map((c) => c.nama), contains('Budi'));
    });

    test('tambah dan edit pelanggan, nama wajib', () async {
      final id = await db.insertCustomer(
        nama: 'Siti',
        telepon: '0812-0000-1111',
        alamat: 'Jl. Merdeka 1',
        catatan: 'Langganan',
      );
      var pelanggan = await (db.select(
        db.customers,
      )..where((c) => c.id.equals(id))).getSingle();
      expect(pelanggan.telepon, '0812-0000-1111');

      await db.updateCustomer(
        id: id,
        nama: 'Siti Aminah',
        telepon: '0812-9999-8888',
      );
      pelanggan = await (db.select(
        db.customers,
      )..where((c) => c.id.equals(id))).getSingle();
      expect(pelanggan.nama, 'Siti Aminah');
      expect(pelanggan.telepon, '0812-9999-8888');
      expect(pelanggan.alamat, isNull);

      expect(() => db.insertCustomer(nama: '  '), throwsStateError);
      expect(
        () => db.updateCustomer(id: id, nama: ''),
        throwsStateError,
      );
    });

    test('hapus pelanggan yang belum dipakai berhasil; yang dipakai ditolak',
        () async {
      final id = await db.insertCustomer(nama: 'Hapus Saya');
      await db.deleteCustomer(id);
      expect(await db.select(db.customers).get(), isEmpty);

      await buatPiutang();
      final budi = (await db.select(db.customers).get()).firstWhere(
        (c) => c.nama == 'Budi',
      );
      expect(() => db.deleteCustomer(budi.id), throwsStateError);
      expect(
        (await db.select(db.customers).get()).length,
        1,
      );
    });

    test('hapus supplier yang dipakai pembelian ditolak; yang baru bisa dihapus',
        () async {
      final baruId = await db.insertSupplier(nama: 'Supplier Baru');
      await db.deleteSupplier(baruId);
      expect(
        (await db.select(db.suppliers).get()).length,
        2, // hanya 2 seed
      );

      await buatHutang();
      final supplier = (await db.select(db.suppliers).get()).firstWhere(
        (s) => s.nama == 'Supplier Sembako Jaya',
      );
      expect(() => db.deleteSupplier(supplier.id), throwsStateError);

      await db.updateSupplier(
        id: supplier.id,
        nama: 'Supplier Sembako Jaya',
        telepon: '0812-1111-2222',
        catatan: 'Bayar tiap akhir bulan',
      );
      final sesudah = await (db.select(
        db.suppliers,
      )..where((s) => s.id.equals(supplier.id))).getSingle();
      expect(sesudah.telepon, '0812-1111-2222');
      expect(sesudah.catatan, 'Bayar tiap akhir bulan');
    });
  });

  group('keuangan', () {
    test('tambah akun bank dan tolak nama duplikat', () async {
      final id = await db.insertCashAccount(
        nama: 'Bank BCA',
        saldoAwal: 100000,
      );
      final akun = await (db.select(
        db.cashAccounts,
      )..where((a) => a.id.equals(id))).getSingle();
      expect(akun.nama, 'Bank BCA');
      expect(akun.saldo, 100000);

      expect(
        () => db.insertCashAccount(nama: 'Bank BCA'),
        throwsStateError,
      );
      expect(() => db.insertCashAccount(nama: 'Kas'), throwsStateError);
      expect(
        () => db.insertCashAccount(nama: 'Bank Baru', saldoAwal: -1),
        throwsStateError,
      );
    });

    test('pemasukan lainnya menambah saldo dan tercatat di riwayat kas',
        () async {
      final kas = await (db.select(
        db.cashAccounts,
      )..where((a) => a.nama.equals('Kas'))).getSingle();
      await db.recordCashMovement(
        akunId: kas.id,
        tipe: 'masuk',
        kategori: 'modal_pemilik',
        jumlah: 250000,
        catatan: 'Tambah modal',
      );
      expect(await kasSaldo(), 250000);
      final gerakan = await db.select(db.cashMovements).getSingle();
      expect(gerakan.tipe, 'masuk');
      expect(gerakan.kategori, 'modal_pemilik');
      expect(gerakan.jumlah, 250000);
      expect(gerakan.catatan, 'Tambah modal');
    });

    test('pengeluaran mengurangi saldo; saldo boleh negatif', () async {
      final kas = await (db.select(
        db.cashAccounts,
      )..where((a) => a.nama.equals('Kas'))).getSingle();
      await db.recordCashMovement(
        akunId: kas.id,
        tipe: 'keluar',
        kategori: 'listrik',
        jumlah: 150000,
        catatan: 'Listrik November',
      );
      expect(await kasSaldo(), -150000);
      final gerakan = await db.select(db.cashMovements).getSingle();
      expect(gerakan.tipe, 'keluar');
      expect(gerakan.kategori, 'listrik');
    });

    test('pengeluaran ke akun bank hanya mengubah saldo bank', () async {
      final bankId = await db.insertCashAccount(
        nama: 'Bank BCA',
        saldoAwal: 100000,
      );
      await db.recordCashMovement(
        akunId: bankId,
        tipe: 'keluar',
        kategori: 'sewa',
        jumlah: 40000,
        catatan: 'Sewa ruko',
      );
      final bank = await (db.select(
        db.cashAccounts,
      )..where((a) => a.id.equals(bankId))).getSingle();
      expect(bank.saldo, 60000);
      expect(await kasSaldo(), 0); // Kas tidak berubah
    });

    test('jumlah nol/negatif dan tipe tidak dikenal ditolak', () async {
      final kas = await (db.select(
        db.cashAccounts,
      )..where((a) => a.nama.equals('Kas'))).getSingle();
      expect(
        () => db.recordCashMovement(
          akunId: kas.id,
          tipe: 'masuk',
          jumlah: 0,
        ),
        throwsStateError,
      );
      expect(
        () => db.recordCashMovement(
          akunId: kas.id,
          tipe: 'pindah',
          jumlah: 1000,
        ),
        throwsStateError,
      );
      expect(await db.select(db.cashMovements).get(), isEmpty);
      expect(await kasSaldo(), 0);
    });

    test('riwayat kas lengkap: penjualan + pemasukan + pengeluaran berurutan',
        () async {
      final roti = await produkByNama('Roti Coklat');
      await db.createSale(
        items: [
          SaleItemInput(
            productId: roti.id,
            nama: roti.nama,
            harga: roti.hargaJual,
            jumlah: 2,
          ),
        ],
        diskon: 0,
        metode: 'tunai',
        uangDiterima: 10000,
      );
      final kas = await (db.select(
        db.cashAccounts,
      )..where((a) => a.nama.equals('Kas'))).getSingle();
      await db.recordCashMovement(
        akunId: kas.id,
        tipe: 'keluar',
        kategori: 'gaji',
        jumlah: 3000,
        catatan: 'Gaji kasir',
      );
      final gerakan = await db.select(db.cashMovements).get();
      expect(gerakan.length, 2);
      expect(gerakan.map((g) => g.kategori), ['penjualan', 'gaji']);
      expect(await kasSaldo(), 7000); // 10000 - 3000
    });
  });
}
