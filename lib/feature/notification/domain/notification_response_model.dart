class GetNotificationResponseModel {
  bool? success;
  String? message;
  List<NotificationData>? data;

  GetNotificationResponseModel({this.success, this.message, this.data});

  factory GetNotificationResponseModel.fromJson(Map<String, dynamic> json) {
    return GetNotificationResponseModel(
      success: json['success'],
      message: json['message'],
      data: json['data'] != null
          ? List<NotificationData>.from(
          json['data'].map((item) => NotificationData.fromJson(item)))
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data?.map((item) => item.toJson()).toList(),
    };
  }
}

class NotificationData {
  String? id;
  String? userId;
  String? title;
  String? body;
  bool? isRead;
  String? createdAt;
  String? updatedAt;
  int? v;

  NotificationData({
    this.id,
    this.userId,
    this.title,
    this.body,
    this.isRead,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory NotificationData.fromJson(Map<String, dynamic> json) {
    return NotificationData(
      id: json['_id'],
      userId: json['userId'],
      title: json['title'],
      body: json['body'],
      isRead: json['isRead'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
      v: json['__v'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'userId': userId,
      'title': title,
      'body': body,
      'isRead': isRead,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      '__v': v,
    };
  }
}
