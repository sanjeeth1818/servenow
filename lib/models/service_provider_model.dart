class ServiceProviderModel {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String? profileImage;
  final String? address;
  final double? latitude;
  final double? longitude;
  final String serviceCategory;
  final int experienceYears;
  final String? skills;
  final String? description;
  final double? hourlyRate;
  final bool isVerified;
  final bool isActive;
  final bool isAvailable;
  final double rating;
  final int totalJobs;
  final double? distance;
  final DateTime createdAt;

  ServiceProviderModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.profileImage,
    this.address,
    this.latitude,
    this.longitude,
    required this.serviceCategory,
    required this.experienceYears,
    this.skills,
    this.description,
    this.hourlyRate,
    required this.isVerified,
    required this.isActive,
    required this.isAvailable,
    required this.rating,
    required this.totalJobs,
    this.distance,
    required this.createdAt,
  });

  factory ServiceProviderModel.fromJson(Map<String, dynamic> json) {
    return ServiceProviderModel(
      id: int.parse(json['id'].toString()),
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      profileImage: json['profile_image'],
      address: json['address'],
      latitude: json['latitude'] != null ? double.tryParse(json['latitude'].toString()) : null,
      longitude: json['longitude'] != null ? double.tryParse(json['longitude'].toString()) : null,
      serviceCategory: json['service_category']?.toString() ?? '',
      experienceYears: int.parse(json['experience_years']?.toString() ?? '0'),
      skills: json['skills'],
      description: json['description'],
      hourlyRate: json['hourly_rate'] != null ? double.tryParse(json['hourly_rate'].toString()) : null,
      isVerified: json['is_verified'].toString() == '1',
      isActive: json['is_active'].toString() == '1',
      isAvailable: json['is_available'].toString() == '1',
      rating: json['rating'] != null ? double.tryParse(json['rating'].toString()) ?? 0.0 : 0.0,
      totalJobs: int.parse(json['total_jobs']?.toString() ?? '0'),
      distance: json['distance'] != null ? double.tryParse(json['distance'].toString()) : null,
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'service_category': serviceCategory,
      'experience_years': experienceYears,
      'skills': skills,
      'description': description,
      'hourly_rate': hourlyRate,
      'is_available': isAvailable ? 1 : 0,
    };
  }
}

