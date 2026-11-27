import 'user.dart';

class AuthSession {
  final String accessToken;
  final String tokenType;
  final int expiresIn;
  final User user;

  const AuthSession({
    required this.accessToken,
    required this.tokenType,
    required this.expiresIn,
    required this.user,
  });
}