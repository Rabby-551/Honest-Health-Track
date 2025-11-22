class LoginResponseModel {
  final bool? success;
  final String? message;
  final Data? data;

  LoginResponseModel({this.success, this.message, this.data});

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    return LoginResponseModel(
      success: json['success'],
      message: json['message'],
      data: json['data'] != null ? Data.fromJson(json['data']) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'success': success,
    'message': message,
    if (data != null) 'data': data!.toJson(),
  };
}

class Data {
  final String? accessToken;
  final String? refreshToken;
  final String? id;
  final User? user;

  Data({this.accessToken, this.refreshToken, this.id, this.user});

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      accessToken: json['accessToken'],
      refreshToken: json['refreshToken'],
      id: json['_id'],
      user: json['user'] != null ? User.fromJson(json['user']) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'accessToken': accessToken,
    'refreshToken': refreshToken,
    '_id': id,
    if (user != null) 'user': user!.toJson(),
  };
}

class User {
  final Avatar? avatar;
  final VerificationInfo? verificationInfo;
  final String? id;
  final String? name;
  final String? email;
  final String? password;
  final String? passwordResetToken;
  final String? refreshToken;
  final String? lastActive;
  final String? createdAt;
  final String? updatedAt;
  final int? v;

  User({
    this.avatar,
    this.verificationInfo,
    this.id,
    this.name,
    this.email,
    this.password,
    this.passwordResetToken,
    this.refreshToken,
    this.lastActive,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      avatar: json['avatar'] != null ? Avatar.fromJson(json['avatar']) : null,
      verificationInfo: json['verificationInfo'] != null
          ? VerificationInfo.fromJson(json['verificationInfo'])
          : null,
      id: json['_id'],
      name: json['name'],
      email: json['email'],
      password: json['password'],
      passwordResetToken: json['password_reset_token'],
      refreshToken: json['refreshToken'],
      lastActive: json['lastActive'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
      v: json['__v'],
    );
  }

  Map<String, dynamic> toJson() => {
    if (avatar != null) 'avatar': avatar!.toJson(),
    if (verificationInfo != null)
      'verificationInfo': verificationInfo!.toJson(),
    '_id': id,
    'name': name,
    'email': email,
    'password': password,
    'password_reset_token': passwordResetToken,
    'refreshToken': refreshToken,
    'lastActive': lastActive,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
    '__v': v,
  };
}

class Avatar {
  final String? publicId;
  final String? url;

  Avatar({this.publicId, this.url});

  factory Avatar.fromJson(Map<String, dynamic> json) {
    return Avatar(
      publicId: json['public_id'],
      url: json['url'],
    );
  }

  Map<String, dynamic> toJson() => {
    'public_id': publicId,
    'url': url,
  };
}

class VerificationInfo {
  final bool? verified;
  final String? token;

  VerificationInfo({this.verified, this.token});

  factory VerificationInfo.fromJson(Map<String, dynamic> json) {
    return VerificationInfo(
      verified: json['verified'],
      token: json['token'],
    );
  }

  Map<String, dynamic> toJson() => {
    'verified': verified,
    'token': token,
  };
}
