import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

  // CREATE DATABASE
  class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'water_usage.db');

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  // CREATE TABLE
  Future _createDB(Database db, int version) async {
    
    // USERS TABLE
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL
      )
    ''');

    // WATER USAGE TABLE
    await db.execute('''
      CREATE TABLE water_usage (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_email TEXT NOT NULL,
        activity TEXT NOT NULL,
        liters REAL NOT NULL,
        date TEXT NOT NULL
      )
    ''');
  }

  // 🔥 HANDLE DATABASE UPGRADE (important after adding new tables)
  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE users (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          email TEXT NOT NULL UNIQUE,
          password TEXT NOT NULL
        )
      ''');
    }
  } 
  
  
  // USERS (LOGIN SYSTEM)
  Future<int> registerUser(Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert('users', data);
  }

  Future<Map<String, dynamic>?> loginUser(
      String email, String password) async {
    final db = await database;

    final result = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );

    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }

  // CREATE (INSERT)
  Future<int> insertWaterUsage(Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert('water_usage', data);
  }

  // READ (GET ALL)
  Future<List<Map<String, dynamic>>> getAllWaterUsage(String userEmail) async {
    final db = await database;
    
    return await db.query(
    'water_usage',
    where: 'user_email = ?',
    whereArgs: [userEmail],
  );
  }

  // UPDATE
  Future<int> updateWaterUsage(int id, Map<String, dynamic> data) async {
    final db = await database;
    return await db.update(
      'water_usage',
      data,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // DELETE
  Future<int> deleteWaterUsage(int id) async {
    final db = await database;
    return await db.delete(
      'water_usage',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}