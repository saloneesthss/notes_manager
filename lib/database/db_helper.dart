import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DBHelper {
  static Database? _database;
  static const String dbName = "notes_manager.db";
  static const String notesTable = "notes";
  static const String categoriesTable = "categories";

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initDB();
    return _database!;
  }

  static Future<Database> initDB() async {
    return await openDatabase(
        join(await getDatabasesPath(), dbName),
        version: 1,
        onCreate: (db, version) async {
          await db.execute("""
          create table $categoriesTable (
            id integer primary key autoincrement,
            name text unique
          )
          """);

          await db.execute("""
          create table $notesTable (
            id integer primary key autoincrement,
            title text,
            body text,
            date text,
            time text,
            category text,
            icon text
          )
          """);
        }
    );
  }

  static Future<int> insertNote(Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert(notesTable, data);
  }

  static Future<List<Map<String, dynamic>>> getNotes() async {
    final db = await database;
    return await db.query(notesTable, orderBy: "id desc");
  }

  static Future<int> updateNote(int id, Map<String, dynamic> data) async {
    final db = await database;
    return await db.update(notesTable, data, where: 'id = ?', whereArgs: [id]);
  }

  static Future<int> deleteNote(int id) async {
    final db = await database;
    return await db.delete(notesTable, where: 'id = ?', whereArgs: [id]);
  }

  static Future<int> insertCategory(String categoryName) async {
    final db = await database;
    return await db.insert(categoriesTable, {'name': categoryName});
  }

  static Future<List<Map<String, dynamic>>> getCategories() async {
    final db = await database;
    return await db.query(categoriesTable, orderBy: "id desc");
  }

  static Future<bool> categoryExists(String categoryName) async {
    final db = await database;
    final result = await db.query(
      categoriesTable,
      where: 'name = ?',
      whereArgs: [categoryName],
    );
    return result.isNotEmpty;
  }
}