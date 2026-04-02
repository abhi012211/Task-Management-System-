import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_token.freezed.dart';
part 'user_token.g.dart';

@freezed
abstract class UserToken with _$UserToken {
  const factory UserToken({
    required int id,
    required String email,
    required String accessToken,
    required String refreshToken,
  }) = _UserToken;

  factory UserToken.fromJson(Map<String, dynamic> json) => _$UserTokenFromJson(json);
}
