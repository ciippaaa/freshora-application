import '../core/config/app_config.dart';
import '../core/utils/parsers.dart';

class AppUser {
  final int? id;
  final String name;
  final String email;
  final String role;
  final String? profilePicture;
  final String? phone;
  final String? address;

  AppUser({
    this.id,
    required this.name,
    required this.email,
    required this.role,
    this.profilePicture,
    this.phone,
    this.address,
  });

  bool get isAdmin =>
      AppConfig.adminRoles.contains(role.toLowerCase());

  factory AppUser.fromJson(Map<String, dynamic> j) {
    final r = j['role'];

    final photo = j['image'] ??
        j['profile_picture'] ??
        j['profilePicture'] ??
        j['foto'] ??
        j['photo'];

    return AppUser(
      id: toInt(j['id']),
      name: (j['name'] ?? j['username'] ?? '').toString(),
      email: (j['email'] ?? '').toString(),
      role: (r is Map
              ? r['name']
              : (r ?? j['role_name'] ?? 'user'))
          .toString(),
      profilePicture:
          photo == null || photo.toString().isEmpty
              ? null
              : photo.toString(),

      // Data tambahan user
      phone: (j['phone'] ?? j['nomor_hp'] ?? j['no_hp'])?.toString(),
      address: (j['address'] ?? j['alamat'])?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role,
        'image': profilePicture,
        'phone': phone,
        'address': address,
      };

  AppUser copyWith({
    int? id,
    String? name,
    String? email,
    String? role,
    String? profilePicture,
    String? phone,
    String? address,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      profilePicture: profilePicture ?? this.profilePicture,
      phone: phone ?? this.phone,
      address: address ?? this.address,
    );
  }
}