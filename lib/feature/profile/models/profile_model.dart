import 'dart:convert';

ProfileModel profileModelFromJson(String str) =>
    ProfileModel.fromJson(json.decode(str));

String profileModelToJson(ProfileModel data) => json.encode(data.toJson());

class ProfileModel {
  final bool? success;
  final String? message;
  final Data? data;

  ProfileModel({this.success, this.message, this.data});

  factory ProfileModel.fromJson(Map<String, dynamic> json) => ProfileModel(
    success: json["success"],
    message: json["message"],
    data: json["data"] == null ? null : Data.fromJson(json["data"]),
  );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "data": data?.toJson(),
  };
}

class Data {
  final Avatar? avatar;
  final String? id;
  final String? name;
  final String? email;
  final DateTime? lastActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int? v;
  final String? dob;

  Data({
    this.avatar,
    this.id,
    this.name,
    this.email,
    this.lastActive,
    this.createdAt,
    this.updatedAt,
    this.dob,
    this.v,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    avatar: json["avatar"] == null ? null : Avatar.fromJson(json["avatar"]),
    id: json["_id"],
    name: json["name"],
    email: json["email"],
    dob: json["dob"],
    lastActive: json["lastActive"] == null
        ? null
        : DateTime.parse(json["lastActive"]),
    createdAt: json["createdAt"] == null
        ? null
        : DateTime.parse(json["createdAt"]),
    updatedAt: json["updatedAt"] == null
        ? null
        : DateTime.parse(json["updatedAt"]),
    v: json["__v"],
  );

  Map<String, dynamic> toJson() => {
    "avatar": avatar?.toJson(),
    "_id": id,
    "name": name,
    "email": email,
    "dob": dob,
    "lastActive": lastActive?.toIso8601String(),
    "createdAt": createdAt?.toIso8601String(),
    "updatedAt": updatedAt?.toIso8601String(),
    "__v": v,
  };
}

class Avatar {
  final String? publicId;
  final String? url;

  Avatar({this.publicId, this.url});

  factory Avatar.fromJson(Map<String, dynamic> json) =>
      Avatar(publicId: json["public_id"], url: json["url"]);

  Map<String, dynamic> toJson() => {"public_id": publicId, "url": url};
}
