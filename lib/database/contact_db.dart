
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/contact.dart';

class ContactDB {
  static Database? _db;
  static const _dbName = 'contacts.db';
  static const _table = 'contacts';

  static Future<Database> _initDb() async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
        CREATE TABLE $_table(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          phone TEXT NOT NULL,
          email TEXT,
          address TEXT
        )
        ''');
      },
    );
    return _db!;
  }

  static Future<int> insert(Contact c) async {
    final db = await _initDb();
    return db.insert(_table, c.toMap());
  }

  static Future<List<Contact>> getAll({String? query}) async {
    final db = await _initDb();
    List<Map<String, dynamic>> maps;
    if (query != null && query.trim().isNotEmpty) {
      maps = await db.query(
        _table,
        where: 'name LIKE ?',
        whereArgs: ['%$query%'],
        orderBy: 'name ASC',
      );
    } else {
      maps = await db.query(_table, orderBy: 'name ASC');
    }
    return maps.map((m) => Contact.fromMap(m)).toList();
  }

  static Future<int> update(Contact c) async {
    final db = await _initDb();
    return db.update(_table, c.toMap(), where: 'id=?', whereArgs: [c.id]);
  }

  static Future<int> delete(int id) async {
    final db = await _initDb();
    return db.delete(_table, where: 'id=?', whereArgs: [id]);
  }

  static Future<void> clearAll() async {
    final db = await _initDb();
    await db.delete(_table);
  }
}
