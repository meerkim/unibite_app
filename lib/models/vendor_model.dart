import 'package:unibite3/models/user_model.dart';
import 'package:unibite3/models/menu_item_model.dart';

class Vendor {
  final int id;
  final String name;
  final String email;
  final String phone;
  final String? profileImage;
  final bool isActive;
  final bool isApproved;
  final VendorDetails details;
  final List<MenuItem>? menuItems;
  final double? distance; // For location-based search

  Vendor({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.profileImage,
    required this.isActive,
    required this.isApproved,
    required this.details,
    this.menuItems,
    this.distance,
  });

  factory Vendor.fromJson(Map<String, dynamic> json) {
    return Vendor(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      profileImage: json['profile_image'],
      isActive: json['is_active'] ?? true,
      isApproved: json['is_approved'] ?? true,
      details: VendorDetails.fromJson(
        json['vendor_details'] ?? json,
      ),
      menuItems: json['menu_items'] != null
          ? (json['menu_items'] as List)
              .map((item) => MenuItem.fromJson(item))
              .toList()
          : null,
      distance: json['distance']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'profile_image': profileImage,
      'is_active': isActive,
      'is_approved': isApproved,
      'vendor_details': details.toJson(),
      'menu_items': menuItems?.map((item) => item.toJson()).toList(),
      'distance': distance,
    };
  }

  // Convert User to Vendor
  factory Vendor.fromUser(User user) {
    return Vendor(
      id: user.id,
      name: user.name,
      email: user.email,
      phone: user.phone,
      profileImage: user.profileImage,
      isActive: user.isActive,
      isApproved: user.isApproved,
      details: user.vendorDetails!,
    );
  }
}

// Already defined in user_model.dart but included here for completeness
class VendorDetails {
  final int id;
  final String businessName;
  final String address;
  final double? latitude;
  final double? longitude;
  final List<String> cuisineTypes;
  final double rating;
  final int totalRatings;
  final String? logo;
  final String? description;
  final Map<String, dynamic>? openingHours;
  final bool? isOpenNow;

  VendorDetails({
    required this.id,
    required this.businessName,
    required this.address,
    this.latitude,
    this.longitude,
    required this.cuisineTypes,
    required this.rating,
    required this.totalRatings,
    this.logo,
    this.description,
    this.openingHours,
    this.isOpenNow,
  });

  factory VendorDetails.fromJson(Map<String, dynamic> json) {
    return VendorDetails(
      id: json['id'] ?? 0,
      businessName: json['business_name'] ?? '',
      address: json['address'] ?? '',
      latitude: json['location']?['latitude']?.toDouble() ??
          json['latitude']?.toDouble(),
      longitude: json['location']?['longitude']?.toDouble() ??
          json['longitude']?.toDouble(),
      cuisineTypes: json['cuisine_types'] != null
          ? List<String>.from(json['cuisine_types'])
          : [],
      rating: (json['rating']?['average'] ?? json['rating'] ?? 0).toDouble(),
      totalRatings:
          json['rating']?['total_ratings'] ?? json['total_ratings'] ?? 0,
      logo: json['logo'],
      description: json['description'],
      openingHours: json['opening_hours'],
      isOpenNow: json['is_open_now'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'business_name': businessName,
      'address': address,
      'location': {
        'latitude': latitude,
        'longitude': longitude,
      },
      'cuisine_types': cuisineTypes,
      'rating': {
        'average': rating,
        'total_ratings': totalRatings,
      },
      'logo': logo,
      'description': description,
      'opening_hours': openingHours,
      'is_open_now': isOpenNow,
    };
  }

  // Check if vendor is open at a specific time
  bool isOpenAt(DateTime dateTime) {
    if (openingHours == null) return false;

    final dayName = _getDayName(dateTime.weekday);
    final hours = openingHours![dayName];

    if (hours == null || hours['open'] == null || hours['close'] == null) {
      return false;
    }

    final currentTime = TimeOfDay(
      hour: dateTime.hour,
      minute: dateTime.minute,
    );
    final openTime = _parseTime(hours['open']);
    final closeTime = _parseTime(hours['close']);

    if (openTime == null || closeTime == null) return false;

    final currentMinutes = currentTime.hour * 60 + currentTime.minute;
    final openMinutes = openTime.hour * 60 + openTime.minute;
    final closeMinutes = closeTime.hour * 60 + closeTime.minute;

    return currentMinutes >= openMinutes && currentMinutes <= closeMinutes;
  }

  String _getDayName(int weekday) {
    const days = [
      'monday',
      'tuesday',
      'wednesday',
      'thursday',
      'friday',
      'saturday',
      'sunday'
    ];
    return days[weekday - 1];
  }

  TimeOfDay? _parseTime(String timeString) {
    try {
      final parts = timeString.split(':');
      return TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      );
    } catch (e) {
      return null;
    }
  }

  // Get distance in readable format
  String getDistanceText() {
    // This would be calculated from user's location
    return 'Calculating...';
  }
}

// For Flutter TimeOfDay
class TimeOfDay {
  final int hour;
  final int minute;

  TimeOfDay({required this.hour, required this.minute});
}
