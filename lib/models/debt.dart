class Debt {
  final int? id;

  final int customerId;

  final String reference;

  final String description;

  final String? notes;

  final double amount;

  final double balance;

  final DateTime debtDate;

  final DateTime dueDate;

  final DateTime createdAt;

  final DateTime updatedAt;

  final bool isPaid;

  const Debt({
    this.id,
    required this.customerId,
    required this.reference,
    required this.description,
    this.notes,
    required this.amount,
    required this.balance,
    required this.debtDate,
    required this.dueDate,
    required this.createdAt,
    required this.updatedAt,
    this.isPaid = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customerId': customerId,
      'reference': reference,
      'description': description,
      'notes': notes,
      'amount': amount,
      'balance': balance,
      'debtDate': debtDate.toIso8601String(),
      'dueDate': dueDate.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isPaid': isPaid ? 1 : 0,
    };
  }

  factory Debt.fromMap(Map<String, dynamic> map) {
    return Debt(
      id: map['id'] as int?,
      customerId: map['customerId'] as int,
      reference: map['reference'] as String,
      description: map['description'] as String,
      notes: map['notes'] as String?,
      amount: (map['amount'] as num).toDouble(),
      balance: (map['balance'] as num).toDouble(),
      debtDate: DateTime.parse(map['debtDate'] as String),
      dueDate: DateTime.parse(map['dueDate'] as String),
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
      isPaid: map['isPaid'] == 1,
    );
  }

  Debt copyWith({
    int? id,
    int? customerId,
    String? reference,
    String? description,
    String? notes,
    double? amount,
    double? balance,
    DateTime? debtDate,
    DateTime? dueDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isPaid,
  }) {
    return Debt(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      reference: reference ?? this.reference,
      description: description ?? this.description,
      notes: notes ?? this.notes,
      amount: amount ?? this.amount,
      balance: balance ?? this.balance,
      debtDate: debtDate ?? this.debtDate,
      dueDate: dueDate ?? this.dueDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isPaid: isPaid ?? this.isPaid,
    );
  }
}