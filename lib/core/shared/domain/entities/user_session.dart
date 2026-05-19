class UserSession {
  final String accessToken;
  final String? refreshToken;
  final String? tokenType;

  const UserSession({
    required this.accessToken,
    this.refreshToken,
    this.tokenType,
  });

  static const empty = UserSession(accessToken: '');

  bool get isValid => accessToken.isNotEmpty;
}
