import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/calc_record.dart';

class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  static const _table = 'records';
  Database? _db;

  Future<Database> get database async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'kalkulator.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_table (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            type TEXT NOT NULL,
            title TEXT NOT NULL,
            detail TEXT NOT NULL,
            result TEXT NOT NULL,
            note TEXT NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');
      },
    );
  }

  // CREATE
  Future<int> insert(CalcRecord record) async {
    final db = await database;
    return db.insert(_table, record.toMap());
  }

  // READ
  Future<List<CalcRecord>> getAll() async {
    final db = await database;
    final rows = await db.query(_table, orderBy: 'created_at DESC');
    return rows.map(CalcRecord.fromMap).toList();
  }

  // UPDATE
  Future<int> update(CalcRecord record) async {
    final db = await database;
    return db.update(
      _table,
      record.toMap(),
      where: 'id = ?',
      whereArgs: [record.id],
    );
  }

  // DELETE
  Future<int> delete(int id) async {
    final db = await database;
    return db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }
}