import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/task_model.dart';
import '../models/user_model.dart';

class DBHelper {
  DBHelper._privateConstructor();
  static final DBHelper instance = DBHelper._privateConstructor();
  static Database? _db;
  static const int _version = 2;
  static const String _tableName = 'tasks';
  static const String _userTableName = 'users';
  Future<Database> get mydb async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }
  Future<Database> _initDb() async {
    try {
      String _path = join(await getDatabasesPath(), 'tasks.db');
      return await openDatabase(
        _path,
        version: _version,
        onCreate: (db, version) async {
          // Create tasks table
          await db.execute(
            '''
            CREATE TABLE $_tableName(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              title TEXT,
              description TEXT,
              priority TEXT,
              dueDate TEXT,
              isCompleted INTEGER,
              category TEXT,
              createdAt TEXT
            )
            ''',
          );
          
          // Create users table
          await db.execute(
            '''
            CREATE TABLE $_userTableName(
              id INTEGER PRIMARY KEY,
              username TEXT,
              email TEXT,
              firstName TEXT,
              lastName TEXT,
              image TEXT,
              phone TEXT,
              birthDate TEXT,
              gender TEXT,
              address TEXT,
              city TEXT,
              state TEXT,
              postalCode TEXT,
              university TEXT,
              company TEXT,
              jobTitle TEXT,
              createdAt TEXT
            )
            ''',
          );
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            // Add users table for version 2
            await db.execute(
              '''
              CREATE TABLE IF NOT EXISTS $_userTableName(
                id INTEGER PRIMARY KEY,
                username TEXT,
                email TEXT,
                firstName TEXT,
                lastName TEXT,
                image TEXT,
                phone TEXT,
                birthDate TEXT,
                gender TEXT,
                address TEXT,
                city TEXT,
                state TEXT,
                postalCode TEXT,
                university TEXT,
                company TEXT,
                jobTitle TEXT,
                createdAt TEXT
              )
              ''',
            );
          }
        },
      );
    } catch (e) {
      print("DB Init Error: $e");
      rethrow;
    }
  }

  // ===== CRUD Methods =====

  Future<int> insert(Task task) async {
    final db =await mydb;
    return await db.insert(_tableName, task.toJson());
  }

  Future<List<Map<String, dynamic>>> query() async {
    final db = await mydb;
    return await db.query(_tableName);
  }

  Future<int> delete(Task task) async {
    final db = await mydb;
    return await db.delete(_tableName, where: 'id = ?', whereArgs: [task.id]);
  }

  Future<int> updateCompleted(int id) async {
    final db = await mydb;
    return await db.rawUpdate(
      '''
      UPDATE $_tableName
      SET isCompleted = ?
      WHERE id = ?
      ''',
      [1, id],
    );
  }

  Future<int> updateTask(Task task) async {
    final db = await mydb;
    return await db.update(
      _tableName,
      task.toJson(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  // ===== User CRUD Methods =====

  Future<int> insertUser(User user) async {
    final db = await mydb;
    // Use insert with replace to update if exists
    return await db.insert(
      _userTableName,
      user.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<User?> getUserById(int userId) async {
    final db = await mydb;
    final List<Map<String, dynamic>> maps = await db.query(
      _userTableName,
      where: 'id = ?',
      whereArgs: [userId],
    );
    if (maps.isNotEmpty) {
      return User.fromJson(maps.first);
    }
    return null;
  }

  Future<User?> getCurrentUser() async {
    final db = await mydb;
    final List<Map<String, dynamic>> maps = await db.query(
      _userTableName,
      orderBy: 'id DESC',
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return User.fromJson(maps.first);
    }
    return null;
  }

  Future<int> updateUser(User user) async {
    final db = await mydb;
    return await db.update(
      _userTableName,
      user.toJson(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<int> deleteUser(int userId) async {
    final db = await mydb;
    return await db.delete(
      _userTableName,
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<int> deleteAllUsers() async {
    final db = await mydb;
    return await db.delete(_userTableName);
  }
}
