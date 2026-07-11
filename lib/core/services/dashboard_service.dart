import '../../repositories/customer_repository.dart';
import '../../repositories/debt_repository.dart';
import '../../repositories/payment_repository.dart';
import '../../repositories/user_repository.dart';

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
}