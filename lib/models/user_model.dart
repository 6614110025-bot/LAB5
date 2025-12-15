// ไฟล์ lib/models/user_model.dart

class User {
  final String name;
  final String email;
  final String? phone;
  final String password; // ✅ ต้องมี field นี้

  User({
    required this.name,
    required this.email,
    this.phone,
    required this.password, // ✅ ต้องมีตรงนี้
  });

  // ✅ ต้องมีตัวแปร static นี้เพื่อจำข้อมูล
  static List<User> mockUsers = []; 

  User copyWith({String? name, String? email, String? phone, String? password}) {
    return User(
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      password: password ?? this.password,
    );
  }
}