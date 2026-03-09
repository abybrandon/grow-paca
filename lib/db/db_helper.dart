import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('growpaca_local.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    // NAIK KE VERSI 3: Penambahan tabel measurements
    return await openDatabase(
      path,
      version: 3,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
      onConfigure: _onConfigure, // Wajib untuk mengaktifkan ON DELETE CASCADE
    );
  }

  // Mengaktifkan Foreign Keys di SQLite untuk Cascade Delete
  Future _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future _createDB(Database db, int version) async {
    // 1. Tabel Users
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        farmName TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL
      )
    ''');

    // 2. Tabel Alpacas
    await db.execute('''
      CREATE TABLE alpacas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        microchip_id TEXT NOT NULL,
        gender TEXT NOT NULL,
        breed TEXT NOT NULL,
        color TEXT,
        sire_id TEXT,
        dam_id TEXT,
        generation TEXT,
        age TEXT,
        weight TEXT,
        height TEXT,
        status TEXT,
        status_color INTEGER,
        text_color INTEGER,
        image_path TEXT,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    // 3. Tabel Measurements (Riwayat Pertumbuhan Baru)
    await db.execute('''
      CREATE TABLE measurements (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        alpaca_id INTEGER NOT NULL,
        month INTEGER NOT NULL,
        weight REAL NOT NULL,
        height REAL NOT NULL,
        date TEXT NOT NULL,
        FOREIGN KEY (alpaca_id) REFERENCES alpacas (id) ON DELETE CASCADE
      )
    ''');
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Jika butuh upgrade ke versi 2 (kosongkan atau sesuaikan jika perlu)
    }
    if (oldVersion < 3) {
      // Jika user update dari versi 2 ke 3, buat tabel measurements
      await db.execute('''
        CREATE TABLE measurements (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          alpaca_id INTEGER NOT NULL,
          month INTEGER NOT NULL,
          weight REAL NOT NULL,
          height REAL NOT NULL,
          date TEXT NOT NULL,
          FOREIGN KEY (alpaca_id) REFERENCES alpacas (id) ON DELETE CASCADE
        )
      ''');
    }
  }

  // --- FUNGSI USER & ALPACA ---
  Future<int> registerUser(
    String farmName,
    String email,
    String password,
  ) async {
    final db = await instance.database;
    final existingUser = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );
    if (existingUser.isNotEmpty) return -1;
    final data = {'farmName': farmName, 'email': email, 'password': password};
    return await db.insert('users', data);
  }

  Future<Map<String, dynamic>?> loginUser(String email, String password) async {
    final db = await instance.database;
    final result = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );
    if (result.isNotEmpty) return result.first;
    return null;
  }

  Future<int> insertAlpaca(Map<String, dynamic> alpaca) async {
    final db = await instance.database;
    return await db.insert('alpacas', alpaca);
  }

  Future<List<Map<String, dynamic>>> getAlpacasByUser(int userId) async {
    final db = await instance.database;
    return await db.query('alpacas', where: 'user_id = ?', whereArgs: [userId]);
  }

  Future<int> updateAlpaca(Map<String, dynamic> alpaca) async {
    final db = await instance.database;
    int alpacaId = alpaca['id'];
    return await db.update(
      'alpacas',
      alpaca,
      where: 'id = ?',
      whereArgs: [alpacaId],
    );
  }

  Future<int> deleteAlpaca(int id) async {
    final db = await instance.database;
    return await db.delete('alpacas', where: 'id = ?', whereArgs: [id]);
  }

  // --- FUNGSI PENGUKURAN (MEASUREMENTS) ---
  Future<int> insertMeasurement(Map<String, dynamic> measurement) async {
    final db = await instance.database;
    return await db.insert('measurements', measurement);
  }

  Future<List<Map<String, dynamic>>> getMeasurementsByAlpaca(
    int alpacaId,
  ) async {
    final db = await instance.database;
    return await db.query(
      'measurements',
      where: 'alpaca_id = ?',
      whereArgs: [alpacaId],
      orderBy: 'month DESC',
    );
  }

  // ==========================================
  // FUNGSI BARU: GANTI PASSWORD & HAPUS AKUN
  // ==========================================

  // 1. Cek Password Lama
  Future<bool> verifyPassword(int userId, String oldPassword) async {
    final db = await instance.database;
    final result = await db.query(
      'users',
      where: 'id = ? AND password = ?',
      whereArgs: [userId, oldPassword],
    );
    return result.isNotEmpty;
  }

  // 2. Update Password Baru
  Future<int> updatePassword(int userId, String newPassword) async {
    final db = await instance.database;
    return await db.update(
      'users',
      {'password': newPassword},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  // 3. Hapus Akun User
  Future<int> deleteUser(int userId) async {
    final db = await instance.database;
    return await db.delete('users', where: 'id = ?', whereArgs: [userId]);
  }

  Future<void> setupGoogleReviewerAccount() async {
    final db = await instance.database;

    String adminEmail = 'admin@growpaca.com';
    String adminPass = 'Admin123!';

    final adminCheck = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [adminEmail],
    );
    int adminId;

    if (adminCheck.isEmpty) {
      adminId = await db.insert('users', {
        'farmName': 'GrowPaca Demo Farm',
        'email': adminEmail,
        'password': adminPass,
      });
    } else {
      adminId = adminCheck.first['id'] as int;
    }

    final existingAlpacas = await db.query(
      'alpacas',
      where: 'user_id = ?',
      whereArgs: [adminId],
    );
    if (existingAlpacas.isNotEmpty) return;

    // --- 1. Paco (Sehat - Jantan) ---
    int pacoId = await _insertDummyAlpaca(
      db,
      adminId,
      'Paco',
      'MC-882190',
      'Jantan',
      'Suri',
      'Cokelat',
      '12 Bulan',
      '45',
      '90',
      'Sehat',
      0xFF4CAF50,
      'assets/alpaca1.jpg',
    );
    await _insertDummyGrowth(
      db,
      pacoId,
      [40.5, 42.0, 45.0],
      [85.0, 87.5, 90.0],
      [10, 11, 12],
    );

    // --- 2. Bella (Hamil - Betina) ---
    int bellaId = await _insertDummyAlpaca(
      db,
      adminId,
      'Bella',
      'MC-773411',
      'Betina',
      'Huacaya',
      'Putih',
      '24 Bulan',
      '65',
      '95',
      'Hamil',
      0xFFE91E63,
      'assets/alpaca2.jpg',
    );
    await _insertDummyGrowth(
      db,
      bellaId,
      [60.0, 62.5, 65.0],
      [95.0, 95.0, 95.0],
      [22, 23, 24],
    );

    // --- 3. Snowy (Sakit - Jantan) ---
    int snowyId = await _insertDummyAlpaca(
      db,
      adminId,
      'Snowy',
      'MC-661200',
      'Jantan',
      'Huacaya',
      'Putih',
      '8 Bulan',
      '30',
      '75',
      'Sakit',
      0xFFF44336,
      'assets/alpaca3.jpg',
    );
    await _insertDummyGrowth(
      db,
      snowyId,
      [28.0, 29.5, 30.0],
      [70.0, 72.5, 75.0],
      [6, 7, 8],
    );

    // --- 4. Luna (Butuh Cukur - Betina) ---
    int lunaId = await _insertDummyAlpaca(
      db,
      adminId,
      'Luna',
      'MC-554322',
      'Betina',
      'Suri',
      'Hitam',
      '18 Bulan',
      '55',
      '92',
      'Butuh Cukur',
      0xFFD4A668,
      'assets/alpaca4.png',
    );
    await _insertDummyGrowth(
      db,
      lunaId,
      [50.0, 53.0, 55.0],
      [90.0, 91.0, 92.0],
      [16, 17, 18],
    );

    // --- 5. Mocha (Sehat - Jantan) ---
    int mochaId = await _insertDummyAlpaca(
      db,
      adminId,
      'Mocha',
      'MC-449088',
      'Jantan',
      'Huacaya',
      'Cokelat Gelap',
      '36 Bulan',
      '70',
      '98',
      'Sehat',
      0xFF4CAF50,
      'assets/alpaca5.jpg',
    );
    await _insertDummyGrowth(
      db,
      mochaId,
      [68.5, 69.5, 70.0],
      [98.0, 98.0, 98.0],
      [34, 35, 36],
    );

    // --- 6. Daisy (Sehat - Betina) ---
    int daisyId = await _insertDummyAlpaca(
      db,
      adminId,
      'Daisy',
      'MC-331122',
      'Betina',
      'Suri',
      'Cream',
      '10 Bulan',
      '38',
      '82',
      'Sehat',
      0xFF4CAF50,
      'assets/alpaca6.jpg',
    );
    await _insertDummyGrowth(
      db,
      daisyId,
      [34.0, 36.5, 38.0],
      [78.0, 80.0, 82.0],
      [8, 9, 10],
    );
  }

  // Fungsi Helper biar kodingan di atas rapi dan gak kepanjangan
  Future<int> _insertDummyAlpaca(
    Database db,
    int userId,
    String name,
    String mcId,
    String gender,
    String breed,
    String color,
    String age,
    String weight,
    String height,
    String status,
    int colorHex,
    String path,
  ) async {
    return await db.insert('alpacas', {
      'user_id': userId,
      'name': name,
      'microchip_id': mcId,
      'gender': gender,
      'breed': breed,
      'color': color,
      'sire_id': 'Sire Gen',
      'dam_id': 'Dam Gen',
      'generation': 'F1',
      'age': age,
      'weight': weight,
      'height': height,
      'status': status,
      'status_color': colorHex,
      'text_color': 0xFFFFFFFF,
      'image_path': path,
    });
  }

  Future<void> _insertDummyGrowth(
    Database db,
    int alpacaId,
    List<double> weights,
    List<double> heights,
    List<int> months,
  ) async {
    for (int i = 0; i < 3; i++) {
      await db.insert('measurements', {
        'alpaca_id': alpacaId,
        'month': months[i],
        'weight': weights[i],
        'height': heights[i],
        'date': '${10}/${i + 1}/2026',
      });
    }
  }
}
