import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/failure_mapper.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_paths.dart';

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    required this.createdAt,
    this.data = const {},
  });

  final String id;
  final String title;
  final String message;
  final String type;
  final bool isRead;
  final String createdAt;
  final Map<String, dynamic> data;
}

class NotificationsListResponse {
  const NotificationsListResponse({
    required this.notifications,
    required this.unreadCount,
  });

  final List<AppNotification> notifications;
  final int unreadCount;
}

class NotificationListRemoteDataSource {
  const NotificationListRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  Future<Either<Failure, NotificationsListResponse>> fetchNotifications() async {
    try {
      final response = await _apiClient.dio.get<Map<String, dynamic>>(
        ApiPaths.notifications,
        options: Options(headers: const {'Accept': 'application/json'}),
      );

      final data = response.data?['data'];
      if (data is! Map<String, dynamic>) {
        return right(
          const NotificationsListResponse(notifications: [], unreadCount: 0),
        );
      }

      final unreadCount = data['unread_count'] is int
          ? data['unread_count'] as int
          : int.tryParse('${data['unread_count']}') ?? 0;

      final items = data['notifications'];
      final List<dynamic> rawItems;
      if (items is List) {
        rawItems = items;
      } else if (items is Map<String, dynamic> && items['data'] is List) {
        rawItems = items['data'] as List;
      } else {
        return right(
          NotificationsListResponse(notifications: const [], unreadCount: unreadCount),
        );
      }

      return right(
        NotificationsListResponse(
          unreadCount: unreadCount,
          notifications: rawItems
              .whereType<Map<String, dynamic>>()
              .map(_parseNotification)
              .toList(),
        ),
      );
    } on DioException catch (error) {
      return left(mapDioException(error));
    }
  }

  static AppNotification _parseNotification(Map<String, dynamic> item) {
    final rawData = item['data'];
    final dataMap = rawData is Map<String, dynamic>
        ? Map<String, dynamic>.from(rawData)
        : <String, dynamic>{};

    return AppNotification(
      id: '${item['id']}',
      title: item['title']?.toString() ?? '',
      message: item['message']?.toString() ?? '',
      type: item['type']?.toString() ?? '',
      isRead: item['is_read'] == true,
      createdAt: item['created_at']?.toString() ?? '',
      data: dataMap,
    );
  }

  Future<Either<Failure, void>> markAsRead(String id) async {
    try {
      await _apiClient.dio.post<Map<String, dynamic>>(
        ApiPaths.notificationRead(id),
        options: Options(headers: const {'Accept': 'application/json'}),
      );
      return right(null);
    } on DioException catch (error) {
      return left(mapDioException(error));
    }
  }

  Future<Either<Failure, void>> markAllAsRead() async {
    try {
      await _apiClient.dio.post<Map<String, dynamic>>(
        ApiPaths.notificationsReadAll,
        options: Options(headers: const {'Accept': 'application/json'}),
      );
      return right(null);
    } on DioException catch (error) {
      return left(mapDioException(error));
    }
  }
}
