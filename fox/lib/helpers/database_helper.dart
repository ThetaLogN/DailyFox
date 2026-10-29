import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/diary_entry.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._();
  static Database? _database;

  DatabaseHelper._();

  factory DatabaseHelper() => _instance;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'diary.db');

    return await openDatabase(
      path,
      version: 4,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      final columns = await db.rawQuery('PRAGMA table_info(diary_entries)');
      final columnNames = columns.map((col) => col['name']).toList();

      if (!columnNames.contains('slancio')) {
        await db.execute(
          'ALTER TABLE diary_entries ADD COLUMN slancio INTEGER',
        );
      }
      await db.execute('UPDATE diary_entries SET slancio = 1');
    }

    if (oldVersion < 3) {
      // Stesso schema difensivo usato per `slancio`: il controllo non è
      // ridondante, protegge i database rimasti a metà tra due aggiornamenti.
      final columns = await db.rawQuery('PRAGMA table_info(diary_entries)');
      final columnNames = columns.map((col) => col['name']).toList();

      if (!columnNames.contains('photo_path')) {
        // Nullable senza default: l'assenza di foto è lo stato normale.
        await db.execute(
          'ALTER TABLE diary_entries ADD COLUMN photo_path TEXT',
        );
      }
    }

    if (oldVersion < 4) {
      final columns = await db.rawQuery('PRAGMA table_info(diary_entries)');
      final columnNames = columns.map((col) => col['name']).toList();

      if (!columnNames.contains('song_title')) {
        await db.execute(
          'ALTER TABLE diary_entries ADD COLUMN song_title TEXT',
        );
      }
      if (!columnNames.contains('audio_path')) {
        await db.execute(
          'ALTER TABLE diary_entries ADD COLUMN audio_path TEXT',
        );
      }
    }
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
    CREATE TABLE diary_entries(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      rating INTEGER NOT NULL,
      emoji TEXT NOT NULL,
      keyword TEXT NOT NULL,
      date TEXT NOT NULL,
      slancio INTEGER NOT NULL DEFAULT 0,
      photo_path TEXT,
      song_title TEXT,
      audio_path TEXT
    )
  ''');
  }

  Future<void> insertEntry(DiaryEntry entry) async {
    final db = await database;
    await db.insert('diary_entries', entry.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateEntry(DiaryEntry entry) async {
    final db = await database;
    await db.update(
      'diary_entries',
      entry.toMap(),
      where: 'id = ?',
      whereArgs: [entry.id],
    );
  }

  /// Tutte le entry, **ordinate per data**.
  ///
  /// L'ordine conta: senza `orderBy` sqflite restituisce le righe nell'ordine
  /// di inserimento, così una giornata recuperata dal calendario finiva in
  /// fondo e passava per "recente". Chi prende le ultime N entry otteneva le
  /// ultime inserite, non le più recenti. Le date sono ISO8601, quindi
  /// l'ordinamento alfabetico coincide con quello cronologico.
  Future<List<DiaryEntry>> getAllEntries() async {
    final db = await database;
    final maps = await db.query('diary_entries', orderBy: 'date ASC');
    return List.generate(maps.length, (i) => DiaryEntry.fromMap(maps[i]));
  }

  Future<List<DiaryEntry>> getAllEntriesWithSlancioTrue() async {
    final db = await database;
    final maps = await db.query(
      'diary_entries',
      where: 'slancio = ?',
      whereArgs: [1],
    );
    return List.generate(maps.length, (i) => DiaryEntry.fromMap(maps[i]));
  }

  Future<void> clearAllEntries() async {
    final db = await database;
    await db.delete('diary_entries');
  }

  Future<void> cleanDuplicatedEntries() async {
    final db = await database;
    final entries = await getAllEntries();
    
    // Group by date prefix (YYYY-MM-DD)
    final map = <String, List<DiaryEntry>>{};
    for (var entry in entries) {
      if (entry.date.length >= 10) {
        final dateKey = entry.date.substring(0, 10);
        map.putIfAbsent(dateKey, () => []).add(entry);
      }
    }
    
    // For each date with multiple entries, keep the last one (highest id) and delete the rest
    for (var dateKey in map.keys) {
      final list = map[dateKey]!;
      if (list.length > 1) {
        list.sort((a, b) => (a.id ?? 0).compareTo(b.id ?? 0));
        // Keep the last one, delete others
        for (int i = 0; i < list.length - 1; i++) {
          await db.delete('diary_entries', where: 'id = ?', whereArgs: [list[i].id]);
        }
      }
    }
  }

  void printDatabase() async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.query('diary_entries');
    for (var row in result) {
      debugPrint(row.toString());
    }
  }
}
