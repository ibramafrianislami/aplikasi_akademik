
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/mahasiswa.dart';
import '../models/mata_kuliah.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  // =====================================================
  // DATABASE
  // =====================================================

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('akademik.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  // =====================================================
  // MEMBUAT TABEL DATABASE
  // =====================================================

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE mahasiswa (
        id TEXT PRIMARY KEY,
        nim TEXT NOT NULL,
        nama TEXT NOT NULL,
        prodi TEXT NOT NULL,
        semester INTEGER NOT NULL,
        email TEXT NOT NULL,
        ipk REAL NOT NULL DEFAULT 0.0
      )
    ''');

    await db.execute('''
      CREATE TABLE mata_kuliah (
        id TEXT PRIMARY KEY,
        kode TEXT NOT NULL,
        namaMk TEXT NOT NULL,
        sks INTEGER NOT NULL,
        semester INTEGER NOT NULL,
        dosenPengampu TEXT NOT NULL DEFAULT ''
      )
    ''');
  }

  // =====================================================
  // MIGRASI DATABASE VERSI 1 KE VERSI 2
  // =====================================================

  Future<void> _onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await db.execute('''
        ALTER TABLE mahasiswa
        ADD COLUMN ipk REAL NOT NULL DEFAULT 0.0
      ''');

      await db.execute('''
        ALTER TABLE mata_kuliah
        ADD COLUMN dosenPengampu TEXT NOT NULL DEFAULT ''
      ''');
    }
  }

  // =====================================================
  // CRUD MAHASISWA
  // =====================================================

  // Tambah mahasiswa
  Future<int> insertMahasiswa(Mahasiswa mhs) async {
    final db = await database;

    return await db.insert(
      'mahasiswa',
      mhs.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Ambil semua mahasiswa
  Future<List<Mahasiswa>> getAllMahasiswa() async {
    final db = await database;

    final result = await db.query(
      'mahasiswa',
      orderBy: 'nama ASC',
    );

    return result.map((map) {
      return Mahasiswa.fromMap(map);
    }).toList();
  }

  // Ambil mahasiswa berdasarkan ID
  Future<Mahasiswa?> getMahasiswaById(String id) async {
    final db = await database;

    final result = await db.query(
      'mahasiswa',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return Mahasiswa.fromMap(result.first);
  }

  // Update mahasiswa
  Future<int> updateMahasiswa(Mahasiswa mhs) async {
    final db = await database;

    return await db.update(
      'mahasiswa',
      mhs.toMap(),
      where: 'id = ?',
      whereArgs: [mhs.id],
    );
  }

  // Hapus mahasiswa
  Future<int> deleteMahasiswa(String id) async {
    final db = await database;

    return await db.delete(
      'mahasiswa',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Hitung jumlah mahasiswa
  Future<int> countMahasiswa() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) FROM mahasiswa',
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  // Cari mahasiswa berdasarkan nama atau NIM
  Future<List<Mahasiswa>> searchMahasiswa(String keyword) async {
    final db = await database;

    final result = await db.query(
      'mahasiswa',
      where: 'nama LIKE ? OR nim LIKE ?',
      whereArgs: ['%$keyword%', '%$keyword%'],
      orderBy: 'nama ASC',
    );

    return result.map((map) {
      return Mahasiswa.fromMap(map);
    }).toList();
  }

  // =====================================================
  // CRUD MATA KULIAH
  // =====================================================

  // Tambah mata kuliah
  Future<int> insertMataKuliah(MataKuliah mk) async {
    final db = await database;

    return await db.insert(
      'mata_kuliah',
      mk.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Ambil semua mata kuliah
  Future<List<MataKuliah>> getAllMataKuliah() async {
    final db = await database;

    final result = await db.query(
      'mata_kuliah',
      orderBy: 'semester ASC',
    );

    return result.map((map) {
      return MataKuliah.fromMap(map);
    }).toList();
  }

  // Ambil mata kuliah berdasarkan ID
  Future<MataKuliah?> getMataKuliahById(String id) async {
    final db = await database;

    final result = await db.query(
      'mata_kuliah',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return MataKuliah.fromMap(result.first);
  }

  // Update mata kuliah
  Future<int> updateMataKuliah(MataKuliah mk) async {
    final db = await database;

    return await db.update(
      'mata_kuliah',
      mk.toMap(),
      where: 'id = ?',
      whereArgs: [mk.id],
    );
  }

  // Hapus mata kuliah
  Future<int> deleteMataKuliah(String id) async {
    final db = await database;

    return await db.delete(
      'mata_kuliah',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Hitung jumlah mata kuliah
  Future<int> countMataKuliah() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) FROM mata_kuliah',
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  // =====================================================
  // TUTUP DATABASE
  // =====================================================

  Future<void> closeDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
