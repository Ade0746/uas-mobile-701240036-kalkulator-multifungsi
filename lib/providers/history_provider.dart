import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HistoryItem {
  final String expression;
  final String result;

  const HistoryItem(this.expression, this.result);
}

class HistoryProvider extends ChangeNotifier {
  static const _key = 'history';
  static const _maxItems = 50;

  List<HistoryItem> _items = [];

  List<HistoryItem> get items => List.unmodifiable(_items);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_key) ?? [];
    // Tiap item disimpan sebagai "ekspresi|hasil"
    _items = saved.map((line) {
      final parts = line.split('|');
      return HistoryItem(parts[0], parts.length > 1 ? parts[1] : '');
    }).toList();
    notifyListeners();
  }

  Future<void> add(String expression, String result) async {
    _items.insert(0, HistoryItem(expression, result)); // terbaru di atas
    if (_items.length > _maxItems) {
      _items = _items.sublist(0, _maxItems);
    }
    notifyListeners();
    await _save();
  }

  Future<void> clear() async {
    _items = [];
    notifyListeners();
    await _save();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _key,
      _items.map((e) => '${e.expression}|${e.result}').toList(),
    );
  }
}