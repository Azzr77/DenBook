import 'package:flutter/material.dart';

import '../../core/services/customer_service.dart';
import '../../core/services/debt_service.dart';
import '../../core/services/payment_service.dart';

class DashboardProvider extends ChangeNotifier {
  int totalCustomers = 0;

  int totalUsers = 1;

  double outstandingDebt = 0;

  double todaysCollections = 0;

  bool loading = false;

  Future<void> load() async {
    loading = true;
    notifyListeners();

    try {
      final customers =
          await CustomerService.instance
              .getAllCustomers();

      totalCustomers = customers.length;

      final debts =
          await DebtService.instance
              .getAllDebts();

      outstandingDebt = 0;

      for (final debt in debts) {
        outstandingDebt += debt.balance;
      }

      final payments =
          await PaymentService.instance
              .getAllPayments();

      todaysCollections = 0;

      final today = DateTime.now();

      for (final payment in payments) {
        final date = payment.paymentDate;

        if (date.year == today.year &&
            date.month == today.month &&
            date.day == today.day) {
          todaysCollections +=
              payment.amount;
        }
      }
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}