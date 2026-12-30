import 'package:flutter/foundation.dart';

abstract final class AppConfig {
  static const _developmentUrl = String.fromEnvironment(
    'MOBILE_API_BASE_URL',
    defaultValue: kDebugMode ? 'http://10.0.2.2:8082' : '',
  );
  static const _productionUrl = String.fromEnvironment('MOBILE_PROD_API_BASE_URL');
  static const backendUrl = kReleaseMode ? _productionUrl : _developmentUrl;

  static bool _productionHost(String host) {
    final labels = host.toLowerCase().split('.');
    final label = RegExp(r'^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$');
    final nonProduction = RegExp(
      r'(^|-)(localhost|test|testing|dev|development|stage|staging|qa|uat|sandbox|demo|preview|mock|local|internal|example|invalid|lan|home|corp)\d*(-|$)',
    );
    return host.length <= 253 &&
        labels.length >= 2 &&
        RegExp(r'^[a-z]{2,63}$').hasMatch(labels.last) &&
        labels.every((part) =>
            label.hasMatch(part) &&
            !part.contains('ngrok') &&
            !nonProduction.hasMatch(part));
  }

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

    if (kReleaseMode &&
        (baseUrl != _productionUrl ||
            !_productionHost(base.host) ||
            baseUrl.contains('@') ||
            baseUrl.contains('%') ||
            base.port < 1 || base.port > 65535)) {
      throw const FormatException('Invalid production API origin');
    }
    return base.replace(path: path);
  }
}
