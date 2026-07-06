import '../../models/debt.dart';
import '../../models/payment.dart';

import '../../repositories/customer_repository.dart';
import '../../repositories/debt_repository.dart';
import '../../repositories/payment_repository.dart';

import '../database/database_helper.dart';

class PaymentService {
  PaymentService._();

  static final PaymentService instance =
      PaymentService._();

  final DatabaseHelper _databaseHelper =
      DatabaseHelper.instance;

  final PaymentRepository _paymentRepository =
      PaymentRepository.instance;

  final DebtRepository _debtRepository =
      DebtRepository.instance;

  final CustomerRepository _customerRepository =
      CustomerRepository.instance;

  // ------------------------------------------------------------
  // READ
  // ------------------------------------------------------------

  Future<List<Payment>> getAllPayments() {
    return _paymentRepository.getAllPayments();
  }

  Future<List<Payment>> getCustomerPayments(
    int customerId,
  ) {
    return _paymentRepository
        .getCustomerPayments(customerId);
  }

  Future<List<Payment>> getDebtPayments(
    int debtId,
  ) {
    return _paymentRepository.getDebtPayments(
      debtId,
    );
  }

  // ------------------------------------------------------------
  // RECEIVE PAYMENT
  // ------------------------------------------------------------

  Future<void> receivePayment({
    required Debt debt,
    required double amount,
    required DateTime paymentDate,
    String? notes,
  }) async {
    if (amount <= 0) {
      throw Exception(
        'Payment amount must be greater than zero.',
      );
    }

    if (amount > debt.balance) {
      throw Exception(
        'Payment exceeds outstanding balance.',
      );
    }

    final db =
        await _databaseHelper.database;

    await db.transaction((txn) async {
      final reference =
          await _paymentRepository.generateReference();

      final payment = Payment(
        customerId: debt.customerId,
        debtId: debt.id!,
        reference: reference,
        amount: amount,
        paymentDate: paymentDate,
        notes: notes,
        createdAt: DateTime.now(),
      );

      await _paymentRepository.createPayment(
        payment,
        executor: txn,
      );

      final newBalance =
          debt.balance - amount;

      final updatedDebt =
          debt.copyWith(
        balance: newBalance,
        isPaid: newBalance <= 0,
      );

      await _debtRepository.updateDebt(
        updatedDebt,
        executor: txn,
      );

      final customerBalance =
          await _debtRepository
              .getCustomerBalance(
        debt.customerId,
      );

      await _customerRepository.updateBalance(
        debt.customerId,
        customerBalance,
        executor: txn,
      );
    });
  }

  // ------------------------------------------------------------
  // DELETE
  // ------------------------------------------------------------

    // ------------------------------------------------------------
  // UPDATE PAYMENT
  // ------------------------------------------------------------

  Future<void> updatePayment({
    required Payment payment,
    required double amount,
    required DateTime paymentDate,
    String? notes,
  }) async {
    if (amount <= 0) {
      throw Exception(
        'Payment amount must be greater than zero.',
      );
    }

    final db = await _databaseHelper.database;

    await db.transaction((txn) async {
      final debt = await _debtRepository.getDebt(
        payment.debtId,
      );

      if (debt == null) {
        throw Exception('Debt not found.');
      }

      final difference =
          amount - payment.amount;

      final newDebtBalance =
          debt.balance - difference;

      if (newDebtBalance < 0) {
        throw Exception(
          'Payment exceeds outstanding balance.',
        );
      }

      final updatedPayment =
          payment.copyWith(
        amount: amount,
        paymentDate: paymentDate,
        notes: notes,
      );

      await _paymentRepository.updatePayment(
        updatedPayment,
        executor: txn,
      );

      await _debtRepository.updateDebt(
        debt.copyWith(
          balance: newDebtBalance,
          isPaid: newDebtBalance <= 0,
        ),
        executor: txn,
      );

      final customerBalance =
          await _debtRepository
              .getCustomerBalance(
        debt.customerId,
      );

      await _customerRepository.updateBalance(
        debt.customerId,
        customerBalance,
        executor: txn,
      );
    });
  }

    // ------------------------------------------------------------
  // DELETE PAYMENT
  // ------------------------------------------------------------

  Future<void> deletePayment(
    Payment payment,
  ) async {
    final db = await _databaseHelper.database;

    await db.transaction((txn) async {
      final debt = await _debtRepository.getDebt(
        payment.debtId,
      );

      if (debt == null) {
        throw Exception(
          'Debt not found.',
        );
      }

      final restoredBalance =
          debt.balance + payment.amount;

      await _paymentRepository.deletePayment(
        payment.id!,
        executor: txn,
      );

      await _debtRepository.updateDebt(
        debt.copyWith(
          balance: restoredBalance,
          isPaid: false,
        ),
        executor: txn,
      );

      final customerBalance =
          await _debtRepository.getCustomerBalance(
        debt.customerId,
      );

      await _customerRepository.updateBalance(
        debt.customerId,
        customerBalance,
        executor: txn,
      );
    });
  }
}