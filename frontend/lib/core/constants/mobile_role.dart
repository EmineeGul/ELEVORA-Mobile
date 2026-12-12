import '../errors/auth_failure.dart';

enum MobileRole {
  companyAdmin,
  fieldPersonnel;

  static MobileRole fromApi(Object? value) => switch (value) {
    'COMPANY_ADMIN' => companyAdmin,
    'FIELD_PERSONNEL' => fieldPersonnel,
    _ => throw AuthFailure.forbidden,
  };
}
