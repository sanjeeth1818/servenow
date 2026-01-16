class RatingModel {
  final int id;
  final int serviceRequestId;
  final int userId;
  final int providerId;
  final int rating;
  final String? review;
  final DateTime createdAt;
  final String? userName;
  final String? userImage;
  final String? providerName;
  final String? serviceTitle;

  RatingModel({
    required this.id,
    required this.serviceRequestId,
    required this.userId,
    required this.providerId,
    required this.rating,
    this.review,
    required this.createdAt,
    this.userName,
    this.userImage,
    this.providerName,
    this.serviceTitle,
  });

  factory RatingModel.fromJson(Map<String, dynamic> json) {
    return RatingModel(
      id: int.parse(json['id'].toString()),
      serviceRequestId: int.parse(json['service_request_id'].toString()),
      userId: int.parse(json['user_id'].toString()),
      providerId: int.parse(json['provider_id'].toString()),
      rating: int.parse(json['rating'].toString()),
      review: json['review'],
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toString()),
      userName: json['user_name'],
      userImage: json['user_image'],
      providerName: json['provider_name'],
      serviceTitle: json['service_title'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'service_request_id': serviceRequestId,
      'user_id': userId,
      'provider_id': providerId,
      'rating': rating,
      'review': review,
    };
  }
}

