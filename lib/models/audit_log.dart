class AuditLog {
  final int? id;
  final int userId;
  final String action;
  final String tableName;
  final int? recordId;
  final String? description;
  final DateTime createdAt;

  const AuditLog({
    this.id,
    required this.userId,
    required this.action,
    required this.tableName,
    this.recordId,
    this.description,
    required this.createdAt,
  });

  factory AuditLog.fromMap(Map<String, dynamic> map) {
    return AuditLog(
      id: map['id'] as int?,
      userId: map['userId'] as int,
      action: map['action'] as String,
      tableName: map['tableName'] as String,
      recordId: map['recordId'] as int?,
      description: map['description'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'action': action,
      'tableName': tableName,
      'recordId': recordId,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  AuditLog copyWith({
    int? id,
    int? userId,
    String? action,
    String? tableName,
    int? recordId,
    String? description,
    DateTime? createdAt,
  }) {
    return AuditLog(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      action: action ?? this.action,
      tableName: tableName ?? this.tableName,
      recordId: recordId ?? this.recordId,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'AuditLog(userId: $userId, action: $action, table: $tableName)';
  }
}