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