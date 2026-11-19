class CalendarEvent {
  final String id;
  final String title;
  final String partnerName;
  final DateTime dateTime;
  final String duration; // e.g. "1 hr", "2 hrs"
  final String eventType; // "1-on-1 Tutoring Session", "Milestone 1 Deliverable", "Live Design Review"
  final double escrowLinked;
  final bool isCompleted;

  CalendarEvent({
    required this.id,
    required this.title,
    required this.partnerName,
    required this.dateTime,
    required this.duration,
    required this.eventType,
    required this.escrowLinked,
    this.isCompleted = false,
  });
}
