import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../core/database/database_helper.dart';
import '../models/customer.dart';

class CustomerRepository {
  CustomerRepository._();

  static final CustomerRepository instance = CustomerRepository._();

  Future<int> createCustomer(
    Customer customer, {
    DatabaseExecutor? executor,
  }) async {
    final db = executor ?? await DatabaseHelper.instance.database;

    return db.insert(
      'customers',
      customer.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<Customer?> getCustomer(int id) async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.query(
      'customers',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) {
      return null;
    }

    return Customer.fromMap(result.first);
  }

  Future<Customer?> getCustomerByCode(String code) async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.query(
      'customers',
      where: 'customerCode = ?',
      whereArgs: [code],
      limit: 1,
    );

    if (result.isEmpty) {
      return null;
    }

    return Customer.fromMap(result.first);
  }

  Future<List<Customer>> getAllCustomers() async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.query(
      'customers',
      orderBy: 'fullName ASC',
    );

    return result.map(Customer.fromMap).toList();
  }

  Future<List<Customer>> searchCustomers(String keyword) async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.query(
      'customers',
      where: '''
        fullName LIKE ?
        OR phone LIKE ?
        OR customerCode LIKE ?
      ''',
      whereArgs: [
        '%$keyword%',
        '%$keyword%',
        '%$keyword%',
      ],
      orderBy: 'fullName ASC',
    );

    return result.map(Customer.fromMap).toList();
  }

  Future<void> updateCustomer(
    Customer customer, {
    DatabaseExecutor? executor,
  }) async {
    final db = executor ?? await DatabaseHelper.instance.database;

    await db.update(
      'customers',
      customer.toMap(),
      where: 'id = ?',
      whereArgs: [customer.id],
    );
  }

  Future<void> updateBalance(
    int customerId,
    double newBalance, {
    DatabaseExecutor? executor,
  }) async {
    final db = executor ?? await DatabaseHelper.instance.database;

    await db.update(
      'customers',
      {
        'balance': newBalance,
        'updatedAt': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [customerId],
    );
  }

  Future<void> setCustomerActive(
    int customerId,
    bool active, {
    DatabaseExecutor? executor,
  }) async {
    final db = executor ?? await DatabaseHelper.instance.database;

    await db.update(
      'customers',
      {
        'isActive': active ? 1 : 0,
        'updatedAt': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [customerId],
    );
  }

  Future<int> getNextCustomerNumber() async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.rawQuery(
      '''
      SELECT COUNT(*) AS total
      FROM customers
      ''',
    );

    final total = result.first['total'] as int;

    return total + 1;
  }

  Future<String> generateCustomerCode() async {
    final number = await getNextCustomerNumber();

    return 'CUS${number.toString().padLeft(4, '0')}';
  }
}