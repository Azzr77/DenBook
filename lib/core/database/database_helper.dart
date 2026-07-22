import 'dart:io';

import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initializeDatabase();

    return _database!;
  }

  Future<Database> _initializeDatabase() async {
    sqfliteFfiInit();

    databaseFactory = databaseFactoryFfi;

    final Directory appDir =
        await getApplicationDocumentsDirectory();

    final String dbPath = join(
      appDir.path,
      'denbook.db',
    );

    return await databaseFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: 3,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      ),
    );
  }

  Future<void> _onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 3) {
      await db.execute('DROP TABLE IF EXISTS business');
      await db.execute('DROP TABLE IF EXISTS users');
      await db.execute('DROP TABLE IF EXISTS customers');
      await db.execute('DROP TABLE IF EXISTS debts');
      await db.execute('DROP TABLE IF EXISTS payments');
      await db.execute('DROP TABLE IF EXISTS settings');

      await _createTables(db);
    }
  }

  Future<void> _onCreate(
    Database db,
    int version,
  ) async {
    await _createTables(db);
  }

  Future<void> _createTables(Database db) async {
        await db.execute('''
      CREATE TABLE business(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        businessName TEXT NOT NULL,
        ownerName TEXT NOT NULL,
        phone TEXT NOT NULL,
        address TEXT NOT NULL,
        currency TEXT NOT NULL,
        logo TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userCode TEXT NOT NULL,
        fullName TEXT NOT NULL,
        username TEXT NOT NULL UNIQUE,
        passwordHash TEXT NOT NULL,
        role TEXT NOT NULL,
        isActive INTEGER NOT NULL DEFAULT 1,
        lastLogin TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE customers(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customerCode TEXT NOT NULL,
        fullName TEXT NOT NULL,
        phone TEXT NOT NULL,
        email TEXT,
        idNumber TEXT,
        address TEXT,
        notes TEXT,
        creditLimit REAL NOT NULL DEFAULT 0,
        balance REAL NOT NULL DEFAULT 0,
        isActive INTEGER NOT NULL DEFAULT 1,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');
        await db.execute('''
      CREATE TABLE debts(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customerId INTEGER NOT NULL,
        reference TEXT NOT NULL,
        description TEXT NOT NULL,
        notes TEXT,
        amount REAL NOT NULL,
        balance REAL NOT NULL,
        debtDate TEXT NOT NULL,
        dueDate TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        isPaid INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY(customerId) REFERENCES customers(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE payments(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customerId INTEGER NOT NULL,
        debtId INTEGER NOT NULL,
        reference TEXT NOT NULL,
        amount REAL NOT NULL,
        paymentDate TEXT NOT NULL,
        notes TEXT,
        createdAt TEXT NOT NULL,
        FOREIGN KEY(customerId) REFERENCES customers(id),
        FOREIGN KEY(debtId) REFERENCES debts(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE settings(
        settingKey TEXT PRIMARY KEY,
        settingValue TEXT NOT NULL
      )
    ''');
      }
      Future<T> transaction<T>(
  Future<T> Function(Transaction txn) action,
) async {
  final db = await database;

  return db.transaction(action);
}
Future<String> get databasePath async {
  final Directory appDir =
      await getApplicationDocumentsDirectory();

  return join(
    appDir.path,
    'denbook.db',
  );
}

Future<void> closeDatabase() async {
  if (_database != null) {
    await _database!.close();
    _database = null;
  }
}
}