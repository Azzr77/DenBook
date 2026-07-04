class LedgerTransaction {
  final int? id;
  final String referenceNo;
  final int customerId;
  final String type;
  final String description;
  final double amount;
  final double balanceBefore;
  final double balanceAfter;
  final int recordedBy;
  final DateTime createdAt;

  const LedgerTransaction({
    this.id,
    required this.referenceNo,
    required this.customerId,
    required this.type,
    required this.description,
    required this.amount,
    required this.balanceBefore,
    required this.balanceAfter,
    required this.recordedBy,
    required this.createdAt,
  });

  factory LedgerTransaction.fromMap(Map<String, dynamic> map) {
    return LedgerTransaction(
      id: map['id'] as int?,
      referenceNo: map['referenceNo'] as String,
      customerId: map['customerId'] as int,
      type: map['type'] as String,
      description: map['description'] as String,
      amount: (map['amount'] as num).toDouble(),
      balanceBefore: (map['balanceBefore'] as num).toDouble(),
      balanceAfter: (map['balanceAfter'] as num).toDouble(),
      recordedBy: map['recordedBy'] as int,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'referenceNo': referenceNo,
      'customerId': customerId,
      'type': type,
      'description': description,
      'amount': amount,
      'balanceBefore': balanceBefore,
      'balanceAfter': balanceAfter,
      'recordedBy': recordedBy,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  LedgerTransaction copyWith({
    int? id,
    String? referenceNo,
    int? customerId,
    String? type,
    String? description,
    double? amount,
    double? balanceBefore,
    double? balanceAfter,
    int? recordedBy,
    DateTime? createdAt,
  }) {
    return LedgerTransaction(
      id: id ?? this.id,
      referenceNo: referenceNo ?? this.referenceNo,
      customerId: customerId ?? this.customerId,
      type: type ?? this.type,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      balanceBefore: balanceBefore ?? this.balanceBefore,
      balanceAfter: balanceAfter ?? this.balanceAfter,
      recordedBy: recordedBy ?? this.recordedBy,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  bool get isDebt => type == 'DEBT';

  bool get isPayment => type == 'PAYMENT';

  @override
  String toString() {
    return 'LedgerTransaction(referenceNo: $referenceNo, type: $type, amount: $amount)';
  }
}