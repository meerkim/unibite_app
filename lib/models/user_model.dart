import 'vendor_model.dart';

class User {
  final int id;
  final String name;
  final String email;
  final String phone;
  final String role;
  final String? profileImage;
  final bool isActive;
  final bool isApproved;
  final VendorDetails? vendorDetails;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.profileImage,
    required this.isActive,
    required this.isApproved,
    this.vendorDetails,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      role: json['role'],
      profileImage: json['profile_image'],
      isActive: json['is_active'] ?? true,
      isApproved: json['is_approved'] ?? true,
      vendorDetails: json['vendor_details'] != null
          ? VendorDetails.fromJson(json['vendor_details'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'profile_image': profileImage,
      'is_active': isActive,
      'is_approved': isApproved,
      'vendor_details': vendorDetails?.toJson(),
    };
  }
}
