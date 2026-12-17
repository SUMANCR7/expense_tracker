

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class TransactionDatabase {
  static Database? _database;

  //-- Get database instance
Future<Database> get database async {
  if(_database != null){
    return _database!;
  }

  _database = await _initDatabase();
  return _database!;
}

//-- Create Database
Future<Database> _initDatabase() async {
  final dbPath = await getDatabasesPath();

  final path = join(dbPath, 'expense_tracker.db');

  return await openDatabase(
    path,
    version: 2,
    onCreate: (db, version) async {
      await db.execute(''' 
       CREATE TABLE transactions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            amount REAL NOT NULL,
            type TEXT NOT NULL,
            category TEXT NOT NULL,
            date TEXT NOT NULL
          )
       ''');

      await db.execute('''
      CREATE TABLE budgets(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      amount REAL NOT NULL,
      month INTEGER NOT NULL,
      year INTEGER NOT NULL,
      UNIQUE (month, year))''');
    },

    // Upgrade existing database
    onUpgrade: (db, oldVersion, newVersion) async {
      if(oldVersion < 2){
        await db.execute('''
        CREATE TABLE budgets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount REAL NOT NULL,
        month INTEGER NOT NULL,
        year INTEGER NOT NULL,
        UNIQUE(month, year)
        )
        ''');
      }
  }

  );
}
}