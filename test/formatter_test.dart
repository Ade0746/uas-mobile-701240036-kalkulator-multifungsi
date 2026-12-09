import 'package:flutter_test/flutter_test.dart';
import 'package:kalkulator_multifungsi/utils/formatter.dart';

void main() {
  group('formatRupiah', () {
    test('memakai titik sebagai pemisah ribuan', () {
      expect(formatRupiah(1500000), 'Rp 1.500.000');
    });

    test('angka di bawah seribu tanpa titik', () {
      expect(formatRupiah(750), 'Rp 750');
    });

    test('nol', () {
      expect(formatRupiah(0), 'Rp 0');
    });

    test('desimal dibulatkan', () {
      expect(formatRupiah(1999.6), 'Rp 2.000');
    });
  });

  group('formatDate', () {
    test('format dd/MM/yyyy HH:mm', () {
      expect(formatDate(DateTime(2026, 12, 9, 14, 5)), '09/12/2026 14:05');
    });

    test('menambah nol di depan untuk angka satu digit', () {
      expect(formatDate(DateTime(2026, 1, 2, 3, 4)), '02/01/2026 03:04');
    });
  });
}