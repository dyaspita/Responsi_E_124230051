import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../model/restaurant.dart'; 

class DatabaseService {
  static DatabaseService? _instance;
  static Database? _database;

  DatabaseService._internal() {
    _instance = this;
  }

  factory DatabaseService() => _instance ?? DatabaseService._internal();

  final String _tableName = 'favorites';

  Future<Database> get database async {
    if (_database == null) {
      _database = await _initializeDatabase();
    }
    return _database!;
  }

  Future<Database> _initializeDatabase() async {
    var path = await getDatabasesPath();
    
    var db = openDatabase(
      join(path, 'restaurant_app.db'), 
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableName (
            id TEXT PRIMARY KEY,
            name TEXT,
            description TEXT,
            pictureId TEXT,
            city TEXT,
            address TEXT, -- Field yang harus diisi saat menyimpan
            rating REAL,
            categories TEXT -- Disimpan sebagai string dipisahkan koma
          )
        ''');
      },
      version: 1, 
    );
    return db;
  }

  Future<void> addFavorite(Restaurant restaurant) async {
    final db = await database;
    
    await db.insert(
      _tableName,
      restaurant.toMap(), 
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  
  Future<List<Restaurant>> getFavorites() async {
    final db = await database;
    List<Map<String, dynamic>> results = await db.query(_tableName);

    return results.map((res) => Restaurant.fromMap(res)).toList();
  }

  Future<bool> isFavorite(String id) async {
    final db = await database;
    List<Map<String, dynamic>> results = await db.query(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
    return results.isNotEmpty; 
  }

  Future<void> removeFavorite(String id) async {
    final db = await database;
    await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}