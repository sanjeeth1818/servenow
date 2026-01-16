class ServiceRequestModel {
  final int id;
  final int userId;
  final int? providerId;
  final String category;
  final String title;
  final String? description;
  final String locationAddress;
  final double? latitude;
  final double? longitude;
  final String status;
  final DateTime? scheduledDate;
  final double? estimatedPrice;
  final double? finalPrice;
  final String paymentStatus;
  final String? paymentMethod;
  final DateTime createdAt;
  final DateTime? completedAt;
  final String? userName;
  final String? userPhone;
  final String? providerName;
  final String? providerPhone;
  final double? providerRating;

  ServiceRequestModel({
    required this.id,
    required this.userId,
    this.providerId,
    required this.category,
    required this.title,
    this.description,
    required this.locationAddress,
    this.latitude,
    this.longitude,
    required this.status,
    this.scheduledDate,
    this.estimatedPrice,
    this.finalPrice,
    required this.paymentStatus,
    this.paymentMethod,
    required this.createdAt,
    this.completedAt,
    this.userName,
    this.userPhone,
    this.providerName,
    this.providerPhone,
    this.providerRating,
  });

  factory ServiceRequestModel.fromJson(Map<String, dynamic> json) {
    return ServiceRequestModel(
      id: int.parse(json['id'].toString()),
      userId: int.parse(json['user_id'].toString()),
      providerId: json['provider_id'] != null ? int.tryParse(json['provider_id'].toString()) : null,
      category: json['category']?.toString() ?? '',
      title: json['title'] ?? '',
      description: json['description'],
      locationAddress: json['location_address'] ?? '',
      latitude: json['latitude'] != null ? double.tryParse(json['latitude'].toString()) : null,
      longitude: json['longitude'] != null ? double.tryParse(json['longitude'].toString()) : null,
      status: json['status'] ?? 'pending',
      scheduledDate: json['scheduled_date'] != null ? DateTime.tryParse(json['scheduled_date']) : null,
      estimatedPrice: json['estimated_price'] != null ? double.tryParse(json['estimated_price'].toString()) : null,
      finalPrice: json['final_price'] != null ? double.tryParse(json['final_price'].toString()) : null,
      paymentStatus: json['payment_status'] ?? 'pending',
      paymentMethod: json['payment_method'],
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toString()),
      completedAt: json['completed_at'] != null ? DateTime.tryParse(json['completed_at']) : null,
      userName: json['user_name'],
      userPhone: json['user_phone'],
      providerName: json['provider_name'],
      providerPhone: json['provider_phone'],
      providerRating: json['provider_rating'] != null ? double.tryParse(json['provider_rating'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'provider_id': providerId,
      'category': category,
      'title': title,
      'description': description,
      'location_address': locationAddress,
      'latitude': latitude,
      'longitude': longitude,
      'status': status,
      'scheduled_date': scheduledDate?.toIso8601String(),
      'estimated_price': estimatedPrice,
      'final_price': finalPrice,
      'payment_status': paymentStatus,
    };
  }
}

