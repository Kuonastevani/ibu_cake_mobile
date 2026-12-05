enum UserRole { kasir, owner }

class UserModel {
  final int id;
  final String staffCode;
  final String name;
  final UserRole role;
  final bool isActive;

  const UserModel({
    required this.id,
    required this.staffCode,
    required this.name,
    required this.role,
    this.isActive = true,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] ?? 0,
        staffCode: json['staff_code'] ?? '',
        name: json['name'] ?? '',
        role: json['role'] == 'owner' ? UserRole.owner : UserRole.kasir,
        isActive: (json['is_active'] ?? 1) == 1 || json['is_active'] == true,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'staff_code': staffCode,
        'name': name,
        'role': role.name,
        'is_active': isActive,
      };
}
