import '../../models/customer.dart';
import '../../repositories/customer_repository.dart';

class ReportService {
  ReportService._();

  static final ReportService instance =
      ReportService._();

  final CustomerRepository _customerRepository =
      CustomerRepository.instance;

  Future<List<Customer>> generateReport({
    required String reportType,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    switch (reportType) {
      case 'Outstanding Debts':
      case 'Payments':
      case 'Customer Balances':
        return await _customerRepository
            .getAllCustomers();

      default:
        return [];
    }
  }
}