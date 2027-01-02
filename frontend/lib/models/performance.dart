typedef Rate = ({int numerator, int denominator, double? percent});
typedef Measurement = ({int samples, double? ms});
typedef CompletionPoint = ({String start, int? count});

class PersonalPerformance {
  final String zone;
  final DateTime date;
  final int cancelled, returnedTasks, revisionStarts;
  final bool empty;
  final int total, completed, closed, pending, overdue;
  final Rate completion, approval, revision;
  final Measurement maintenance, intervention;
  final List<CompletionPoint> series;

  PersonalPerformance._(Map<String, dynamic> json)
    : zone = json['zone'] as String,
      date = DateTime.parse(json['date'] as String),
      cancelled = json['cancelled'] as int,
      returnedTasks = json['decisions']['returnedTasks'] as int,
      revisionStarts = json['decisions']['revisionStarts'] as int,
      empty = json['empty'] as bool,
      total = json['total'] as int,
      completed = json['completed'] as int,
      closed = json['closed'] as int,
      pending = json['current']['pending'] as int,
      overdue = json['current']['overdue'] as int,
      completion = _rate(json['completion']),
      approval = _rate(json['managerApproval']),
      revision = _rate(json['revision']),
      maintenance = _measurement(json['maintenance']),
      intervention = _measurement(json['intervention']),
      series = [
        for (final point in json['series'] as List)
          (start: _localLabel(point['start'] as String), count: point['completed'] as int?),
      ];

  // Keep the organization's calendar fields instead of converting to device time.
  static String _localLabel(String value) {
    if (value.length < 16 || DateTime.tryParse(value) == null) {
      throw const FormatException();
    }
    return value;
  }

  factory PersonalPerformance.fromJson(Object? value) =>
      PersonalPerformance._(value as Map<String, dynamic>);

  static Rate _rate(Map<String, dynamic> data) => (
    numerator: data['numerator'] as int,
    denominator: data['denominator'] as int,
    percent: (data['percent'] as num?)?.toDouble(),
  );

  static Measurement _measurement(Map<String, dynamic> data) => (
    samples: data['samples'] as int,
    ms: (data['averageMs'] as num?)?.toDouble(),
  );
}
