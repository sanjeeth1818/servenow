class MessageModel {
  final int id;
  final int serviceRequestId;
  final String senderType;
  final int senderId;
  final String message;
  final bool isRead;
  final DateTime createdAt;
  final String? senderName;
  final String? senderImage;

  MessageModel({
    required this.id,
    required this.serviceRequestId,
    required this.senderType,
    required this.senderId,
    required this.message,
    required this.isRead,
    required this.createdAt,
    this.senderName,
    this.senderImage,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: int.parse(json['id'].toString()),
      serviceRequestId: int.parse(json['service_request_id'].toString()),
      senderType: json['sender_type'] ?? '',
      senderId: int.parse(json['sender_id'].toString()),
      message: json['message'] ?? '',
      isRead: json['is_read'].toString() == '1',
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toString()),
      senderName: json['sender_name'],
      senderImage: json['sender_image'],
    );
  }
}

