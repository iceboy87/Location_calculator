import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../model/location_point.dart';

class DBService {
  static final DBService _instance = DBService._();
  factory DBService() => _instance;
  DBService._();

  Database? _db;
  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _init();
    return _db!;
  }

  Future<Database> _init() async {
    final path = join(await getDatabasesPath(), 'locations.db');
    return openDatabase(path, version: 1, onCreate: (db, v) async {
      await db.execute('''
        CREATE TABLE locations(
          id TEXT PRIMARY KEY,
          latitude REAL,
          longitude REAL,
          timestamp TEXT
        )
      ''');
    });
  }

  Future<void> insertLocation(LocationPoint p) async {
    final d = await db;
    await d.insert('locations', p.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<LocationPoint>> getAllLocations() async {
    final d = await db;
    final rows = await d.query('locations', orderBy: 'timestamp ASC');
    return rows.map((r) => LocationPoint.fromMap(r)).toList();
  }

  Future<void> clearAll() async {
    final d = await db;
    await d.delete('locations');
  }
}
