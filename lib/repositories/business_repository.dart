import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../core/database/database_helper.dart';
import '../models/business.dart';

class BusinessRepository {
  BusinessRepository._();

  static final BusinessRepository instance = BusinessRepository._();

  Future<int> saveBusiness(
    Business business, {
    DatabaseExecutor? executor,
  }) async {
    final db = executor ?? await DatabaseHelper.instance.database;

    return db.insert(
      'business',
      business.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Business?> getBusiness() async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.query(
      'business',
      limit: 1,
    );

    if (result.isEmpty) {
      return null;
    }

    return Business.fromMap(result.first);
  }

  Future<bool> businessExists() async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.query(
      'business',
      columns: ['id'],
      limit: 1,
    );

    return result.isNotEmpty;
  }

  Future<int> updateBusiness(Business business) async {
    final db = await DatabaseHelper.instance.database;

    return db.update(
      'business',
      business.toMap(),
      where: 'id = ?',
      whereArgs: [business.id],
    );
  }
}