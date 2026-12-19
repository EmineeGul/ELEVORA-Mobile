class CalendarStats {
  CalendarStats.fromJson(Map<String, dynamic> json)
      : today = json['today'] as int,
        thisWeek = json['thisWeek'] as int,
        upcomingMaintenance = json['upcomingMaintenance'] as int,
        overdue = json['overdue'] as int;

  final int today, thisWeek, upcomingMaintenance, overdue;
}
