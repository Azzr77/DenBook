class Payment {
  final int? id;

  final int customerId;

  final int debtId;

  final String reference;

  final double amount;

  final DateTime paymentDate;

  final String? notes;

  final DateTime createdAt;

  const Payment({
    this.id,
    required this.customerId,
    required this.debtId,
    required this.reference,
    required this.amount,
    required this.paymentDate,
    this.notes,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customerId': customerId,
      'debtId': debtId,
      'reference': reference,
      'amount': amount,
      'paymentDate': paymentDate.toIso8601String(),
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Payment.fromMap(Map<String, dynamic> map) {
    return Payment(
      id: map['id'] as int?,
      customerId: map['customerId'] as int,
      debtId: map['debtId'] as int,
      reference: map['reference'] as String,
      amount: (map['amount'] as num).toDouble(),
      paymentDate: DateTime.parse(map['paymentDate'] as String),
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  Payment copyWith({
    int? id,
    int? customerId,
    int? debtId,
    String? reference,
    double? amount,
    DateTime? paymentDate,
    String? notes,
    DateTime? createdAt,
  }) {
    return Payment(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      debtId: debtId ?? this.debtId,
      reference: reference ?? this.reference,
      amount: amount ?? this.amount,
      paymentDate: paymentDate ?? this.paymentDate,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}