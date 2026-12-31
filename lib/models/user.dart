import '../utils/helpers.dart';

class User {
  final int id;
  final String name;
  final String email;
  final String role;

  const User({
    required this.id,
    required this.name,
    this.email = '',
    this.role = 'pelamar',
  });

  bool get isAdmin => role.toLowerCase() == 'admin';

  String get roleLabel => isAdmin ? 'Administrator' : 'Pelamar';

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: parseInt(json['id']) ?? 0,
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? 'pelamar',
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'email': email, 'role': role};
  }

  Map<String, dynamic> toMap() {
    return {'user_id': id, 'name': name, 'email': email, 'role': role};
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: parseInt(map['user_id']) ?? 0,
      name: map['name']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      role: map['role']?.toString() ?? 'pelamar',
    );
  }
}
