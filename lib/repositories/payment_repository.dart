import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../core/database/database_helper.dart';
import '../models/payment.dart';

class PaymentRepository {
  PaymentRepository._();

  static final PaymentRepository instance =
      PaymentRepository._();

  Future<Database> get _db async =>
      DatabaseHelper.instance.database;

  Future<int> createPayment(
    Payment payment, {
    DatabaseExecutor? executor,
  }) async {
    final db = executor ?? await _db;

    return db.insert(
      'payments',
      payment.toMap(),
      conflictAlgorithm:
          ConflictAlgorithm.replace,
    );
  }

  Future<void> updatePayment(
    Payment payment, {
    DatabaseExecutor? executor,
  }) async {
    final db = executor ?? await _db;

    await db.update(
      'payments',
      payment.toMap(),
      where: 'id = ?',
      whereArgs: [payment.id],
    );
  }

  Future<void> deletePayment(
    int id, {
    DatabaseExecutor? executor,
  }) async {
    final db = executor ?? await _db;

    await db.delete(
      'payments',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Payment>> getDebtPayments(
    int debtId,
  ) async {
    final db = await _db;

    final result = await db.query(
      'payments',
      where: 'debtId = ?',
      whereArgs: [debtId],
      orderBy: 'paymentDate DESC',
    );

    return result
        .map((e) => Payment.fromMap(e))
        .toList();
  }

  Future<List<Payment>> getCustomerPayments(
    int customerId,
  ) async {
    final db = await _db;

    final result = await db.query(
      'payments',
      where: 'customerId = ?',
      whereArgs: [customerId],
      orderBy: 'paymentDate DESC',
    );

    return result
        .map((e) => Payment.fromMap(e))
        .toList();
  }

  Future<double> getDebtPaidAmount(
    int debtId,
  ) async {
    final db = await _db;

    final result = await db.rawQuery(
      '''
      SELECT IFNULL(SUM(amount),0) AS total
      FROM payments
      WHERE debtId = ?
      ''',
      [debtId],
    );

    return (result.first['total'] as num)
        .toDouble();
  }

  Future<String> generateReference() async {
    final db = await _db;

    final result = await db.rawQuery(
      '''
      SELECT MAX(id) AS id
      FROM payments
      ''',
    );

    final next =
        ((result.first['id'] as int?) ?? 0) + 1;

    return 'PAY${next.toString().padLeft(6, '0')}';
  }

  Future<List<Payment>> getAllPayments() async {
  final db = await _db;

  final result = await db.query(
    'payments',
    orderBy: 'paymentDate DESC',
  );

  return result
      .map((e) => Payment.fromMap(e))
      .toList();
}
}