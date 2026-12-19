import 'package:flutter_test/flutter_test.dart';
import 'package:pos_kasir/core/utils/uang_input.dart';

void main() {
  group('formatRupiahPlain', () {
    test('100000 tampil sebagai 100.000', () {
      expect(formatRupiahPlain(100000), '100.000');
    });

    test('angka kecil tanpa pemisah', () {
      expect(formatRupiahPlain(500), '500');
      expect(formatRupiahPlain(0), '0');
    });

    test('jutaan memakai dua pemisah', () {
      expect(formatRupiahPlain(3560000), '3.560.000');
    });
  });

  group('parseRupiahInput', () {
    test('teks berformat kembali ke angka biasa', () {
      expect(parseRupiahInput('100.000'), 100000);
      expect(parseRupiahInput('3.560.000'), 3560000);
    });

    test('teks kosong dan bukan angka jadi 0', () {
      expect(parseRupiahInput(''), 0);
      expect(parseRupiahInput('Rp 10.000'), 10000);
    });
  });

  group('RupiahInputFormatter', () {
    final formatter = RupiahInputFormatter();

    TextEditingValue format(String teks) {
      return formatter.formatEditUpdate(
        const TextEditingValue(),
        TextEditingValue(text: teks),
      );
    }

    test('mengetik 100000 langsung tampil 100.000', () {
      expect(format('100000').text, '100.000');
    });

    test('teks kosong tetap kosong', () {
      expect(format('').text, '');
    });

    test('kursor diletakkan di akhir teks', () {
      final hasil = format('10000');
      expect(hasil.text, '10.000');
      expect(hasil.selection.baseOffset, 6);
    });
  });
}
