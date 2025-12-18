class User {
  final String id;
  final String name;
  final String phone;
  final String password;
  double walletBalance; // ✏️ مو final
  final bool isAdmin;
  final DateTime createdAt;

  User({
    required this.id,
    required this.name,
    required this.phone,
    required this.password,
    required this.walletBalance, // ✏️ أزلت الـ default value
    required this.isAdmin,
    required this.createdAt,
  });
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'password': password,
      'walletBalance': walletBalance,
      'isAdmin': isAdmin ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      name: map['name'],
      phone: map['phone'],
      password: map['password'],
      walletBalance: map['walletBalance']?.toDouble() ?? 0.0,
      isAdmin: map['isAdmin'] == 1,
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}