// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_token.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserToken _$UserTokenFromJson(Map<String, dynamic> json) => _UserToken(
  id: (json['id'] as num).toInt(),
  email: json['email'] as String,
  accessToken: json['accessToken'] as String,
  refreshToken: json['refreshToken'] as String,
);

Map<String, dynamic> _$UserTokenToJson(_UserToken instance) =>
    <String, dynamic>{
      'id': instance.id,
      'email': instance.email,
      'accessToken': instance.accessToken,
      'refreshToken': instance.refreshToken,
    };
