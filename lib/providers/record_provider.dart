import 'package:flutter/material.dart';
import '../models/calc_record.dart';
import '../services/database_service.dart';

class RecordProvider extends ChangeNotifier {
  final _db = DatabaseService.instance;

  List<CalcRecord> _items = [];
  bool _loading = false;
  String? _error;

  List<CalcRecord> get items => List.unmodifiable(_items);
  bool get loading => _loading;
  String? get error => _error;

  // Muat data (menampilkan loading dan error)
  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _items = await _db.getAll();
    } catch (e) {
      _error = 'Gagal memuat data.\n$e';
    }
    _loading = false;
    notifyListeners();
  }

  // Ambil ulang data setelah tambah/ubah/hapus, tanpa layar loading
  Future<void> _refresh() async {
    _items = await _db.getAll();
    notifyListeners();
  }

  Future<bool> add(CalcRecord record) async {
    try {
      await _db.insert(record);
      await _refresh();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> update(CalcRecord record) async {
    try {
      await _db.update(record);
      await _refresh();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> remove(int id) async {
    try {
      await _db.delete(id);
      await _refresh();
      return true;
    } catch (_) {
      return false;
    }
  }
}