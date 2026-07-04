class Customer {
  final int? id;
  final String customerCode;
  final String fullName;
  final String phone;
  final String? email;
  final String? idNumber;
  final String? address;
  final String? notes;
  final double creditLimit;
  final double balance;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Customer({
    this.id,
    required this.customerCode,
    required this.fullName,
    required this.phone,
    this.email,
    this.idNumber,
    this.address,
    this.notes,
    this.creditLimit = 0,
    this.balance = 0,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customerCode': customerCode,
      'fullName': fullName,
      'phone': phone,
      'email': email,
      'idNumber': idNumber,
      'address': address,
      'notes': notes,
      'creditLimit': creditLimit,
      'balance': balance,
      'isActive': isActive ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Customer.fromMap(Map<String, dynamic> map) {
    return Customer(
      id: map['id'] as int?,
      customerCode: map['customerCode'] as String,
      fullName: map['fullName'] as String,
      phone: map['phone'] as String,
      email: map['email'] as String?,
      idNumber: map['idNumber'] as String?,
      address: map['address'] as String?,
      notes: map['notes'] as String?,
      creditLimit: (map['creditLimit'] as num).toDouble(),
      balance: (map['balance'] as num).toDouble(),
      isActive: map['isActive'] == 1,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    );
  }

  Customer copyWith({
    int? id,
    String? customerCode,
    String? fullName,
    String? phone,
    String? email,
    String? idNumber,
    String? address,
    String? notes,
    double? creditLimit,
    double? balance,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Customer(
      id: id ?? this.id,
      customerCode: customerCode ?? this.customerCode,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      idNumber: idNumber ?? this.idNumber,
      address: address ?? this.address,
      notes: notes ?? this.notes,
      creditLimit: creditLimit ?? this.creditLimit,
      balance: balance ?? this.balance,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}