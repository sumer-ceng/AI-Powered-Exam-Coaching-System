import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:signalr_netcore/signalr_client.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'api_service.dart';
import 'secure_store.dart';

class NotificationService {
  final ApiService _apiService = ApiService();
  HubConnection? _hubConnection;

  // SignalR Hub URL
  static final String _hubUrl = '${ApiService.baseUrl}/hubs/notification';

  /// Connect to the SignalR Notification Hub
  Future<void> connectHub({
    required Function(Map<String, dynamic> notification) onNotificationReceived,
    required VoidCallback onConnectionClosed,
  }) async {
    if (_hubConnection != null && _hubConnection!.state == HubConnectionState.Connected) {
      return;
    }

    try {
      final token = await SecureStore.getAccessToken();
      if (token == null || token.isEmpty) {
        print('SignalR: Cannot connect to Hub. Access token is null or empty.');
        return;
      }

      _hubConnection = HubConnectionBuilder()
          .withUrl(
            _hubUrl,
            options: HttpConnectionOptions(
              accessTokenFactory: () async => token,
            ),
          )
          .withAutomaticReconnect()
          .build();

      _hubConnection!.onclose(({Exception? error}) {
        print('SignalR: Connection closed. Error: $error');
        onConnectionClosed();
      });

      // Listen for the "ReceiveNotification" event
      _hubConnection!.on('ReceiveNotification', (List<dynamic>? arguments) {
        if (arguments != null && arguments.isNotEmpty) {
          try {
            final rawData = arguments.first;
            Map<String, dynamic> notificationData;
            if (rawData is Map) {
              notificationData = rawData.map((key, value) => MapEntry(key.toString(), value));
            } else {
              notificationData = jsonDecode(rawData.toString()) as Map<String, dynamic>;
            }
            onNotificationReceived(notificationData);
          } catch (e) {
            print('SignalR: Failed to parse notification arguments: $e');
          }
        }
      });

      print('SignalR: Starting connection to $_hubUrl ...');
      await _hubConnection!.start();
      print('SignalR: Successfully connected to Hub. State: ${_hubConnection!.state}');
    } catch (e) {
      print('SignalR: Connection failed: $e');
    }
  }

  /// Disconnect from the Hub
  Future<void> disconnectHub() async {
    if (_hubConnection != null) {
      try {
        await _hubConnection!.stop();
        _hubConnection = null;
        print('SignalR: Disconnected from Hub.');
      } catch (e) {
        print('SignalR: Error disconnecting: $e');
      }
    }
  }

  /// Fetch user notifications
  /// GET /api/notification/my-notifications
  Future<List<Map<String, dynamic>>> getMyNotifications({bool unreadOnly = false}) async {
    try {
      final response = await _apiService.get(
        '/api/notification/my-notifications',
        queryParams: {'unreadOnly': unreadOnly.toString()},
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.cast<Map<String, dynamic>>();
      }
      return [];
    } catch (e) {
      print('NotificationService: Fetch failed: $e');
      return [];
    }
  }

  /// Mark single notification as read
  /// POST /api/notification/{id}/mark-as-read
  Future<bool> markAsRead(int id) async {
    try {
      final response = await _apiService.post('/api/notification/$id/mark-as-read', {});
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (e) {
      print('NotificationService: Mark read failed: $e');
      return false;
    }
  }

  /// Mark all notifications as read
  /// POST /api/notification/mark-all-as-read
  Future<bool> markAllAsRead() async {
    try {
      final response = await _apiService.post('/api/notification/mark-all-as-read', {});
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (e) {
      print('NotificationService: Mark all read failed: $e');
      return false;
    }
  }

  /// Register FCM token with backend
  /// POST /api/notification/register-device
  Future<bool> registerDeviceToken(String fcmToken) async {
    try {
      String deviceType = 'Web';
      if (!kIsWeb) {
        if (Platform.isIOS) {
          deviceType = 'iOS';
        } else if (Platform.isAndroid) {
          deviceType = 'Android';
        }
      }

      final body = {
        'deviceToken': fcmToken,
        'deviceType': deviceType,
      };

      final response = await _apiService.post('/api/notification/register-device', body);
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (e) {
      print('NotificationService: Register device token failed: $e');
      return false;
    }
  }

  /// Try to fetch Firebase Cloud Messaging token and register it
  Future<void> initFCMTokenRegistration() async {
    if (kIsWeb) return; // Skip FCM on Web for now, or let it run
    try {
      final messaging = FirebaseMessaging.instance;
      // Request permission
      NotificationSettings settings = await messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        final token = await messaging.getToken();
        if (token != null) {
          print('FCM Device Token: $token');
          await registerDeviceToken(token);
        }
      } else {
        print('FCM: User declined notification permissions.');
      }
    } catch (e) {
      print('FCM: Token retrieval/registration failed (Firebase might not be fully configured): $e');
    }
  }

  /// Simulates receiving a Push Notification when a new etüt is assigned
  Future<void> sendMockEtutNotification({required String subject, required String timeSlot}) async {
    debugPrint("FCM Push Notification: Yeni bir etüt tanımlandı! $subject - $timeSlot");
  }
}
