import 'package:flutter/foundation.dart';

import '../../data/notification_list_remote_data_source.dart';

class NotificationsProvider extends ChangeNotifier {
  NotificationsProvider(this._dataSource);

  final NotificationListRemoteDataSource _dataSource;

  var _isLoading = false;
  var _unreadCount = 0;
  List<AppNotification> _items = const [];

  bool get isLoading => _isLoading;
  int get unreadCount => _unreadCount;
  List<AppNotification> get items => _items;

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();

    final result = await _dataSource.fetchNotifications();
    result.fold(
      (_) {},
      (response) {
        _items = response.notifications;
        _unreadCount = response.unreadCount;
      },
    );

    _isLoading = false;
    notifyListeners();
  }

  Future<void> markAsRead(String id) async {
    final result = await _dataSource.markAsRead(id);
    result.fold((_) {}, (_) {
      _items = _items
          .map(
            (item) => item.id == id
                ? AppNotification(
                    id: item.id,
                    title: item.title,
                    message: item.message,
                    type: item.type,
                    isRead: true,
                    createdAt: item.createdAt,
                    data: item.data,
                  )
                : item,
          )
          .toList();
      if (_unreadCount > 0) {
        _unreadCount -= 1;
      }
      notifyListeners();
    });
  }

  void decrementUnread() {
    if (_unreadCount > 0) {
      _unreadCount -= 1;
      notifyListeners();
    }
  }

  Future<void> markAllAsRead() async {
    final result = await _dataSource.markAllAsRead();
    result.fold((_) {}, (_) {
      _items = _items
          .map(
            (item) => AppNotification(
              id: item.id,
              title: item.title,
              message: item.message,
              type: item.type,
              isRead: true,
              createdAt: item.createdAt,
              data: item.data,
            ),
          )
          .toList();
      _unreadCount = 0;
      notifyListeners();
    });
  }
}
