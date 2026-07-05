import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app_routes.dart';
import 'connectivity_gate.dart';
import '../config/app_theme.dart';
import '../core/navigation/app_navigator.dart';
import '../core/navigation/notification_navigation.dart';
import '../core/services/notification_refresh_notifier.dart';
import '../features/notifications/presentation/providers/notifications_provider.dart';
import '../shared/utils/keyboard_utils.dart';

class VwaApp extends StatefulWidget {
  const VwaApp({super.key});

  @override
  State<VwaApp> createState() => _VwaAppState();
}

class _VwaAppState extends State<VwaApp> {
  NotificationRefreshNotifier? _refreshNotifier;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      NotificationNavigation.consumePendingIfAny();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _refreshNotifier?.removeListener(_onNotificationRefresh);
    _refreshNotifier = context.read<NotificationRefreshNotifier>();
    _refreshNotifier!.addListener(_onNotificationRefresh);
  }

  @override
  void dispose() {
    _refreshNotifier?.removeListener(_onNotificationRefresh);
    super.dispose();
  }

  void _onNotificationRefresh() {
    if (!mounted) {
      return;
    }
    context.read<NotificationsProvider>().load();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vehicle Washing App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      navigatorKey: appNavigatorKey,
      initialRoute: AppRoutes.splash,
      onGenerateRoute: AppRoutes.onGenerateRoute,
      builder: (context, child) {
        final wrappedChild = child == null
            ? const SizedBox.shrink()
            : DismissKeyboardOnTap(child: ConnectivityGate(child: child));
        return BotToastInit()(context, wrappedChild);
      },
      navigatorObservers: [BotToastNavigatorObserver()],
    );
  }
}
