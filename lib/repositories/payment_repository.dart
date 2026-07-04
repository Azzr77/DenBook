import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../core/database/database_helper.dart';
import '../models/payment.dart';

class PaymentRepository {
  PaymentRepository._();

  static final PaymentRepository instance = PaymentRepository._();

  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  Future<Database> get _db async => _databaseHelper.database;

  Future<int> createPayment(Payment payment) async {
    final db = await _db;

    return await db.insert(
      'payments',
      payment.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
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

  Future<double> getTotalPaidForDebt(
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

    return (result.first['total'] as num).toDouble();
  }

  Future<String> generateReference() async {
    final db = await _db;

    final result = await db.rawQuery(
      '''
      SELECT MAX(id) AS id
      FROM payments
      ''',
    );

    final nextId =
        ((result.first['id'] as int?) ?? 0) + 1;

    return 'PAY${nextId.toString().padLeft(6, '0')}';
  }

  Future<void> deletePayment(int id) async {
    final db = await _db;

    await db.delete(
      'payments',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}