class Connection {
  final String id;
  final String userId;
  final String name;
  final String role;
  final String? company;
  final String? avatarUrl;
  final DateTime connectedAt;
  final ConnectionType type;
  final List<String> sharedInterests;

  Connection({
    required this.id,
    required this.userId,
    required this.name,
    required this.role,
    this.company,
    this.avatarUrl,
    required this.connectedAt,
    required this.type,
    this.sharedInterests = const [],
  });

  String get displayRole {
    if (company != null && company!.isNotEmpty) {
      return '$role at $company';
    }
    return role;
  }
}

enum ConnectionType {
  innerCircle,
  pending,
  suggested,
}
