import '../database/database_helper.dart';

import '../../models/customer.dart';
import '../../models/debt.dart';
import '../../models/payment.dart';

import '../../repositories/customer_repository.dart';
import '../../repositories/debt_repository.dart';
import '../../repositories/payment_repository.dart';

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

  Future<void> receivePayment({
    required Customer customer,
    required Debt debt,
    required double amount,
    String? notes,
  }) async {
    if (customer.id == null) {
      throw Exception('Customer has not been saved.');
    }

    if (debt.id == null) {
      throw Exception('Debt has not been saved.');
    }

    if (amount <= 0) {
      throw Exception(
        'Payment amount must be greater than zero.',
      );
    }

    if (amount > debt.balance) {
      throw Exception(
        'Payment cannot exceed the outstanding balance.',
      );
    }

    final payment = Payment(
      customerId: customer.id!,
      debtId: debt.id!,
      reference: await generateReference(),
      amount: amount,
      paymentDate: DateTime.now(),
      notes: notes?.trim(),
      createdAt: DateTime.now(),
    );

    final db =
        await DatabaseHelper.instance.database;

    await db.transaction((txn) async {
      // Save payment
      await _paymentRepository.createPayment(
        payment,
        executor: txn,
      );

      // Update debt
      final newDebtBalance =
          debt.balance - amount;

      await _debtRepository.updateDebt(
        debt.copyWith(
          balance:
              newDebtBalance < 0 ? 0 : newDebtBalance,
          isPaid: newDebtBalance <= 0,
          updatedAt: DateTime.now(),
        ),
        executor: txn,
      );

      // Update customer
      final newCustomerBalance =
          customer.balance - amount;

      await _customerRepository.updateCustomer(
        customer.copyWith(
          balance: newCustomerBalance < 0
              ? 0
              : newCustomerBalance,
          updatedAt: DateTime.now(),
        ),
        executor: txn,
      );
    });
  }
}