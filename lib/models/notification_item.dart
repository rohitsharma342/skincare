class NotificationItem {
  final String id;
  final String title;
  final String description;
  final DateTime timestamp;
  final String routineId;
  final NotificationType type;
  bool isRead;

  NotificationItem({
    required this.id,
    required this.title,
    required this.description,
    required this.timestamp,
    required this.routineId,
    required this.type,
    this.isRead = false,
  });
}

enum NotificationType {
  reminder,
  achievement,
  tip,
  update,
}