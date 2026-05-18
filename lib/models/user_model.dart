class UserModel {
  final String id, name, email, role;
  final String? phone, address, avatar;

  UserModel({required this.id, required this.name, required this.email,
      required this.role, this.phone, this.address, this.avatar});

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
    id:      j['id']?.toString() ?? j['_id']?.toString() ?? '',
    name:    j['name'] ?? j['username'] ?? '',
    email:   j['email'] ?? '',
    role:    j['role'] ?? 'user',
    phone:   j['phone']?.toString(),
    address: j['address'],
    avatar:  j['avatar'] ?? j['profile_picture'],
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'email': email,
    'role': role, 'phone': phone, 'address': address,
  };

  bool get isAdmin => role.toLowerCase() == 'admin';
}