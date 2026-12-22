import 'package:flutter/foundation.dart';

abstract final class AppConfig {
  static const backendUrl = String.fromEnvironment(
    'MOBILE_API_BASE_URL',
    defaultValue: kDebugMode ? 'http://10.0.2.2:8082' : '',
  );

  static const requestTimeout = Duration(seconds: 12);

  static Uri apiUri(String baseUrl, String path) {
    final base = Uri.tryParse(baseUrl);

    if (base == null ||
        !base.hasAuthority ||
        base.host.isEmpty ||
        base.userInfo.isNotEmpty ||
        base.hasQuery ||
        base.hasFragment ||
        (base.path.isNotEmpty && base.path != '/')) {
      throw const FormatException('Invalid API origin');
    }

    final isDebugLocal =
        kDebugMode &&
        base.scheme == 'http' &&
        (base.host == '10.0.2.2' || base.host == '127.0.0.1');

    if (base.scheme != 'https' && !isDebugLocal) {
      throw const FormatException('API origin requires HTTPS');
    }

    return base.replace(path: path);
  }
}
