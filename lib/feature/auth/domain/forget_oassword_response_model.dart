class ForgetPasswordResponseModel {
  final bool success;
  final String message;
  final dynamic data; // keep dynamic if backend sometimes returns object/string/null

  ForgetPasswordResponseModel({
    required this.success,
    required this.message,
    this.data,
  });

  factory ForgetPasswordResponseModel.fromJson(Map<String, dynamic> json) {
    return ForgetPasswordResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'], // can be String, Map, or null
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data,
    };
  }
}
