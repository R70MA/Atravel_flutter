import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'user_model.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), 'travel_app.db');
    return await openDatabase(
      path,
      version: 3, // ✏️ زدت الرقم من 2 إلى 3
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // جدول المستخدمين
    await db.execute('''
      CREATE TABLE users(
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        phone TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        walletBalance REAL DEFAULT 0.0,
        isAdmin INTEGER DEFAULT 0,
        createdAt TEXT NOT NULL
      )
    ''');

    // إضافة المستخدم الإدمن الافتراضي
    await db.insert('users', {
      'id': 'admin_001',
      'name': 'المسؤول',
      'phone': '0919822533',
      'password': 'admin',
      'walletBalance': 52000.0,
      'isAdmin': 1,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  // ========== دوال المستخدمين ==========
  Future<int> insertUser(User user) async {
    final db = await database;
    return await db.insert('users', user.toMap());
  }

  Future<User?> getUserByPhone(String phone) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'phone = ?',
      whereArgs: [phone],
    );
    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }

  Future<List<User>> getAllUsers() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('users');
    return List.generate(maps.length, (i) => User.fromMap(maps[i]));
  }

  Future<int> updateUser(User user) async {
    final db = await database;
    return await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<int> updateUserWallet(String userId, double amount) async {
    final db = await database;
    
    // ✏️ استخدم rawUpdate للتحديث المباشر (أفضل وأسرع)
    final result = await db.rawUpdate(
      'UPDATE users SET walletBalance = walletBalance + ? WHERE id = ?',
      [amount, userId]
    );
    
    return result;
  }

  Future<int> deleteUser(String userId) async {
    final db = await database;
    return await db.delete(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<User?> getUser(String phone, String password) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'phone = ? AND password = ?',
      whereArgs: [phone, password],
    );
    if (maps.isNotEmpty) return User.fromMap(maps.first);
    return null;
  }

  // ✏️ دالة مساعدة لجلب أحدث بيانات المستخدم
  Future<User?> getUserById(String userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
    );
    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }
}