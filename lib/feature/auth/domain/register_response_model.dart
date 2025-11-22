class RegisterResponseModel {
  bool? success;
  String? message;
  Data? data;

  RegisterResponseModel({this.success, this.message, this.data});

  RegisterResponseModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> result = {};
    result['success'] = success;
    result['message'] = message;
    if (data != null) {
      result['data'] = data!.toJson();
    }
    return result;
  }
}

class Data {
  String? name;
  String? email;
  Avatar? avatar;
  VerificationInfo? verificationInfo;
  String? passwordResetToken;
  String? refreshToken;
  String? sId;
  DateTime? lastActive;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? iV;
  String? accessToken;

  Data({
    this.name,
    this.email,
    this.avatar,
    this.verificationInfo,
    this.passwordResetToken,
    this.refreshToken,
    this.sId,
    this.lastActive,
    this.createdAt,
    this.updatedAt,
    this.iV,
    this.accessToken,
  });

  Data.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    email = json['email'];
    avatar = json['avatar'] != null ? Avatar.fromJson(json['avatar']) : null;
    verificationInfo = json['verificationInfo'] != null
        ? VerificationInfo.fromJson(json['verificationInfo'])
        : null;
    passwordResetToken = json['password_reset_token'];
    refreshToken = json['refreshToken'];
    sId = json['_id'];
    lastActive = json['lastActive'] != null ? DateTime.tryParse(json['lastActive']) : null;
    createdAt = json['createdAt'] != null ? DateTime.tryParse(json['createdAt']) : null;
    updatedAt = json['updatedAt'] != null ? DateTime.tryParse(json['updatedAt']) : null;
    iV = json['__v'] is int ? json['__v'] : int.tryParse(json['__v'].toString());
    accessToken = json['accessToken'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> result = {};
    result['name'] = name;
    result['email'] = email;
    if (avatar != null) result['avatar'] = avatar!.toJson();
    if (verificationInfo != null) result['verificationInfo'] = verificationInfo!.toJson();
    result['password_reset_token'] = passwordResetToken;
    result['refreshToken'] = refreshToken;
    result['_id'] = sId;
    result['lastActive'] = lastActive?.toIso8601String();
    result['createdAt'] = createdAt?.toIso8601String();
    result['updatedAt'] = updatedAt?.toIso8601String();
    result['__v'] = iV;
    result['accessToken'] = accessToken;
    return result;
  }
}

class Avatar {
  String? publicId;
  String? url;

  Avatar({this.publicId, this.url});

  Avatar.fromJson(Map<String, dynamic> json) {
    publicId = json['public_id'];
    url = json['url'];
  }

  Map<String, dynamic> toJson() => {
    'public_id': publicId,
    'url': url,
  };
}

class VerificationInfo {
  bool? verified;
  String? token;

  VerificationInfo({this.verified, this.token});

  VerificationInfo.fromJson(Map<String, dynamic> json) {
    verified = json['verified'];
    token = json['token'];
  }

  Map<String, dynamic> toJson() => {
    'verified': verified,
    'token': token,
  };
}
