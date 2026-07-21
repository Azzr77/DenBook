import '../../core/database/database_helper.dart';

import '../../models/customer.dart';
import '../../models/debt.dart';

import '../../repositories/customer_repository.dart';
import '../../repositories/debt_repository.dart';

class DebtService {
  DebtService._();

  static final DebtService instance = DebtService._();

  final DebtRepository _debtRepository = DebtRepository.instance;
  final CustomerRepository _customerRepository =
      CustomerRepository.instance;
      final DatabaseHelper _databaseHelper =
    DatabaseHelper.instance;

  /// Creates a debt and updates the customer's balance
  /// as one atomic transaction.
  Future<Debt> createDebt({
    required Customer customer,
    required double amount,
    required String description,
    required DateTime debtDate,
    DateTime? dueDate,
    String? notes,
  }) async {
    if (customer.id == null) {
      throw Exception('Customer has not been saved.');
    }

    if (amount <= 0) {
      throw Exception(
        'Amount must be greater than zero.',
      );
    }

    if (description.trim().isEmpty) {
      throw Exception(
        'Description is required.',
      );
    }

    return DatabaseHelper.instance.transaction<Debt>(
      (txn) async {
        final reference =
    await _debtRepository.generateReference(
      executor: txn,
    );
        final now = DateTime.now();

        final debt = Debt(
          customerId: customer.id!,
          reference: reference,
          description: description.trim(),
          notes: notes?.trim(),
          amount: amount,
          balance: amount,
          debtDate: debtDate,
          dueDate: dueDate ?? debtDate,
          createdAt: now,
          updatedAt: now,
          isPaid: false,
        );

        final debtId =
            await _debtRepository.createDebt(
          debt,
          executor: txn,
        );

        final newBalance =
            customer.balance + amount;

        await _customerRepository.updateBalance(
          customer.id!,
          newBalance,
          executor: txn,
        );

        return debt.copyWith(
          id: debtId,
        );
      },
    );
  }

  Future<void> updateDebt(
    Debt debt,
  ) async {
    await _debtRepository.updateDebt(
      debt.copyWith(
        updatedAt: DateTime.now(),
      ),
    );
  }

  Future<void> deleteDebt(int id) async {
  final debt = await _debtRepository.getDebt(id);

  if (debt == null) {
    throw Exception('Debt not found.');
  }

  final hasPayments =
      await _debtRepository.hasPayments(id);

  if (hasPayments) {
    throw Exception(
      'This debt already has payments and cannot be deleted.',
    );
  }

  final db = await _databaseHelper.database;

  await db.transaction((txn) async {
    await _debtRepository.deleteDebtTransaction(
      debt,
      executor: txn,
    );
  });
}

  Future<Debt?> getDebt(
    int id,
  ) {
    return _debtRepository.getDebt(id);
  }

  Future<List<Debt>> getCustomerDebts(
    int customerId,
  ) {
    return _debtRepository.getCustomerDebts(
      customerId,
    );
  }

  Future<List<Debt>> getAllDebts() {
  return _debtRepository.getAllDebts();
}

  Future<List<Debt>> getOutstandingDebts(
    int customerId,
  ) {
    return _debtRepository
        .getOutstandingDebts(customerId);
  }

  Future<double> getCustomerBalance(
    int customerId,
  ) {
    return _debtRepository.getCustomerBalance(
      customerId,
    );
  }

  Future<String> generateReference() {
    return _debtRepository.generateReference();
  }
}