import '../models/performance.dart';
import '../services/performance_api.dart';
import 'auth_repository.dart';

class PerformanceRepository {
  const PerformanceRepository(this.api, this.session);
  final PerformanceApi api;
  final SessionAccess session;

  Future<PersonalPerformance> fetch(String period, DateTime? date) =>
      session.authorized((token) => api.fetch(token, period, date));
}
