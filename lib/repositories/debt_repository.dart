import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../core/database/database_helper.dart';
import '../models/debt.dart';

class DebtRepository {
  DebtRepository._();

  static final DebtRepository instance = DebtRepository._();

  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  Future<Database> get _db async => _databaseHelper.database;

  Future<int> createDebt(
    Debt debt, {
    DatabaseExecutor? executor,
  }) async {
    final db = executor ?? await _db;

    return db.insert(
      'debts',
      debt.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateDebt(
    Debt debt, {
    DatabaseExecutor? executor,
  }) async {
    final db = executor ?? await _db;

    await db.update(
      'debts',
      debt.toMap(),
      where: 'id = ?',
      whereArgs: [debt.id],
    );
  }

  Future<void> deleteDebt(
    int id, {
    DatabaseExecutor? executor,
  }) async {
    final db = executor ?? await _db;

    await db.delete(
      'debts',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<Debt?> getDebt(int id) async {
    final db = await _db;

    final result = await db.query(
      'debts',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) {
      return null;
    }

    return Debt.fromMap(result.first);
  }

  Future<List<Debt>> getAllDebts() async {
  final db = await _db;

  final result = await db.query(
    'debts',
    orderBy: 'debtDate DESC',
  );

  return result
      .map((e) => Debt.fromMap(e))
      .toList();
}

  Future<List<Debt>> getCustomerDebts(
    int customerId,
  ) async {
    final db = await _db;

    final result = await db.query(
      'debts',
      where: 'customerId = ?',
      whereArgs: [customerId],
      orderBy: 'debtDate DESC',
    );

    return result
        .map((e) => Debt.fromMap(e))
        .toList();
  }

  Future<List<Debt>> getOutstandingDebts(
    int customerId,
  ) async {
    final db = await _db;

    final result = await db.query(
      'debts',
      where: 'customerId = ? AND balance > 0',
      whereArgs: [customerId],
      orderBy: 'debtDate DESC',
    );

    return result
        .map((e) => Debt.fromMap(e))
        .toList();
  }

  Future<double> getCustomerBalance(
    int customerId,
  ) async {
    final db = await _db;

    final result = await db.rawQuery(
      '''
      SELECT IFNULL(SUM(balance), 0) AS total
      FROM debts
      WHERE customerId = ?
      ''',
      [customerId],
    );

    return (result.first['total'] as num).toDouble();
  }
    Future<bool> hasPayments(
    int debtId,
  ) async {
    final db = await _db;

    final result = await db.rawQuery(
      '''
      SELECT COUNT(*) AS total
      FROM payments
      WHERE debtId = ?
      ''',
      [debtId],
    );

    return (result.first['total'] as int) > 0;
  }
    Future<void> deleteDebtTransaction(
    Debt debt, {
    required DatabaseExecutor executor,
  }) async {
    await executor.delete(
      'debts',
      where: 'id = ?',
      whereArgs: [debt.id],
    );

    await executor.rawUpdate(
      '''
      UPDATE customers
      SET balance = balance - ?
      WHERE id = ?
      ''',
      [
        debt.balance,
        debt.customerId,
      ],
    );
  }
 Future<String> generateReference({
  DatabaseExecutor? executor,
}) async {
  final db = executor ?? await _db;

  final result = await db.rawQuery(
    '''
    SELECT MAX(id) AS id
    FROM debts
    ''',
  );

  final nextId =
      ((result.first['id'] as int?) ?? 0) + 1;

  return 'DBT${nextId.toString().padLeft(6, '0')}';
}
}