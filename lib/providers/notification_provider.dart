import 'package:flutter/foundation.dart';
import '../models/notification_item.dart';
import '../data/static_data.dart';

class NotificationProvider with ChangeNotifier {
  List<NotificationItem> _notifications = [];

  NotificationProvider() {
    _loadNotifications();
  }

  List<NotificationItem> get notifications => _notifications;
  
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  void _loadNotifications() {
    _notifications = StaticData.getNotifications();
    notifyListeners();
  }

  void markAsRead(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notifications[index].isRead = true;
      notifyListeners();
    }
  }

  void markAllAsRead() {
    for (var notification in _notifications) {
      notification.isRead = true;
    }
    notifyListeners();
  }

  void deleteNotification(String id) {
    _notifications.removeWhere((n) => n.id == id);
    notifyListeners();
  }

  void addNotification(NotificationItem notification) {
    _notifications.insert(0, notification);
    notifyListeners();
  }
}