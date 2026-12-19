import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_kasir/shared/widgets/pagination_controls.dart';

void main() {
  group('hitungTotalHalaman', () {
    test('0 item tetap 1 halaman', () {
      expect(hitungTotalHalaman(0, 10), 1);
    });
    test('10 item / 10 per halaman = 1 halaman', () {
      expect(hitungTotalHalaman(10, 10), 1);
    });
    test('11 item / 10 per halaman = 2 halaman', () {
      expect(hitungTotalHalaman(11, 10), 2);
    });
    test('19 item / 10 per halaman = 2 halaman', () {
      expect(hitungTotalHalaman(19, 10), 2);
    });
    test('19 item / 20 per halaman = 1 halaman', () {
      expect(hitungTotalHalaman(19, 20), 1);
    });
    test('30 item / 30 per halaman = 1 halaman', () {
      expect(hitungTotalHalaman(30, 30), 1);
    });
    test('31 item / 30 per halaman = 2 halaman', () {
      expect(hitungTotalHalaman(31, 30), 2);
    });
  });

  group('PaginationControls', () {
    Future<void> pumpControls(
      WidgetTester tester, {
      required int currentPage,
      required int totalPages,
      required int perPage,
      required ValueChanged<int> onPageChanged,
      required ValueChanged<int> onPerPageChanged,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PaginationControls(
              currentPage: currentPage,
              totalPages: totalPages,
              onPageChanged: onPageChanged,
              perPage: perPage,
              onPerPageChanged: onPerPageChanged,
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }

    testWidgets('menampilkan tombol nomor 1..3 dan dropdown per halaman', (
      tester,
    ) async {
      await pumpControls(
        tester,
        currentPage: 1,
        totalPages: 3,
        perPage: 10,
        onPageChanged: (_) {},
        onPerPageChanged: (_) {},
      );
      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.byType(DropdownButton<int>), findsOneWidget);
      expect(find.text('10'), findsOneWidget);
      await tester.pumpWidget(Container());
      await tester.pump(const Duration(milliseconds: 100));
    });

    testWidgets('ketuk nomor halaman memanggil onPageChanged', (tester) async {
      var halaman = 0;
      await pumpControls(
        tester,
        currentPage: 1,
        totalPages: 3,
        perPage: 10,
        onPageChanged: (page) => halaman = page,
        onPerPageChanged: (_) {},
      );
      await tester.tap(find.text('2'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(halaman, 2);
      await tester.pumpWidget(Container());
      await tester.pump(const Duration(milliseconds: 100));
    });

    testWidgets('ganti per halaman ke 20 memanggil onPerPageChanged', (
      tester,
    ) async {
      var perHalaman = 0;
      await pumpControls(
        tester,
        currentPage: 1,
        totalPages: 3,
        perPage: 10,
        onPageChanged: (_) {},
        onPerPageChanged: (value) => perHalaman = value,
      );
      await tester.tap(find.byType(DropdownButton<int>));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('20').last);
      await tester.pump(const Duration(milliseconds: 100));
      expect(perHalaman, 20);
      await tester.pumpWidget(Container());
      await tester.pump(const Duration(milliseconds: 100));
    });

    testWidgets('halaman sangat banyak menampilkan jendela + elipsis', (
      tester,
    ) async {
      await pumpControls(
        tester,
        currentPage: 10,
        totalPages: 20,
        perPage: 10,
        onPageChanged: (_) {},
        onPerPageChanged: (_) {},
      );
      // Halaman pertama dan terakhir selalu terlihat.
      expect(find.text('1'), findsOneWidget);
      expect(find.text('20'), findsOneWidget);
      // '10' muncul dua kali: tombol halaman 10 + nilai dropdown.
      expect(find.text('10'), findsNWidgets(2));
      // Jendela di sekitar halaman aktif.
      expect(find.text('8'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);
      // Di luar jendela tidak ditampilkan, diganti elipsis.
      expect(find.text('5'), findsNothing);
      expect(find.text('…'), findsWidgets);
      await tester.pumpWidget(Container());
      await tester.pump(const Duration(milliseconds: 100));
    });
  });
}
