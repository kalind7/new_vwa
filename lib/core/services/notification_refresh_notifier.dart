import 'package:flutter/foundation.dart';

/// Notifies listeners when a push notification arrives so lists can refresh.
class NotificationRefreshNotifier extends ChangeNotifier {
  void notifyRefresh() {
    notifyListeners();
  }
}
