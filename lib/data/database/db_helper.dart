import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static final DBHelper instance = DBHelper._init();
  static Database? _database;

  DBHelper._init();

  // =========================
  // INIT DB
  // =========================
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('toko_bangunan.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return openDatabase(
      path,
      version: 2,
      onConfigure: _onConfigure,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _onConfigure(Database db) async {
    // wajib untuk foreign key cascade
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _createDB(Database db, int version) async {
    // items
    await db.execute('''
      CREATE TABLE items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        code TEXT UNIQUE NOT NULL,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        unit TEXT NOT NULL,
        stock INTEGER NOT NULL,
        min_stock INTEGER NOT NULL,
        purchase_price INTEGER NOT NULL,
        selling_price INTEGER NOT NULL,
        location TEXT,
        notes TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // stock movements
    await db.execute('''
      CREATE TABLE stock_movements (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        item_id INTEGER NOT NULL,
        type TEXT NOT NULL, -- 'IN' atau 'OUT'
        qty INTEGER NOT NULL,
        date TEXT NOT NULL,
        partner TEXT,
        notes TEXT,
        FOREIGN KEY (item_id) REFERENCES items (id) ON DELETE CASCADE
      )
    ''');

    // admins
    await db.execute('''
      CREATE TABLE admins (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL
      )
    ''');

    // seed admin default
    await db.insert(
      'admins',
      {'username': 'admin', 'password': 'admin123'},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    // jika update dari versi lama
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS admins (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          username TEXT UNIQUE NOT NULL,
          password TEXT NOT NULL
        )
      ''');

      await db.insert(
        'admins',
        {'username': 'admin', 'password': 'admin123'},
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  // =========================
  // AUTH
  // =========================
  Future<bool> loginAdmin(String username, String password) async {
    final db = await database;
    final res = await db.query(
      'admins',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
      limit: 1,
    );
    return res.isNotEmpty;
  }

  // =========================
  // REPORT / TRANSACTION HELPERS
  // =========================

  /// Cek apakah transaksi sudah tersimpan (buat debugging laporan kosong)
  Future<int> countMovements() async {
    final db = await database;
    final res = await db.rawQuery('SELECT COUNT(*) as c FROM stock_movements');
    return (res.first['c'] as int?) ?? 0;
  }

  /// Ambil transaksi (join item name), untuk report/riwayat
  Future<List<Map<String, dynamic>>> getMovements({int limit = 200}) async {
    final db = await database;
    return db.rawQuery('''
      SELECT m.*, i.name as item_name
      FROM stock_movements m
      JOIN items i ON m.item_id = i.id
      ORDER BY m.date DESC
      LIMIT ?
    ''', [limit]);
  }

  /// Top barang terjual (OUT)
  Future<List<Map<String, dynamic>>> getBestSellers({int limit = 5}) async {
    final db = await database;
    return db.rawQuery('''
      SELECT
        i.id as item_id,
        i.name as item_name,
        COALESCE(SUM(m.qty),0) AS sold_qty
      FROM stock_movements m
      JOIN items i ON i.id = m.item_id
      WHERE m.type='OUT'
      GROUP BY i.id, i.name
      ORDER BY sold_qty DESC
      LIMIT ?
    ''', [limit]);
  }

  /// Summary OUT untuk rentang waktu (revenue, cogs, profit)
  Future<Map<String, int>> getSalesMoneySummary({
    required String fromIso,
    required String toIso,
  }) async {
    final db = await database;
    final res = await db.rawQuery('''
      SELECT
        COALESCE(SUM(m.qty * i.selling_price),0) AS revenue,
        COALESCE(SUM(m.qty * i.purchase_price),0) AS cogs
      FROM stock_movements m
      JOIN items i ON i.id = m.item_id
      WHERE m.type='OUT' AND m.date >= ? AND m.date < ?
    ''', [fromIso, toIso]);

    final revenue = (res.first['revenue'] as int?) ?? 0;
    final cogs = (res.first['cogs'] as int?) ?? 0;

    return {
      'revenue': revenue,
      'cogs': cogs,
      'profit': revenue - cogs,
    };
  }

  /// Total qty transaksi untuk rentang waktu
  Future<int> sumQty({
    required String type, // 'IN' / 'OUT'
    required String fromIso,
    required String toIso,
  }) async {
    final db = await database;
    final res = await db.rawQuery('''
      SELECT COALESCE(SUM(qty),0) AS total_qty
      FROM stock_movements
      WHERE type = ? AND date >= ? AND date < ?
    ''', [type, fromIso, toIso]);

    return (res.first['total_qty'] as int?) ?? 0;
  }

  // =========================
  // MAINTENANCE
  // =========================
  Future<void> close() async {
    if (_database == null) return;
    await _database!.close();
    _database = null;
  }

  /// Opsional: hapus database (kalau kamu mau reset)
  Future<void> resetDatabase() async {
    await close();
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'toko_bangunan.db');
    await deleteDatabase(path);
  }
}
