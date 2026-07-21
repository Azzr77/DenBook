import '../../repositories/customer_repository.dart';
import '../../repositories/debt_repository.dart';
import '../../repositories/payment_repository.dart';
import '../../repositories/user_repository.dart';
import '../../models/dashboard_activity.dart';

class DashboardService {
  DashboardService._();

  static final DashboardService instance =
      DashboardService._();

  final CustomerRepository _customers =
      CustomerRepository.instance;

  final DebtRepository _debts =
      DebtRepository.instance;

  final PaymentRepository _payments =
      PaymentRepository.instance;

  final UserRepository _users =
      UserRepository.instance;

  Future<double> totalOutstandingDebt() async {
    final debts = await _debts.getAllDebts();

    return debts.fold<double>(
      0,
      (sum, debt) => sum + debt.balance,
    );
  }

  Future<double> todaysCollections() async {
    final payments =
        await _payments.getAllPayments();

    final today = DateTime.now();

    return payments
        .where(
          (payment) =>
              payment.paymentDate.year ==
                  today.year &&
              payment.paymentDate.month ==
                  today.month &&
              payment.paymentDate.day ==
                  today.day,
        )
        .fold<double>(
          0,
          (sum, payment) =>
              sum + payment.amount,
        );
  }

  Future<int> totalCustomers() async {
    final customers =
        await _customers.getAllCustomers();

    return customers.length;
  }

  Future<int> totalUsers() async {
    final users =
        await _users.getAllUsers();

    return users.length;
  }

  Future<int> totalDebts() async {
    final debts =
        await _debts.getAllDebts();

    return debts.length;
  }

  Future<double> monthlyCollections() async {
    final payments =
        await _payments.getAllPayments();

    final now = DateTime.now();

    return payments
        .where(
          (payment) =>
              payment.paymentDate.year ==
                  now.year &&
              payment.paymentDate.month ==
                  now.month,
        )
        .fold<double>(
          0,
          (sum, payment) =>
              sum + payment.amount,
        );
  }
  Future<List<DashboardActivity>> recentActivity() async {
  final List<DashboardActivity> activity = [];

  final customers = await _customers.getAllCustomers();

  final customerMap = {
    for (final c in customers) c.id!: c.fullName,
  };

  final debts = await _debts.getAllDebts();

  for (final debt in debts) {
    activity.add(
      DashboardActivity(
        title: "Debt Recorded",
        subtitle:
            "${customerMap[debt.customerId] ?? "Unknown Customer"} • KSh ${debt.amount.toStringAsFixed(2)}",
        dateTime: debt.createdAt,
        isPayment: false,
      ),
    );
  }

  final payments = await _payments.getAllPayments();

  for (final payment in payments) {
    activity.add(
      DashboardActivity(
        title: "Payment Received",
        subtitle:
            "${customerMap[payment.customerId] ?? "Unknown Customer"} • KSh ${payment.amount.toStringAsFixed(2)}",
        dateTime: payment.paymentDate,
        isPayment: true,
      ),
    );
  }

  activity.sort(
    (a, b) => b.dateTime.compareTo(a.dateTime),
  );

  return activity.take(10).toList();
}
}