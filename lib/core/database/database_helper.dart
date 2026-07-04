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

  /// Executes multiple database operations as a single transaction.
  /// If any operation throws an exception, every change is rolled back.
  Future<T> transaction<T>(
    Future<T> Function(Transaction txn) action,
  ) async {
    final db = await database;

    return db.transaction<T>((txn) async {
      return await action(txn);
    });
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
        version: 2,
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
    if (oldVersion < 2) {
      await db.execute('DROP TABLE IF EXISTS debts');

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
          isPaid INTEGER NOT NULL DEFAULT 0
        )
      ''');
    }
  }

  Future<void> _onCreate(
    Database db,
    int version,
  ) async {
    await db.execute('''
      CREATE TABLE business(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        businessName TEXT,
        ownerName TEXT,
        phone TEXT,
        email TEXT,
        address TEXT,
        currency TEXT,
        createdAt TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT,
        passwordHash TEXT,
        fullName TEXT,
        role TEXT,
        isActive INTEGER,
        createdAt TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE customers(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customerCode TEXT,
        fullName TEXT,
        phone TEXT,
        email TEXT,
        idNumber TEXT,
        address TEXT,
        notes TEXT,
        creditLimit REAL,
        balance REAL,
        isActive INTEGER,
        createdAt TEXT,
        updatedAt TEXT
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
        isPaid INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE payments(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customerId INTEGER,
        debtId INTEGER,
        reference TEXT,
        amount REAL,
        paymentDate TEXT,
        notes TEXT,
        createdAt TEXT
      )
    ''');
  }
}