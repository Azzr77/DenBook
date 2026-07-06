import '../database/database_helper.dart';

import '../../models/payment.dart';

import '../../repositories/payment_repository.dart';
import '../../repositories/debt_repository.dart';
import '../../repositories/customer_repository.dart';

class PaymentService {
  PaymentService._();

  static final PaymentService instance =
      PaymentService._();

  final PaymentRepository _paymentRepository =
      PaymentRepository.instance;

  final DebtRepository _debtRepository =
      DebtRepository.instance;

  final CustomerRepository _customerRepository =
      CustomerRepository.instance;

  Future<String> generateReference() {
    return _paymentRepository.generateReference();
  }

  Future<List<Payment>> getCustomerPayments(
    int customerId,
  ) {
    return _paymentRepository.getCustomerPayments(
      customerId,
    );
  }

  Future<List<Payment>> getDebtPayments(
    int debtId,
  ) {
    return _paymentRepository.getDebtPayments(
      debtId,
    );
  }

  Future<List<Payment>> getAllPayments() {
    return _paymentRepository.getAllPayments();
  }

  Future<void> recordPayment(
    Payment payment,
  ) async {
    final db =
        await DatabaseHelper.instance.database;

    await db.transaction((txn) async {
      // Save payment
      await _paymentRepository.createPayment(
        payment,
        executor: txn,
      );

      // Load debt
      final debt =
          await _debtRepository.getDebt(
        payment.debtId,
      );

      if (debt == null) {
        throw Exception(
          'Debt not found.',
        );
      }

      // Calculate new balance
      final newBalance =
          (debt.balance - payment.amount)
              .clamp(
                0,
                double.infinity,
              )
              .toDouble();

      final updatedDebt = debt.copyWith(
        balance: newBalance,
        isPaid: newBalance <= 0,
      );

      await _debtRepository.updateDebt(
        updatedDebt,
        executor: txn,
      );

      // Update customer balance
      final customer =
          await _customerRepository
              .getCustomer(
        payment.customerId,
      );

      if (customer != null) {
        final updatedCustomer =
            customer.copyWith(
          balance: newBalance +
              await _debtRepository
                  .getCustomerBalance(
            payment.customerId,
          ) -
              debt.balance,
        );

        await _customerRepository
            .updateCustomer(
          updatedCustomer,
          executor: txn,
        );
      }
    });
  }
}