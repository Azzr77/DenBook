class Business {
  final int? id;
  final String businessName;
  final String ownerName;
  final String phone;
  final String address;
  final String currency;
  final String? logo;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Business({
    this.id,
    required this.businessName,
    required this.ownerName,
    required this.phone,
    required this.address,
    required this.currency,
    this.logo,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Business.fromMap(Map<String, dynamic> map) {
    return Business(
      id: map['id'] as int?,
      businessName: map['businessName'] as String,
      ownerName: map['ownerName'] as String,
      phone: map['phone'] as String,
      address: map['address'] as String,
      currency: map['currency'] as String,
      logo: map['logo'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'businessName': businessName,
      'ownerName': ownerName,
      'phone': phone,
      'address': address,
      'currency': currency,
      'logo': logo,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  Business copyWith({
    int? id,
    String? businessName,
    String? ownerName,
    String? phone,
    String? address,
    String? currency,
    String? logo,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Business(
      id: id ?? this.id,
      businessName: businessName ?? this.businessName,
      ownerName: ownerName ?? this.ownerName,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      currency: currency ?? this.currency,
      logo: logo ?? this.logo,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'Business(id: $id, businessName: $businessName)';
  }
}