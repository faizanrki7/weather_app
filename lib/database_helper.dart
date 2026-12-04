import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await openDatabase(
      join(await getDatabasesPath(), 'weather.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''CREATE TABLE weather (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          city TEXT, temperature REAL, condition TEXT,
          humidity INTEGER, wind REAL, date TEXT
        )''');
      },
    );
    return _database!;
  }

  static Future<int> insertWeather(Map<String, dynamic> weather) async {
    final db = await database;
    return db.insert('weather', weather);
  }

  static Future<List<Map<String, dynamic>>> getWeather() async {
    final db = await database;
    return db.query('weather', orderBy: 'id DESC');
  }

  static Future<int> deleteWeather(int id) async {
    final db = await database;
    return db.delete('weather', where: 'id = ?', whereArgs: [id]);
  }

  static Future<int> updateCity(int id, String city) async {
    final db = await database;
    return db.update('weather', {'city': city}, where: 'id = ?', whereArgs: [id]);
  }
}
