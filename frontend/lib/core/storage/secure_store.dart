import 'package:flutter/services.dart';

enum SecureField { session, rememberedEmail, installationId, photoQuality, logoutNotice, pendingLogouts }

abstract interface class SecureStore {
  Future<String?> read(SecureField field);
  Future<void> write(SecureField field, String value);
  Future<void> delete(SecureField field);
}

class AndroidSecureStore implements SecureStore {
  const AndroidSecureStore();

  static const _channel = MethodChannel(
    'com.elevora.elevora_mobile/secure_store',
  );

  Future<String?> feedback(String scope) => _channel.invokeMethod<String>(
    'read', {'field': 'notificationFeedback', 'scope': scope},
  );

  Future<void> saveFeedback(String scope, String value) => _channel.invokeMethod<void>(
    'write', {'field': 'notificationFeedback', 'scope': scope, 'value': value},
  );

  Future<String?> readDraft(String scope) => _channel.invokeMethod<String>(
    'read', {'field': 'formDraft', 'scope': scope},
  );

  Future<void> writeDraft(String scope, String? value) => _channel.invokeMethod<void>(
    value == null ? 'delete' : 'write',
    {'field': 'formDraft', 'scope': scope, 'value': ?value},
  );

  @override
  Future<String?> read(SecureField field) =>
      _channel.invokeMethod<String>('read', {'field': field.name});

  @override
  Future<void> write(SecureField field, String value) => _channel
      .invokeMethod<void>('write', {'field': field.name, 'value': value});

  @override
  Future<void> delete(SecureField field) =>
      _channel.invokeMethod<void>('delete', {'field': field.name});
}
