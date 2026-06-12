import 'dart:async';
import 'package:flutter/material.dart';
import '../services/notification_service.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationService _service = NotificationService();
  List<Map<String, dynamic>> _notifications = [];
  StreamSubscription<List<Map<String, dynamic>>>? _subscription;
  String? _currentUserId;

  List<Map<String, dynamic>> get notifications => _notifications;
  int get unreadCount => _notifications.where((n) => (n['is_read'] ?? false) == false).length;

  void init(String userId) {
    if (_currentUserId == userId) return;
    _currentUserId = userId;
    _subscription?.cancel();
    _subscription = _service.watchNotifications(userId).listen((data) {
      _notifications = data;
      notifyListeners();
    });
  }

  void clear() {
    _subscription?.cancel();
    _subscription = null;
    _notifications = [];
    _currentUserId = null;
    notifyListeners();
  }

  Future<void> markAsRead(String id) async {
    // Optimistic UI update
    final index = _notifications.indexWhere((n) => n['id'] == id);
    if (index >= 0) {
      _notifications[index] = {..._notifications[index], 'is_read': true};
      notifyListeners();
    }
    await _service.markAsRead(id);
  }

  Future<void> markAllAsRead() async {
    if (_currentUserId == null) return;
    // Optimistic UI update
    _notifications = _notifications.map((n) => {...n, 'is_read': true}).toList();
    notifyListeners();
    await _service.markAllAsRead(_currentUserId!);
  }

  Future<void> deleteNotification(String id) async {
    // Optimistic UI update
    _notifications.removeWhere((n) => n['id'] == id);
    notifyListeners();
    await _service.deleteNotification(id);
  }

  Future<void> deleteAllNotifications() async {
    if (_currentUserId == null) return;
    // Optimistic UI update
    _notifications = [];
    notifyListeners();
    await _service.deleteAllNotifications(_currentUserId!);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
