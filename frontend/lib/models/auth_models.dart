import '../core/constants/mobile_role.dart';
import '../core/errors/auth_failure.dart';

class LoginRequest {
  const LoginRequest({
    required this.email,
    required this.password,
    required this.deviceId,
    this.deviceName,
    required this.platform,
  });

  final String email;
  final String password;
  final String deviceId;
  final String? deviceName;
  final String platform;

  Map<String, Object> toJson() => {
    'email': email,
    'password': password,
    'deviceId': deviceId,
    'deviceName': ?deviceName,
    'platform': platform,
  };
}

class AuthProfile {
  const AuthProfile({
    required this.userId,
    required this.crmUserId,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.organizationId,
    required this.organizationName,
    required this.role,
  });

  factory AuthProfile.fromJson(Object? raw) {
    final data = _object(raw);
    return AuthProfile(
      role: MobileRole.fromApi(data['role']),
      userId: _positiveInt(data['userId']),
      crmUserId: data['crmUserId'] == null
          ? null
          : _positiveInt(data['crmUserId']),
      firstName: _text(data['firstName']),
      lastName: _text(data['lastName']),
      email: _text(data['email']),
      organizationId: _positiveInt(data['organizationId']),
      organizationName: _text(data['organizationName']),
    );
  }

  final int userId;
  final int? crmUserId;
  final String firstName;
  final String lastName;
  final String email;
  final int organizationId;
  final String organizationName;
  final MobileRole role;
}

class SessionTokens {
  const SessionTokens(this.accessToken, this.refreshToken);

  factory SessionTokens.fromJson(Object? raw) {
    final data = _object(raw);
    return SessionTokens(
      _text(data['accessToken']),
      _text(data['refreshToken']),
    );
  }

  final String accessToken;
  final String refreshToken;

  Map<String, Object> toJson() => {
    'accessToken': accessToken,
    'refreshToken': refreshToken,
  };
}

class AuthSession {
  const AuthSession(this.tokens, this.user, this.expiresIn);

  factory AuthSession.fromJson(Object? raw) {
    final data = _object(raw);
    final user = AuthProfile.fromJson(data['user']);
    if (data['tokenType'] != 'Bearer') throw AuthFailure.unexpected;
    return AuthSession(
      SessionTokens.fromJson(data),
      user,
      _positiveInt(data['expiresIn']),
    );
  }

  final SessionTokens tokens;
  final AuthProfile user;
  final int expiresIn;
}

Map<String, Object?> _object(Object? value) {
  if (value is Map<String, Object?>) return value;
  throw AuthFailure.unexpected;
}

String _text(Object? value) {
  if (value is String && value.trim().isNotEmpty) return value;
  throw AuthFailure.unexpected;
}

int _positiveInt(Object? value) {
  if (value is int && value > 0) return value;
  throw AuthFailure.unexpected;
}
