# POS KASIR

Aplikasi kasir Android sederhana untuk berbagai jenis usaha: retail, toko
kelontong, minimarket, grosir, makanan dan minuman, produk buatan sendiri,
maupun produk dan jasa.

Dibangun dengan Flutter + Dart, Material Design 3, Riverpod, GoRouter,
dan SQLite + Drift (database lokal, offline-first). Bahasa Indonesia,
mata uang Rupiah.

> Status: **Selesai Tahap 7** — pengujian, optimasi, build APK.
> Semua 7 tahap selesai. Versi aplikasi **1.0.0+1**.

## Batch perbaikan 27 Nov 2026 (16 item, dari masukan Bos setelah mengetes di HP)

- **Skema database v5** (dari v4): kolom baru `nama_snapshot` di
  `purchase_items`, `return_items`, `purchase_return_items`,
  `productions`, dan `stock_movements` — riwayat pembelian, retur,
  produksi, dan stok kini menyimpan nama produk saat transaksi
  terjadi. Tabel `productions` juga mendapat kolom nullable
  `kedaluwarsa` (tanggal kedaluwarsa hasil produksi, dicatat di
  riwayat saja, tanpa peringatan). Migrasi v4→v5 mengisi
  `nama_snapshot` dari nama produk yang masih ada (`'Produk
  dihapus'` bila produknya sudah tidak ada).
- **Hapus produk:** produk/barang/jasa kini bisa dihapus permanen
  — barang hanya bila stoknya 0, jasa kapan saja. Riwayat tetap
  utuh berkat `nama_snapshot` (transaksi tidak menjadi null).
  Tombol "Hapus Produk" ada di form edit produk, di samping
  "Nonaktifkan Produk" yang tetap ada.
- **Instalasi baru kosong:** `seedIfEmpty()` tidak lagi mengisi
  kategori/produk/user/supplier contoh. Yang tetap dibuat bila
  belum ada: akun kas "Kas" (saldo 0) dan pengaturan default
  (nama toko "Toko Serba Ada", tema system). Empty state di Kasir,
  Beranda, form produk (kategori kosong), dan daftar-daftar sudah
  ditangani.
- **Lembar pembayaran (Kasir):** urutan field kini nama pelanggan,
  no telp, alamat, metode pembayaran, total pembayaran, uang
  diterima, kembalian. Data pelanggan opsional (nama tampil
  default, sisanya kosong); bila nama yang diketik punya
  piutang, jumlahnya ditampilkan. No telp/alamat tersimpan ke
  data pelanggan. Kartu Transfer menulis "Nama: Zak" (bukan
  "a.n. Zak").
- **Keranjang & retur — input angka:** jumlah item keranjang,
  retur pembelian, dan retur penjualan kini diketik langsung
  (bukan tombol −/+). Batas tetap ditegakkan: keranjang ≤ stok
  (kecuali jasa), retur ≤ jumlah yang masih bisa diretur.
- **Form Produksi:** urutan Produk, Jumlah Hasil Produksi, Total
  Biaya, Tanggal Produksi, + field opsional Tanggal Kedaluwarsa.
- **Stok Opname:** "Sesuaikan"/"Penyesuaian" diganti "Stok Opname"
  (tombol, judul form, label riwayat).
- **Form Produk:** field Stok menjadi readonly (hanya tampil);
  stok masuk hanya lewat Pembelian, Stok Opname, atau Produksi.
  Stok Minimum tetap bisa diisi. Kategori kosong bisa ditambah
  langsung dari form.
- **Pemilih produk di form:** hanya tampil 5 produk awal + kolom
  "cari produk" (Stok Masuk/Keluar/Opname, Pembelian, Produksi).
- **Format uang:** nilai yang diisi otomatis ke field uang kini
  ikut diformat (mis. Harga Beli "5.000", jumlah Lunasi "47.500").
- **Beranda:** lonceng membuka halaman Stok (produk menipis).
  Kartu Produk Terlaris/Stok Menipis/Transaksi Terakhir tampil
  maks 5 data; tombol "Lihat Selengkapnya": Terlaris tanpa tombol,
  Stok Menipis → Produk, Transaksi Terakhir → Transaksi. Kartu
  "Pengeluaran Hari Ini" dan "Estimasi Keuntungan" kini dihitung
  dari data asli (sebelumnya hardcoded Rp 0).
- **Hutang & Piutang:** tab menjadi "Hutang Pembelian" dan
  "Piutang Pelanggan". Dialog pembayaran dibuat lebih besar,
  urutan field Nominal, Kembalian, Metode, Akun Kas/Bank, Tanggal
  (default hari ini, bisa diubah), Catatan. Kembalian tampil
  otomatis bila nominal > sisa. Nominal boleh lebih besar dari
  sisa — yang dicatat sebagai pembayaran adalah sebesar sisa
  (hutang/piutang lunas, kas bergerak sebesar sisa).
- **Paginasi:** daftar memakai nomor halaman 1, 2, 3, dst dengan
  pilihan 10/20/30 per halaman — di Produk, Transaksi, Stok,
  Riwayat Pembelian, Produksi, Retur, Hutang Piutang, Kontak,
  Supplier, dan Keuangan.
- Test: 168 test lolos (sebelumnya 96).

## Yang sudah ada (Tahap 3)

- **Migrasi import:** semua `package:material_ui/material_ui.dart`
  kembali ke `package:flutter/material.dart` standar, dan dependensi
  `material_ui` dihapus dari `pubspec.yaml`. Catatan: Flutter 3.50
  menandai `flutter/material.dart` sebagai deprecated (info-level,
  18 peringatan `deprecated_member_use` di `flutter analyze`, tanpa
  error/warning) dan menyarankan `material_ui`. Migrasi tetap dilakukan
  sesuai keputusan, dan aplikasi berfungsi normal.
- **Produk:** form tambah/edit produk (Nama, Jenis, Kategori, Satuan,
  Harga Modal, Harga Jual, Stok, Stok Minimum, Kode/Barcode, Status
  Aktif) dengan validasi field wajib (Nama, Jenis, Satuan, Harga Jual).
  Jasa tanpa stok. Produk bisa dinonaktifkan (tidak dihapus, supaya
  riwayat penjualan tetap utuh). Foto produk **belum** didukung —
  form menampilkan placeholder yang jelas.
- **Kasir:** cari produk (nama/kode), chip kategori dari database,
  grid produk, keranjang (tambah/kurangi jumlah, hapus, kosongkan)
  dengan batas stok (kecuali jasa), total otomatis.
- **Scan barcode:** tombol scan membuka halaman scanner kamera
  (`mobile_scanner`) plus input kode manual sebagai cadangan.
  Scan kamera **belum diuji di perangkat nyata** (hanya ditulis dan
  dianalisis di VM); input kode manual sudah bisa dipakai. Form produk
  juga punya tombol scan untuk mengisi Kode/Barcode otomatis.
- **Pembayaran (fitur pembayaran v1, 20 Nov 2026):** diskon opsional,
  pelanggan opsional (dibuat otomatis bila nama baru), metode Tunai /
  Transfer / QRIS / Kredit. Nominal diterima wajib untuk Tunai,
  Transfer, dan QRIS (terisi otomatis sebesar total, bisa diubah;
  kurang dari total ditolak); untuk Kredit nominal berarti uang muka
  (boleh 0) dan mengurangi sisa piutang. Tunai: kembalian otomatis +
  tombol cepat (Uang Pas, 10rb, 20rb, 50rb, 100rb). Transfer/QRIS:
  tampilkan rekening / gambar QRIS + total, lalu kasir menekan
  "Sudah Dibayar" setelah mengecek mutasi. QRIS manual: kasir yang
  mengonfirmasi, tidak dianggap terverifikasi otomatis.
- **Pengaturan Metode Pembayaran (fitur pembayaran v1):** tiap metode
  (kecuali Tunai yang selalu tersedia) bisa dinyalakan/dimatikan;
  gambar QRIS toko bisa di-upload sekali (opsional, disimpan di
  penyimpanan aplikasi); daftar rekening Transfer bisa ditambah,
  diubah, diaktifkan/dinonaktifkan, dan dihapus (opsional). Bila
  gambar/rekening belum diatur, Kasir tetap bisa dipakai — yang
  tampil hanya total bayar.
- **Import produk dari Excel (fitur pembayaran v1):** tombol download
  template `.xlsx` dan tombol import di menu Produk. Baris yang salah
  dilaporkan (nomor baris + alasan), baris benar tetap masuk;
  duplikat (Kode/Barcode atau nama) dilewati dan dilaporkan. File
  Excel hanya dibaca — tidak disimpan ke aplikasi.
- **Format uang:** semua kolom Rupiah (Uang Diterima, Diskon, Harga
  Jual, Harga Modal, Harga Beli, Jumlah, Saldo Awal, dan sejenisnya)
  tampil dengan pemisah ribuan saat mengetik (`100000` → `100.000`).
  Nilai yang disimpan tetap angka biasa.
- **Penyimpanan transaksi (atomik, Drift transaction):** nomor nota
  `TRX-YYMMDD-XXXX`, `sale_items` menyimpan snapshot nama + harga,
  stok berkurang (kecuali jasa) + riwayat stok, saldo Kas bertambah
  untuk tunai (+ riwayat kas), piutang dibuat untuk kredit.
- **Struk:** tampil otomatis setelah bayar, bisa dibagikan sebagai
  teks (`share_plus`, fallback salin ke clipboard) dan dilihat lagi
  dari detail transaksi.
- **Riwayat penjualan (Transaksi):** daftar penjualan terbaru dulu,
  pencarian nomor/metode, filter status (Semua/Selesai/Batal), detail
  transaksi, lihat struk lagi, dan batalkan transaksi (status batal,
  stok dikembalikan, saldo kas dikurangi bila tunai, piutang ditandai
  batal, tercatat di riwayat stok/kas).
- **Beranda** kini memakai data nyata: Penjualan Hari Ini (total +
  jumlah transaksi), Produk Terlaris dari penjualan selesai, dan
  Transaksi Terakhir (5 terbaru).
- Test: 23 test lolos (sebelumnya 6) — logika keranjang, penjualan
  (stok, snapshot harga, kas, piutang, pembatalan, struk), dan widget
  form produk (validasi, jenis Jasa).

## Yang sudah ada (Tahap 4)

- **Stok:** halaman Stok (Menu) dengan tab Stok Barang dan Riwayat.
  Daftar stok barang (kecuali jasa) dengan badge **Menipis** bila stok
  <= stok minimum; form Stok Masuk, Stok Keluar, dan Penyesuaian Stok
  (pilih produk, jumlah, alasan/catatan). Setiap perubahan stok tercatat
  di `stock_movements` (stok sebelum/sesudah, referensi, catatan) dan
  berjalan atomik. Stok keluar yang melebihi stok ditolak; jasa tidak
  bisa diubah stoknya.
- **Pembelian:** form Pembelian Baru (pilih supplier dari database +
  tambah supplier cepat bila belum ada, tanggal, tambah beberapa produk
  + jumlah + harga beli, total otomatis, Tunai/Kredit). Barang langsung
  diterima: stok bertambah + riwayat stok, harga modal produk mengikuti
  harga beli terakhir. Tunai: saldo Kas berkurang. Kredit: otomatis
  menjadi hutang supplier (tabel `debts`, status Belum Lunas). Nomor
  pembelian `BLJ-YYMMDD-XXXX`. Daftar pembelian ada di Menu Pembelian
  dan tab Pembelian di Transaksi, lengkap dengan detail.
- **Retur pembelian:** dari detail pembelian, pilih barang + jumlah
  (dibatasi sisa yang masih bisa diretur) + alasan. Stok berkurang +
  riwayat stok, hutang berkurang bila pembelian kredit, kas bertambah
  bila pembelian tunai. Tersimpan di tabel baru `purchase_returns` +
  `purchase_return_items` (skema database v2, migrasi otomatis untuk
  instalasi lama).
- **Produksi sederhana:** form Produksi Baru (pilih produk jenis Produk
  Buatan Sendiri, jumlah, tanggal, total biaya opsional). Stok produk
  jadi bertambah + riwayat produksi (`PRD-YYMMDD-XXXX`) + riwayat stok;
  bila biaya diisi, harga modal = total biaya / jumlah. **Bahan baku
  tidak dikurangi** di tahap ini, sesuai konsep.
- **Retur penjualan:** dari detail transaksi penjualan, pilih barang +
  jumlah (dibatasi sisa yang masih bisa diretur, dihitung dari
  `sale_items` dikurangi retur sebelumnya) + alasan + kondisi tiap
  barang (Layak Jual / Rusak). Layak jual: stok kembali + riwayat stok;
  rusak: hanya tercatat di retur, tidak kembali ke stok. Uang kembali:
  kas berkurang bila penjualan tunai, piutang berkurang bila penjualan
  kredit. Transaksi asli tetap tersimpan; bila seluruh item diretur,
  status penjualan menjadi **Diretur** (terlihat di detail dan filter
  Transaksi). Tersimpan di `returns` + `return_items` secara atomik.
- **Data contoh:** seed kini juga menambahkan 2 supplier
  (Supplier Sembako Jaya, Distributor Minuman ABC).
- Test: 40 test lolos (sebelumnya 23) — 17 test baru di
  `test/stage4_test.dart` untuk penyesuaian stok, pembelian
  (tunai/kredit), produksi, retur penjualan, dan retur pembelian.

## Yang sudah ada (Tahap 5)

- **Hutang & Piutang:** halaman dua tab (Hutang / Piutang) dari tabel
  `debts` + `debt_payments`. Kartu tiap hutang/piutang: nama
  supplier/pelanggan, total, sudah dibayar, sisa (dihitung otomatis),
  jatuh tempo (bila ada), status Lunas/Belum Lunas/Batal, plus ringkasan
  total sisa di atas daftar. Aksi: bayar/terima sebagian, lunasi,
  riwayat pembayaran.
- **Bayar hutang / terima piutang (atomik):** `payDebt()` mencatat
  pembayaran, memperbarui sudah dibayar/sisa/status, dan mencatat
  riwayat kas sekaligus (bayar hutang → kas berkurang; terima piutang
  → kas bertambah). Pembayaran melebihi sisa atau ke hutang yang sudah
  lunas ditolak. Bila hutang pembelian lunas, status bayar pembelian
  ikut menjadi Lunas. Akun kas/bank dan metode (Tunai/Transfer/QRIS)
  bisa dipilih di dialog pembayaran.
- **Pembayaran lama tidak bisa diubah/dihapus** (tidak ada metode
  edit/hapus pembayaran, sesuai konsep). Koreksi dilakukan dengan
  mencatat pembayaran baru dengan catatan yang jelas; dialog riwayat
  menampilkan penjelasan ini. Fitur pembatalan pembayaran yang
  tercatat **belum dibuat** di Tahap 5.
- **Kontak:** halaman dua tab (Pelanggan / Supplier) dari tabel
  `customers`/`suppliers`, dengan pencarian nama/telepon. Form
  tambah/edit: Nama wajib, telepon/alamat/catatan opsional.
  Pelanggan yang dibuat otomatis dari Kasir kredit muncul di sini.
  **Hapus hanya bila belum pernah dipakai transaksi** (penjualan,
  pembelian, hutang, atau piutang) — bila sudah dipakai, hapus
  ditolak supaya riwayat tetap utuh. Tidak ada penonaktifan kontak.
- **Keuangan:** halaman 4 tab — Kas/Bank, Pemasukan, Pengeluaran,
  Riwayat.
  - Kas/Bank: daftar akun kas/bank + saldo, total saldo semua akun,
    tambah akun baru (nama wajib, unik, saldo awal ≥ 0).
  - Pemasukan Lainnya: form akun, kategori (Lainnya, Penjualan Lain,
    Modal Pemilik, Bunga Bank), jumlah, tanggal, catatan.
  - Pengeluaran: form akun, kategori (Listrik, Sewa, Bahan Baku,
    Gaji, Lainnya), jumlah, tanggal, catatan.
  - Riwayat: seluruh pergerakan kas dari `cash_movements` (termasuk
    penjualan, pembelian, retur, bayar hutang, terima piutang) dengan
    saldo berjalan (total semua akun).
- **Tidak ada pencatatan ganda:** form Pemasukan/Pengeluaran hanya
  untuk pencatatan manual. Penjualan tunai, pembelian tunai, retur,
  pembatalan, bayar hutang, dan terima piutang sudah mencatat kas di
  metodenya masing-masing dan tidak boleh dicatat lagi lewat form ini
  (ditulis jelas di UI dan di komentar `recordCashMovement()`).
- **Saldo kas boleh negatif (keputusan Tahap 5):** perilaku dari
  Tahap 3–4 dipertahankan — pembayaran hutang dan pengeluaran tetap
  bisa disimpan walau saldo akun tidak mencukupi. UI menampilkan
  peringatan oranye bila saldo akun tidak mencukupi (di dialog bayar
  hutang dan form pengeluaran) dan saldo negatif ditandai merah di
  halaman Kas/Bank. Tidak ada penolakan transaksi karena saldo.
- **Perubahan kecil lain:** `insertSupplier()` kini menerima catatan;
  retur pembelian yang melunasi hutang kini ikut mengubah status
  bayar pembelian menjadi Lunas (sebelumnya hanya status hutang).
- Test: 55 test lolos (sebelumnya 40) — 15 test baru di
  `test/stage5_test.dart` untuk bayar hutang/piutang (sebagian,
  lunas, melebihi sisa, saldo kas), kontak (tambah/edit/hapus
  yang dipakai vs belum dipakai), dan keuangan (tambah akun,
  pemasukan, pengeluaran, saldo negatif, riwayat kas).

## Yang sudah ada (Tahap 6)

- **Skema database v3:** kolom baru `harga_modal` di `sale_items`
  sebagai snapshot harga modal produk saat penjualan terjadi.
  `createSale()` mengisi snapshot ini dari harga modal produk
  (0 bila tanpa produk/jasa). Migrasi otomatis dari v2 ke v3
  untuk instalasi lama (`m.addColumn`); penjualan lama sebelum
  Tahap 6 mendapat nilai 0 — lihat batasan di rumus Keuntungan.
- **Laporan (Menu → Laporan):** filter periode Hari Ini / Minggu
  Ini (mulai Senin) / Bulan Ini / Tahun Ini / Rentang Tanggal
  (date picker). 8 jenis laporan: Penjualan, Pembelian, Retur,
  Stok, Hutang, Piutang, Keuntungan, Kas. Setiap laporan
  menampilkan ringkasan angka dulu, baru tabel detail.
  - Penjualan: hanya yang berstatus Selesai (batal dan yang sudah
    diretur penuh tidak dihitung).
  - Retur: retur penjualan + retur pembelian.
  - Stok/Hutang/Piutang: kondisi saat ini, bukan per periode
    (tabelnya tidak menyimpan riwayat per tanggal); ditulis jelas
    di halaman laporan.
  - Kas: uang masuk/keluar periode + saldo kas saat ini (total
    semua akun).
- **Rumus Keuntungan:**
  ```
  Keuntungan = Penjualan Bruto (subtotal penjualan selesai)
               − HPP (harga modal snapshot × jumlah)
               − Diskon
               − Retur Penjualan (periode yang sama)
               − Pengeluaran manual (periode yang sama)
  ```
  Pengeluaran yang dihitung hanya pencatatan manual lewat
  Keuangan (kategori Listrik, Sewa, Bahan Baku, Gaji, Lainnya).
  Pembelian tunai, bayar hutang, dan retur TIDAK dihitung lagi
  sebagai pengeluaran supaya tidak tercatat ganda (pembelian
  sudah tercermin lewat HPP saat barangnya terjual).
  **Batasan jujur:** penjualan yang dibuat sebelum Tahap 6 tidak
  punya snapshot harga modal (HPP 0), sehingga keuntungannya
  tampak lebih besar dari seharusnya. Penjualan baru sudah benar.
- **Ekspor PDF dan Excel:** tombol di AppBar Laporan. File PDF
  (paket `pdf`) dan XLSX (paket `excel`) dibuat dari laporan yang
  sedang ditampilkan, disimpan ke folder sementara, lalu dibagikan
  lewat `share_plus`. Diuji lewat test: PDF terbentuk, tidak
  kosong, diawali `%PDF`; XLSX terbentuk, tidak kosong, diawali
  `PK` (ZIP). Nama file `laporan-<jenis>-YYYYMMDD.pdf/xlsx`.
- **Barcode:** scan di Kasir sudah terhubung sejak Tahap 3
  (tombol scan → halaman scanner kamera `mobile_scanner` +
  input kode manual sebagai cadangan) dan tidak diubah di Tahap 6.
  Yang baru: kode/barcode produk tampil di subtitle tiap produk
  di daftar Produk, dan ketuk lama produk membuka dialog detail
  kode/barcode (kode besar + tombol Salin Kode). Produk tanpa kode
  menampilkan penjelasan dan cara menambahkannya lewat Edit Produk.
- **Printer & Struk (Pengaturan → Struk & Printer):** pengaturan
  nama printer, ukuran kertas 58mm/80mm, dan tampilkan header
  toko di struk — tersimpan di tabel `settings`. Profil toko
  (nama, alamat, telepon) kini bisa diedit dari Pengaturan dan
  tampil di header struk (struk setelah bayar dan Lihat Struk di
  detail transaksi memakai pengaturan ini). Tombol "Pratinjau &
  Cetak Struk" menampilkan contoh struk sesuai pengaturan.
  **Pencetakan nyata via Bluetooth/thermal BELUM tersedia:**
  tidak ada pustaka printer thermal yang terpasang dan belum bisa
  diuji di VM — tombol Cetak menampilkan pratinjau + pesan jujur
  ini, bukan klaim cetak berhasil.
- **Backup & Restore (Pengaturan → Backup & Restore):**
  - Backup: file database (`pos_kasir.sqlite`) disalin ke folder
    Unduhan (bila tersedia) atau folder dokumen dengan nama
    `pos-kasir-backup-YYYYMMDD-HHmmss.db`, lalu dibagikan lewat
    `share_plus`. Logika salin file diuji lewat test (file
    terbentuk, ukuran > 0, isi sama).
  - Restore: pilih file `.db`/`.sqlite` lewat file picker,
    konfirmasi, database ditutup, file database ditimpa file
    backup, lalu pengguna diminta menutup dan membuka lagi
    aplikasi. **Restore penuh belum diuji di VM** (butuh restart
    aplikasi dan file database nyata); logika salin filenya sudah
    diuji.
- Test: 70 test lolos (sebelumnya 55) — 15 test baru di
  `test/stage6_test.dart` untuk snapshot harga modal, rentang
  periode, laporan penjualan/keuntungan/stok/kas/kosong, ekspor
  PDF/Excel, dan logika backup/restore.

## Yang sudah ada (Tahap 7)

- **Pengujian akhir:** `flutter analyze` bersih dari error/warning —
  tersisa 35 info-level `deprecated_member_use`, semuanya untuk
  `package:flutter/material.dart` (termasuk 1 di test) yang sengaja
  dipertahankan sesuai keputusan. `flutter test`: **70/70 lolos**,
  tidak ada test yang dihapus.
- **Versi aplikasi:** naik dari 0.6.0+1 menjadi **1.0.0+1**.
- **Perbaikan kecil:** `RadioListTile` di form Pembelian yang masih
  memakai `groupValue`/`onChanged` lama diganti ke pola `RadioGroup`
  (sama seperti di Kasir dan Pengaturan), sehingga 4 info berkurang.
- **Kode mati dihapus:** `lib/shared/widgets/placeholder_page.dart`
  dihapus — tidak ada satu pun halaman yang memakainya; semua menu di
  aplikasi mengarah ke halaman nyata, bukan placeholder.
- **Dependensi:** `cupertino_icons` sempat dihapus karena tidak
  dipakai langsung di kode, tapi build memberi warning font
  `CupertinoIcons` hilang (framework/go_router mereferensikan
  font family-nya), jadi paket ini **dikembalikan** ke `pubspec.yaml`
  dengan komentar penjelas.
- **Nama aplikasi di HP:** label Android diubah dari `pos_kasir`
  menjadi **POS KASIR** (`AndroidManifest.xml`), supaya nama yang
  tampil di launcher HP benar.
- **APK Android:** **berhasil dibuat di VM ini** — lihat
  "Cara build APK" di bawah.
  - File: `build/app/outputs/flutter-apk/app-release.apk`
  - Ukuran: 81.275.151 byte (±81,3 MB)
  - Versi: 1.0.0 (versionCode 1), package `id.zkprojects.pos_kasir`,
    compileSdk 36, label "POS KASIR"
  - SHA1: `85dc007faeaba1f9a1c02ade60126fa9727a48f0`
  - Dibuat: 20 Nov 2026, 12.56 WIB

## Yang belum ada (Tahap 7)

_Tidak ada lagi — Tahap 7 adalah tahap terakhir. Yang tersisa hanya
batasan yang diketahui di bawah ini._

Batasan yang diketahui (final, setelah Tahap 7):
- Foto produk (belum ada picker foto).
- Scan barcode kamera (belum diuji di perangkat nyata; input kode
  manual tersedia; kode/barcode kini tampil di detail produk).
- Pencetakan Bluetooth/thermal belum tersedia (hanya pratinjau
  struk + pesan jujur; lihat Tahap 6 di atas).
- Restore database penuh belum diuji di VM (butuh restart
  aplikasi); logika salin file sudah diuji.
- Penjualan sebelum Tahap 6 tidak punya snapshot harga modal,
  sehingga HPP-nya 0 di laporan Keuntungan (lihat rumus di atas).
- Transfer/QRIS tidak ada verifikasi pembayaran otomatis — konfirmasi
  "Sudah Dibayar" dilakukan manual oleh kasir setelah mengecek mutasi.
- Pembayaran hutang/piutang yang salah catat tidak bisa dibatalkan
  atau dikoreksi lewat fitur khusus — koreksi hanya dengan mencatat
  pembayaran baru bercatatan (lihat di atas).
- Jatuh tempo hutang/piutang belum bisa diisi dari UI (kolom
  `jatuh_tempo` ada di database, tapi pembelian/penjualan kredit
  tidak mengisinya; tampil "tidak ada" bila kosong). Pengingat
  jatuh tempo belum ada.
- Saldo berjalan di tab Riwayat Kas dihitung dari total semua akun
  dan saldo awal yang tersirat dari pergerakan tercatat (bukan
  saldo awal tiap akun yang dicatat terpisah); bila akun dihapus
  atau saldo awal diubah manual, angka berjalan bisa bergeser.
- Akun kas/bank belum bisa diedit atau dihapus dari UI.
- Hutang/piutang tidak bisa dibuat manual dari UI (hanya dari
  pembelian/penjualan kredit).

## Cara menjalankan

### 1. Instal Flutter (sekali saja)

Flutter SDK sudah terpasang di VM ini di:

```
~/workspace/tools/flutter
```

Di komputer sendiri, unduh Flutter SDK stable dari
https://docs.flutter.dev/get-started/install, lalu tambahkan
folder `flutter/bin` ke PATH. Verifikasi:

```sh
flutter --version
flutter doctor
```

Versi yang dipakai di sini: **Flutter 3.50.1, Dart 3.14.0**
(channel stable).

### 2. Ambil dependensi

```sh
cd pos_kasir
flutter pub get
```

### 3. Jalankan aplikasi

```sh
flutter run
```

- **Di HP Android:** aktifkan USB Debugging di HP, sambungkan HP
  ke komputer dengan kabel USB (atau Wi-Fi debugging), lalu
  `flutter run`. Aplikasi akan terpasang dan berjalan di HP.
- **Di emulator Android:** buka Android Emulator dulu, lalu
  `flutter run`.
- **Di komputer (Linux):** `flutter run -d linux` — butuh toolchain
  C++ (clang, ninja, libgtk-3-dev).

### 4. Perintah pengembangan

```sh
flutter analyze            # cek lint/error (harus bersih)
flutter test               # jalankan test
dart run build_runner build --delete-conflicting-outputs
                           # generate ulang kode Drift kalau tabel diubah
```

### 5. Build APK Android (release)

**Hasil build di VM ini (20 Nov 2026, 12.56 WIB): berhasil.**

- File: `pos_kasir/build/app/outputs/flutter-apk/app-release.apk`
- Ukuran: 81.275.151 byte (±81,3 MB)
- Versi: 1.0.0 (versionCode 1), package `id.zkprojects.pos_kasir`,
  compileSdk 36, targetSdk 36, label "POS KASIR"
- SHA1: `85dc007faeaba1f9a1c02ade60126fa9727a48f0`
- APK ditandatangani dengan kunci debug (cukup untuk instal manual
  di HP sendiri; belum signing release untuk Play Store).

**Yang dipasang di VM untuk build ini (sekali saja, sudah ada):**
Flutter 3.50.1 di `~/workspace/tools/flutter`, JDK Temurin 17 di
`~/workspace/tools/jdk17`, Android SDK di
`~/workspace/tools/android-sdk` (cmdline-tools, platform android-35
dan android-36, build-tools 36.0.0, platform-tools 37.0.3, NDK
28.2.13676358, CMake 3.22.1), dan Gradle 9.5.0. Untuk build ulang
di VM yang sama, cukup:

```sh
cd pos_kasir
export PATH="$HOME/workspace/tools/flutter/bin:$HOME/workspace/tools/jdk17/bin:$PATH"
export JAVA_HOME=$HOME/workspace/tools/jdk17
export ANDROID_HOME=$HOME/workspace/tools/android-sdk
export GRADLE_USER_HOME=$HOME/.gradle
export JAVA_TOOL_OPTIONS="-Djava.net.preferIPv4Stack=true"
flutter build apk --release
```

Catatan: build di VM ini butuh proxy lokal mitmproxy di
`127.0.0.1:8892` (dijalankan dari `~/workspace/tools/mitm-venv`)
karena jaringan VM memblokir TLS Java tanpa ALPN — lihat
`~/.gradle/gradle.properties` untuk pengaturannya. Di komputer
biasa, proxy ini tidak diperlukan.

**Di komputer Bos sendiri (cara yang disarankan):**

1. Instal Android Studio dari
   https://developer.android.com/studio, lalu buka project
   `pos_kasir` di Android Studio.
2. Sambungkan HP Android (aktifkan USB Debugging) atau jalankan
   emulator.
3. Di Android Studio: **Build > Flutter > Build APK** (atau dari
   terminal di folder `pos_kasir`: `flutter build apk --release`).
4. APK hasil build ada di
   `build/app/outputs/flutter-apk/app-release.apk` — salin ke HP
   dan instal (izinkan "instal dari sumber tidak dikenal" bila
   diminta). APK ini ditandatangani dengan kunci debug, cukup
   untuk pemakaian sendiri; untuk Play Store perlu signing
   release sendiri (di luar Tahap 7).

## Struktur folder

```
lib/
  main.dart                 # titik masuk: buat DB, seed, ProviderScope
  core/
    router/app_router.dart  # GoRouter + bottom navigation 5 menu
    theme/app_theme.dart    # tema Light/Dark Material 3 (biru/indigo)
    theme/theme_provider.dart  # mode tema, tersimpan di tabel settings
    utils/format_rupiah.dart   # format Rp dan jumlah stok
    utils/format_tanggal.dart  # format tanggal/jam + cek hari ini
  data/
    database/app_database.dart       # 20 tabel Drift (skema v3) + seed + createSale/cancelSale + Tahap 4 (stok, pembelian, produksi, retur) + Tahap 5 (payDebt, kontak, kas) + Tahap 6 (snapshot harga_modal di sale_items)
    database/database_provider.dart  # provider Riverpod untuk DB
  features/
    home/home_page.dart     # dashboard Beranda (data penjualan nyata)
    kasir/kasir_page.dart   # Kasir: cari, grid, keranjang, bayar
    kasir/cart.dart         # logika keranjang murni (bisa diuji unit)
    kasir/kasir_provider.dart  # state keranjang (Riverpod)
    kasir/payment_sheet.dart   # lembar pembayaran + validasi
    kasir/barcode_scanner_page.dart  # scan kamera + input kode manual
    kasir/receipt.dart      # teks struk + bagikan/salin
    produk/produk_page.dart # daftar produk + tab jenis + dialog
                            #   kode/barcode (ketuk lama)
    produk/product_form_page.dart  # form tambah/edit produk
    transaksi/transaksi_page.dart  # riwayat penjualan + pembelian + retur
    transaksi/sale_detail_page.dart  # detail, struk, retur, batalkan
    stok/stok_page.dart     # daftar stok + badge Menipis + riwayat stok
    stok/stock_adjust_page.dart  # form stok masuk/keluar/penyesuaian
    pembelian/pembelian_page.dart  # daftar pembelian
    pembelian/purchase_form_page.dart  # form pembelian + supplier cepat
    pembelian/purchase_detail_page.dart  # detail + retur pembelian
    pembelian/purchase_return_page.dart  # form retur pembelian
    produksi/produksi_page.dart  # daftar produksi
    produksi/production_form_page.dart  # form produksi sederhana
    retur/retur_page.dart   # daftar retur penjualan
    retur/retur_detail_page.dart  # detail retur penjualan
    retur/sale_return_form_page.dart  # form retur dari detail penjualan
    retur/retur_labels.dart  # label kondisi retur
    menu/menu_page.dart     # grid Menu
    menu/settings_page.dart # Pengaturan + ganti tema + profil toko
                            #   + printer & struk + backup & restore
    laporan/laporan_page.dart  # Laporan (8 jenis, filter periode,
                               #   ekspor PDF/Excel)
    laporan/report_service.dart  # logika laporan + rumus Keuntungan
    laporan/report_export.dart   # bangun bytes PDF (pdf) & XLSX (excel)
    menu/backup_service.dart     # backup & restore file database
    hutang/hutang_page.dart # Hutang & Piutang (2 tab, bayar, riwayat)
    kontak/kontak_page.dart # Kontak (2 tab Pelanggan/Supplier)
    kontak/contact_form_page.dart  # form tambah/edit kontak
    keuangan/keuangan_page.dart    # Keuangan (Kas/Bank, Pemasukan,
                                   #   Pengeluaran, Riwayat Kas)
    keuangan/cash_movement_form_page.dart  # form pemasukan/pengeluaran
    keuangan/kas_labels.dart       # label kategori kas + status hutang
  shared/
    widgets/empty_state.dart
test/
  format_rupiah_test.dart
  database_test.dart        # seed, stok menipis, simpan tema
  cart_test.dart            # keranjang: subtotal, diskon, stok, kembalian
  sales_test.dart           # penjualan: stok, snapshot, kas, piutang, batal, struk
  stage4_test.dart          # Tahap 4: stok, pembelian, produksi, retur penjualan/pembelian
  stage5_test.dart          # Tahap 5: bayar hutang/piutang, kontak, keuangan
  stage6_test.dart          # Tahap 6: snapshot harga modal, laporan,
                            #   ekspor PDF/Excel, backup/restore
  product_form_test.dart    # widget: validasi form + jenis Jasa
```

## Catatan

- Semua nominal Rupiah disimpan sebagai integer; kuantitas pecahan
  memakai desimal.
- Harga di item penjualan disimpan sebagai snapshot, jadi harga
  produk yang diedit belakangan tidak mengubah penjualan lama.
- Perubahan stok, penjualan, pembayaran, dan saldo harus dijalankan
  dalam database transaction (atomik) — lihat skema di
  `../konsep-ui-ux.md`.
