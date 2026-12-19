import 'package:flutter_test/flutter_test.dart';
import 'package:pos_kasir/core/utils/format_rupiah.dart';

void main() {
  test('formatRupiah memformat nominal integer ke Rupiah', () {
    expect(formatRupiah(0), 'Rp 0');
    expect(formatRupiah(5000), 'Rp 5.000');
    expect(formatRupiah(3560000), 'Rp 3.560.000');
  });

  test('formatJumlah menghilangkan ,0 untuk bilangan bulat', () {
    expect(formatJumlah(45), '45');
    expect(formatJumlah(2.5), '2.5');
  });
}
