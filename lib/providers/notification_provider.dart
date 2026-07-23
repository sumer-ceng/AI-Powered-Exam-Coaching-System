import 'package:flutter/foundation.dart';
import '../services/notification_service.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationService _service = NotificationService();
  
  List<Map<String, dynamic>> _notifications = [];
  int _unreadCount = 0;
  bool _isLoading = false;
  bool _isConnected = false;
  Map<String, dynamic>? _lastIncomingNotification;

  List<Map<String, dynamic>> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;
  bool get isConnected => _isConnected;
  Map<String, dynamic>? get lastIncomingNotification => _lastIncomingNotification;

  /// Load notification history from backend
  Future<void> loadNotifications() async {
    _isLoading = true;
    notifyListeners();

    try {
      final fetched = await _service.getMyNotifications();
      _notifications = fetched;
      _unreadCount = _notifications.where((n) => !(n['isRead'] as bool? ?? false)).length;
    } catch (e) {
      print('NotificationProvider: Load notifications error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Mark a single notification as read
  Future<void> markAsRead(int id) async {
    final success = await _service.markAsRead(id);
    if (success) {
      final index = _notifications.indexWhere((n) => n['id'] == id);
      if (index != -1) {
        final updated = Map<String, dynamic>.from(_notifications[index]);
        if (!(updated['isRead'] as bool? ?? false)) {
          updated['isRead'] = true;
          _notifications[index] = updated;
          _unreadCount = (_unreadCount - 1).clamp(0, 999);
          notifyListeners();
        }
      }
    }
  }

  /// Mark all notifications as read
  Future<void> markAllAsRead() async {
    final success = await _service.markAllAsRead();
    if (success) {
      for (int i = 0; i < _notifications.length; i++) {
        final updated = Map<String, dynamic>.from(_notifications[i]);
        updated['isRead'] = true;
        _notifications[i] = updated;
      }
      _unreadCount = 0;
      notifyListeners();
    }
  }

  /// Clear the last incoming notification cache
  void clearLastIncomingNotification() {
    _lastIncomingNotification = null;
  }

  /// Initialize SignalR Hub connection and FCM token registration
  Future<void> initSignalRAndFCM() async {
    // 1. Fetch notification history
    await loadNotifications();

    // 2. Register FCM device token
    await _service.initFCMTokenRegistration();

    // 3. Connect to SignalR Notification Hub
    await _service.connectHub(
      onNotificationReceived: (notificationData) {
        _handleIncomingNotification(notificationData);
      },
      onConnectionClosed: () {
        _isConnected = false;
        notifyListeners();
      },
    );

    _isConnected = true;
    notifyListeners();
  }

  /// Close SignalR Hub connection
  Future<void> disconnectSignalR() async {
    await _service.disconnectHub();
    _isConnected = false;
    _notifications = [];
    _unreadCount = 0;
    _lastIncomingNotification = null;
    notifyListeners();
  }

  /// Handle a notification pushed via SignalR in real-time
  void _handleIncomingNotification(Map<String, dynamic> notification) {
    // Check if notification already exists (to prevent duplicates)
    final id = notification['id'];
    if (id != null && _notifications.any((n) => n['id'] == id)) {
      return;
    }

    // Prepend notification to local list
    final newNotif = {
      'id': id ?? DateTime.now().millisecondsSinceEpoch,
      'title': notification['title'] ?? 'Yeni Bildirim',
      'message': notification['message'] ?? '',
      'isRead': false,
      'createdAt': notification['createdAt'] ?? DateTime.now().toIso8601String(),
    };

    _notifications.insert(0, newNotif);
    _unreadCount++;
    _lastIncomingNotification = newNotif;
    notifyListeners();
  }
}
