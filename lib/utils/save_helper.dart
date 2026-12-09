import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/calc_record.dart';
import '../providers/record_provider.dart';

// Menyimpan hasil perhitungan ke modul Catatan (SQLite)
Future<void> saveToRecords(
  BuildContext context, {
  required String type,
  required String title,
  required String detail,
  required String result,
}) async {
  final ok = await context.read<RecordProvider>().add(
        CalcRecord(
          type: type,
          title: title,
          detail: detail,
          result: result,
          createdAt: DateTime.now(),
        ),
      );
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(ok ? 'Disimpan ke Catatan' : 'Gagal menyimpan ke Catatan'),
    ),
  );
}