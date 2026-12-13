class CalendarScheduleOption {
  final String bidId;
  final String taskId;
  final String title;
  final String partnerName;

  const CalendarScheduleOption({
    required this.bidId,
    required this.taskId,
    required this.title,
    required this.partnerName,
  });
}

class CalendarEvent {
  final String id;
  final String bidId;
  final String taskId;
  final String title;
  final String partnerName;
  final DateTime dateTime;
  final int durationMinutes;
  final String scheduledBy;

  const CalendarEvent({
    required this.id,
    required this.bidId,
    required this.taskId,
    required this.title,
    required this.partnerName,
    required this.dateTime,
    required this.durationMinutes,
    required this.scheduledBy,
  });
}
