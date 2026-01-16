class NotificationModel {
  final int id;
  final String userType;
  final int userId;
  final String title;
  final String message;
  final String? type;
  final int? referenceId;
  final bool isRead;
  final DateTime createdAt;

  NotificationModel({
    required this.id,
    required this.userType,
    required this.userId,
    required this.title,
    required this.message,
    this.type,
    this.referenceId,
    required this.isRead,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: int.parse(json['id'].toString()),
      userType: json['user_type'] ?? '',
      userId: int.parse(json['user_id'].toString()),
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      type: json['type'],
      referenceId: json['reference_id'] != null ? int.tryParse(json['reference_id'].toString()) : null,
      isRead: json['is_read'].toString() == '1',
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toString()),
    );
  }
}

