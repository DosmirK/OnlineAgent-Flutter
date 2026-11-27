import '../../domain/entities/user.dart';

class AuthResponseModel {
  final String accessToken;
  final String tokenType;
  final int expiresIn;
  final User buyer;

  const AuthResponseModel({
    required this.accessToken,
    required this.tokenType,
    required this.expiresIn,
    required this.buyer,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    final buyerJson = json['buyer'] as Map<String, dynamic>;

    return AuthResponseModel(
      accessToken: json['access_token'] as String,
      tokenType: json['token_type'] as String,
      expiresIn: json['expires_in'] as int,
      buyer: User(
        tgId: buyerJson['tg_id'] as int,
        shopName: buyerJson['shop_name'] as String,
      ),
    );
  }
}