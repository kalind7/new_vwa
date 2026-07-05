import 'dart:convert';

import '../../app/app_routes.dart';
import '../../features/main/data/main_shell_mock_data.dart';
import '../../features/notifications/data/notification_list_remote_data_source.dart';
import 'app_navigator.dart';

const _washHistoryNotificationTypes = {
  'booking_created',
  'booking_cancelled',
  'booking_update',
  'checkout_complete',
};

/// Routes in-app and push notifications to the appropriate screen.
class NotificationNavigation {
  const NotificationNavigation._();

  static String encodePayload(AppNotification notification) {
    return jsonEncode({
      'type': notification.type,
      'data': notification.data,
    });
  }

  static void handlePayload(String? payload) {
    if (payload == null || payload.trim().isEmpty) {
      return;
    }

    try {
      final decoded = jsonDecode(payload);
      if (decoded is! Map<String, dynamic>) {
        return;
      }
      final type = decoded['type']?.toString() ?? '';
      final data = decoded['data'];
      final dataMap = data is Map<String, dynamic> ? data : <String, dynamic>{};
      navigate(type: type, data: dataMap);
    } catch (_) {
      // Ignore malformed payloads.
    }
  }

  static void handleRemoteData(Map<String, dynamic> data) {
    final type = data['type']?.toString() ?? '';
    _navigateOrSchedule(type: type, data: data);
  }

  static void navigate({
    required String type,
    Map<String, dynamic> data = const {},
  }) {
    _navigateOrSchedule(type: type, data: data);
  }

  /// When the app opens from a killed state, the navigator may not exist yet.
  static void schedulePending({
    required String type,
    Map<String, dynamic> data = const {},
  }) {
    _pendingType = type;
    _pendingData = Map<String, dynamic>.from(data);
  }

  static String? _pendingType;
  static Map<String, dynamic>? _pendingData;

  /// Call after [MaterialApp] mounts (e.g. first frame in [VwaApp]).
  static void consumePendingIfAny() {
    final type = _pendingType;
    if (type == null || type.isEmpty) {
      return;
    }
    final data = _pendingData ?? const {};
    _pendingType = null;
    _pendingData = null;
    _navigateNow(type: type, data: data);
  }

  static void _navigateOrSchedule({
    required String type,
    Map<String, dynamic> data = const {},
  }) {
    if (appNavigator == null) {
      schedulePending(type: type, data: data);
      return;
    }
    _navigateNow(type: type, data: data);
  }

  static void _navigateNow({
    required String type,
    Map<String, dynamic> data = const {},
  }) {
    final navigator = appNavigator;
    if (navigator == null) {
      schedulePending(type: type, data: data);
      return;
    }

    final normalized = type.toLowerCase();

    if (_isVehicleType(normalized)) {
      navigator.pushNamed(
        AppProfileRoutes.myVehicle,
      );
      return;
    }

    if (_washHistoryNotificationTypes.contains(normalized)) {
      navigator.pushNamed(AppProfileRoutes.washHistory);
      return;
    }

    if (_isBookingType(normalized)) {
      navigator.pushNamedAndRemoveUntil(
        AppRoutes.mainShell,
        (route) => false,
        arguments: 1,
      );
      return;
    }

    if (normalized.contains('profile')) {
      navigator.pushNamed(AppProfileRoutes.profileSetting);
      return;
    }

    if (normalized.contains('review')) {
      navigator.pushNamed(AppProfileRoutes.reviews);
      return;
    }

    if (normalized.contains('promo')) {
      navigator.pushNamedAndRemoveUntil(
        AppRoutes.mainShell,
        (route) => false,
      );
      return;
    }

    navigator.pushNamed(AppRoutes.notifications);
  }

  static bool _isVehicleType(String type) {
    return type.contains('vehicle');
  }

  static bool _isBookingType(String type) {
    return type.contains('booking') ||
        type.contains('checkout') ||
        type.contains('slot');
  }
}
