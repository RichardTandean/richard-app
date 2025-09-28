import 'package:json_annotation/json_annotation.dart';
import 'user_model.dart';

part 'auth_user_model.g.dart';

@JsonSerializable()
class AuthUserModel {
  final String accessToken;
  final String refreshToken;
  final UserModel user;

  const AuthUserModel({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
  });

  factory AuthUserModel.fromJson(Map<String, dynamic> json) {
    // Handle the backend response structure: { success: true, data: { accessToken, refreshToken, user } }
    final data = json['data'] ?? json;
    return AuthUserModel(
      accessToken: data['accessToken'] ?? '',
      refreshToken: data['refreshToken'] ?? '',
      user: UserModel.fromJson(data['user'] ?? {}),
    );
  }
  
  Map<String, dynamic> toJson() => _$AuthUserModelToJson(this);
}
