import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/favorite_model.dart';
import 'dart:async';
import 'package:path_provider/path_provider.dart';
//import 'dart:io';

class FavoriteDbService {
  static final FavoriteDbService instance = FavoriteDbService._init();
  static Database? _database;

  FavoriteDbService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('favorites.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final path = join(docsDir.path, fileName);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE favorites (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        restaurantId TEXT NOT NULL,
        name TEXT NOT NULL,
        city TEXT NOT NULL,
        pictureId TEXT
      )
    ''');
  }

  Future<void> init() async {
    await database;
  }

  Future<FavoriteModel> insert(FavoriteModel fav) async {
    final db = await instance.database;
    final id = await db.insert('favorites', fav.toMap());
    return FavoriteModel(
      id: id,
      restaurantId: fav.restaurantId,
      name: fav.name,
      city: fav.city,
      pictureId: fav.pictureId,
    );
  }

  Future<List<FavoriteModel>> getAll() async {
    final db = await instance.database;
    final maps = await db.query('favorites', orderBy: 'id DESC');
    return maps.map((m) => FavoriteModel.fromMap(m)).toList();
  }

  Future<void> deleteByRestaurantId(String restaurantId) async {
    final db = await instance.database;
    await db.delete('favorites', where: 'restaurantId = ?', whereArgs: [restaurantId]);
  }

  Future<bool> exists(String restaurantId) async {
    final db = await instance.database;
    final maps = await db.query('favorites', where: 'restaurantId = ?', whereArgs: [restaurantId]);
    return maps.isNotEmpty;
  }
}