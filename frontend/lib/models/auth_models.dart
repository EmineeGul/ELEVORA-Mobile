import 'dart:convert';

import '../core/constants/mobile_role.dart';
import '../core/errors/auth_failure.dart';

class LoginRequest {
  const LoginRequest({
    required this.email,
    required this.password,
    this.newPassword,
    this.confirmation,
    required this.deviceId,
    this.deviceName,
    required this.platform,
  });

  final String email;
  final String password;
  final String? newPassword;
  final String? confirmation;
  final String deviceId;
  final String? deviceName;
  final String platform;

  Map<String, Object> toJson() => {
    'email': email,
    'password': password,
    'newPassword': ?newPassword,
    'confirmation': ?confirmation,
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
    this.phone,
    this.personnelCode,
    this.department,
    this.position,
    this.serviceRegion,
    this.accountActive,
    this.monthlyCompletedTasks,
    this.monthlyCompletedMaintenance,
    this.monthlyCompletedFaultService,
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
      phone: _optionalText(data['phone']),
      personnelCode: _optionalText(data['personnelCode']),
      department: _optionalText(data['department']),
      position: _optionalText(data['position']),
      serviceRegion: _optionalText(data['serviceRegion']),
      accountActive: data['accountActive'] as bool?,
      monthlyCompletedTasks: _count(data['monthlyCompletedTasks']),
      monthlyCompletedMaintenance: _count(data['monthlyCompletedMaintenance']),
      monthlyCompletedFaultService: _count(data['monthlyCompletedFaultService']),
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
  final String? phone;
  final String? personnelCode;
  final String? department;
  final String? position;
  final String? serviceRegion;
  final bool? accountActive;
  final int? monthlyCompletedTasks;
  final int? monthlyCompletedMaintenance;
  final int? monthlyCompletedFaultService;

  static String? _optionalText(Object? value) =>
      value is String && value.trim().isNotEmpty ? value.trim() : null;

  static int? _count(Object? value) => value is int && value >= 0 ? value : null;
}

class SessionInfo {
  SessionInfo._(Map<String, Object?> data)
    : startedAt = _date(data['startedAt']),
      lastSeenAt = _date(data['lastSeenAt']),
      expiresAt = _date(data['expiresAt']),
      deviceName = AuthProfile._optionalText(data['deviceName']),
      platform = AuthProfile._optionalText(data['platform']),
      osVersion = AuthProfile._optionalText(data['osVersion']),
      appVersion = AuthProfile._optionalText(data['appVersion']);

  factory SessionInfo.fromJson(Object? raw) => SessionInfo._(_object(raw));

  static DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value)?.toLocal() : null;

  final DateTime? startedAt;
  final DateTime? lastSeenAt;
  final DateTime? expiresAt;
  final String? deviceName;
  final String? platform;
  final String? osVersion;
  final String? appVersion;
}

class SessionTokens {
  const SessionTokens(this.accessToken, this.refreshToken, [this.logoutToken]);

  factory SessionTokens.fromJson(Object? raw) {
    final data = _object(raw);
    final access = _text(data['accessToken']);
    final refresh = _text(data['refreshToken']);
    final ticket = data['logoutToken'] == null ? null : _text(data['logoutToken']);
    if (ticket != null) {
      // Only a distinct, session-matched logout ticket may outlive local logout.
      // Signature and authorization checks remain on the server.
      final claims = _claims(ticket);
      final identity = _claims(access);
      if (ticket == refresh || claims['aud'] != 'elevora-mobile-api-logout' ||
          claims['exp'] is! int || claims['sid'] is! String ||
          claims['sid'] != identity['sid'] || claims['org'] != identity['org'] ||
          claims['sub'] != identity['sub']) {
        throw AuthFailure.unexpected;
      }
    }
    return SessionTokens(access, refresh, ticket);
  }

  static Map<String, dynamic> _claims(String jwt) {
    final parts = jwt.split('.');
    if (parts.length != 3 || jwt.length > 2048) throw AuthFailure.unexpected;
    return _object(jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(parts[1])))));
  }

  static bool logoutExpired(String ticket) =>
      (_claims(ticket)['exp'] as int) <= DateTime.now().millisecondsSinceEpoch ~/ 1000;

  final String accessToken;
  final String refreshToken;
  final String? logoutToken;

  Map<String, Object> toJson() => {
    'accessToken': accessToken,
    'refreshToken': refreshToken,
    if (logoutToken != null) 'logoutToken': logoutToken!,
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
