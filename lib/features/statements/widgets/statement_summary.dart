class StatementSummary {
  final int customerId;

  final String customerCode;

  final String customerName;

  final String phone;

  // NEW
  final String businessName;

  final DateTime fromDate;

  final DateTime toDate;

  final double openingBalance;

  final double totalDebits;

  final double totalCredits;

  final double closingBalance;

  final List<StatementEntry> entries;

  const StatementSummary({
    required this.customerId,
    required this.customerCode,
    required this.customerName,
    required this.phone,
    required this.businessName,
    required this.fromDate,
    required this.toDate,
    required this.openingBalance,
    required this.totalDebits,
    required this.totalCredits,
    required this.closingBalance,
    required this.entries,
  });
}

class StatementEntry {
  final DateTime date;

  final String reference;

  final String description;

  final double debit;

  final double credit;

  final double runningBalance;

  final bool isPayment;

  const StatementEntry({
    required this.date,
    required this.reference,
    required this.description,
    required this.debit,
    required this.credit,
    required this.runningBalance,
    required this.isPayment,
  });
}
