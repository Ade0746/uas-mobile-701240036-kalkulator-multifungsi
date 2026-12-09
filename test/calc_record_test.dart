import 'package:flutter_test/flutter_test.dart';
import 'package:kalkulator_multifungsi/models/calc_record.dart';

void main() {
  group('CalcRecord', () {
    final date = DateTime(2026, 12, 9, 10, 30);

    test('toMap menghasilkan data yang benar', () {
      final record = CalcRecord(
        id: 1,
        type: 'BMI',
        title: 'Hitung BMI',
        detail: 'Berat 65 kg, tinggi 170 cm',
        result: '22.5 (Normal)',
        note: 'cek rutin',
        createdAt: date,
      );

      final map = record.toMap();

      expect(map['id'], 1);
      expect(map['type'], 'BMI');
      expect(map['title'], 'Hitung BMI');
      expect(map['result'], '22.5 (Normal)');
      expect(map['created_at'], date.toIso8601String());
    });

    test('fromMap mengembalikan objek yang sama dengan toMap', () {
      final original = CalcRecord(
        id: 7,
        type: 'Diskon',
        title: 'Hitung diskon',
        detail: 'Harga Rp 200.000, diskon 25%',
        result: 'Rp 150.000',
        note: '',
        createdAt: date,
      );

      final restored = CalcRecord.fromMap(original.toMap());

      expect(restored.id, original.id);
      expect(restored.type, original.type);
      expect(restored.title, original.title);
      expect(restored.detail, original.detail);
      expect(restored.result, original.result);
      expect(restored.note, original.note);
      expect(restored.createdAt, original.createdAt);
    });

    test('id bernilai null untuk catatan yang belum disimpan', () {
      final record = CalcRecord(
        type: 'Kalkulator',
        title: 'Hitung: 2+3',
        result: '5',
        createdAt: date,
      );

      expect(record.id, isNull);
      expect(record.toMap()['id'], isNull);
    });

    test('daftar jenis memuat semua jenis yang dipakai aplikasi', () {
      expect(
        CalcRecord.types,
        containsAll(['Kalkulator', 'Konversi', 'BMI', 'Diskon', 'Lainnya']),
      );
    });
  });
}