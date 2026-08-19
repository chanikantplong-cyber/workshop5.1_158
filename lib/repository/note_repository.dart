import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/note.dart';

class ExpenseRepository {
  static const _dbName = 'expense_database.db';
  static const _tableName = 'expenses';

  static Future<Database> _database() async {
    final database = openDatabase(
      join(await getDatabasesPath(), _dbName),
      onCreate: (db, version) {
        return db.execute(
          'CREATE TABLE $_tableName(id INTEGER PRIMARY KEY, title TEXT, category TEXT, type TEXT, amount REAL, createdAt TEXT)',
        );
      },
      version: 1,
    );
    return database;
  }

  static insert({required Expense expense}) async {
    final db = await _database();
    await db.insert(
      _tableName,
      expense.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<Expense>> getExpenses() async {
    final db = await _database();
    final List<Map<String, dynamic>> maps =
        await db.query(_tableName, orderBy: 'createdAt DESC');
    return List.generate(maps.length, (i) {
      return Expense(
        id: maps[i]['id'] as int,
        title: maps[i]['title'] as String,
        category: maps[i]['category'] as String,
        type: maps[i]['type'] as String,
        amount: (maps[i]['amount'] as num).toDouble(),
        createdAt: DateTime.parse(maps[i]['createdAt']),
      );
    });
  }

  static update({required Expense expense}) async {
    final db = await _database();
    await db.update(
      _tableName,
      expense.toMap(),
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }

  static delete({required Expense expense}) async {
    final db = await _database();
    await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }
}