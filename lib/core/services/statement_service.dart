import '../../models/customer.dart';
import '../../models/debt.dart';
import '../../models/payment.dart';
import '../../models/statement_entry.dart';
import '../../models/statement_summary.dart';

import '../../repositories/debt_repository.dart';
import '../../repositories/payment_repository.dart';
import '../../repositories/business_repository.dart';

class StatementService {
  StatementService._();

  static final StatementService instance =
      StatementService._();

  
  final DebtRepository _debtRepository =
      DebtRepository.instance;

  final PaymentRepository _paymentRepository =
      PaymentRepository.instance;

  final BusinessRepository _businessRepository =
    BusinessRepository.instance;

  Future<StatementSummary> generateStatement({
    required Customer customer,
    required DateTime fromDate,
    required DateTime toDate,
  })  
    async {

    
    final business =
        await _businessRepository.getBusiness();

    final debts =
        await _debtRepository.getCustomerDebts(
      customer.id!,
    );

    final payments =
        await _paymentRepository.getCustomerPayments(
      customer.id!,
    );

    final filteredDebts = debts.where((debt) {
      return !debt.debtDate.isBefore(fromDate) &&
          !debt.debtDate.isAfter(toDate);
    }).toList();

    final filteredPayments =
        payments.where((payment) {
      return !payment.paymentDate
              .isBefore(fromDate) &&
          !payment.paymentDate
              .isAfter(toDate);
    }).toList();

    final entries = _buildEntries(
      debts: filteredDebts,
      payments: filteredPayments,
    );
        double totalDebits = 0;

    double totalCredits = 0;

    for (final entry in entries) {
      totalDebits += entry.debit;
      totalCredits += entry.credit;
    }

    final openingBalance = 0.0;

    final closingBalance =
        entries.isEmpty
            ? openingBalance
            : entries.last.runningBalance;

    return StatementSummary(
  customerId: customer.id!,
  customerCode: customer.customerCode,
  customerName: customer.fullName,
  phone: customer.phone,
  businessName:
      business?.businessName ??
      'Business',
      fromDate: fromDate,
      toDate: toDate,
      openingBalance: openingBalance,
      totalDebits: totalDebits,
      totalCredits: totalCredits,
      closingBalance: closingBalance,
      entries: entries,
    );
  }

  List<StatementEntry> _buildEntries({
    required List<Debt> debts,
    required List<Payment> payments,
  }) {
        final List<StatementEntry> entries = [];

    for (final debt in debts) {
      entries.add(
        StatementEntry(
          date: debt.debtDate,
          reference: debt.reference,
          description: debt.description,
          debit: debt.amount,
          credit: 0,
          runningBalance: 0,
          isPayment: false,
        ),
      );
    }

    for (final payment in payments) {
      entries.add(
        StatementEntry(
          date: payment.paymentDate,
          reference: payment.reference,
          description: 'Payment Received',
          debit: 0,
          credit: payment.amount,
          runningBalance: 0,
          isPayment: true,
        ),
      );
    }

    entries.sort(
      (a, b) => a.date.compareTo(b.date),
    );

    double balance = 0;

    final List<StatementEntry> result = [];

    for (final entry in entries) {
      balance += entry.debit;
      balance -= entry.credit;

      result.add(
        StatementEntry(
          date: entry.date,
          reference: entry.reference,
          description: entry.description,
          debit: entry.debit,
          credit: entry.credit,
          runningBalance: balance,
          isPayment: entry.isPayment,
        ),
      );
    }

    return result;
      }
}