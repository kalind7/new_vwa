import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../config/app_colors.dart';
import '../../../config/app_spacing.dart';
import '../../../config/app_text_styles.dart';
import '../../../core/navigation/notification_navigation.dart';
import '../../../core/services/notification_refresh_notifier.dart';
import '../../../shared/widgets/app_loading_overlay.dart';
import '../../../shared/widgets/app_screen_header.dart';
import 'providers/notifications_provider.dart';
import '../data/notification_list_remote_data_source.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  NotificationRefreshNotifier? _refreshNotifier;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      context.read<NotificationsProvider>().load();
      _refreshNotifier = context.read<NotificationRefreshNotifier>();
      _refreshNotifier!.addListener(_onRefresh);
    });
  }

  @override
  void dispose() {
    _refreshNotifier?.removeListener(_onRefresh);
    super.dispose();
  }

  void _onRefresh() {
    if (mounted) {
      context.read<NotificationsProvider>().load();
    }
  }

  Future<void> _onNotificationTap(
    NotificationsProvider provider,
    AppNotification item,
  ) async {
    if (!item.isRead) {
      await provider.markAsRead(item.id);
    }
    if (!mounted) {
      return;
    }
    NotificationNavigation.navigate(type: item.type, data: item.data);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotificationsProvider>();
    final items = provider.items;

    return Scaffold(
      backgroundColor: AppColors.gray50,
      appBar: buildAppScreenHeader(context, title: 'Notifications'),
      body: Stack(
        children: [
          RefreshIndicator(
            onRefresh: provider.load,
            child: items.isEmpty && !provider.isLoading
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.xxl),
                        child: Text(
                          'No notifications yet.\nBooking updates will appear here.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.textMdRegular.copyWith(
                            color: AppColors.gray500,
                          ),
                        ),
                      ),
                    ],
                  )
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    itemCount: items.length + 1,
                    separatorBuilder: (_, index) {
                      if (index == 0) {
                        return const SizedBox(height: AppSpacing.sm);
                      }
                      return const SizedBox(height: AppSpacing.md);
                    },
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: provider.isLoading
                                ? null
                                : provider.markAllAsRead,
                            child: const Text('Mark all as read'),
                          ),
                        );
                      }
                      final item = items[index - 1];
                      return InkWell(
                        onTap: () => _onNotificationTap(provider, item),
                        borderRadius: BorderRadius.circular(12),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: item.isRead
                                ? AppColors.white
                                : AppColors.brand25,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.gray200),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  style: AppTextStyles.textMdSemiBold.copyWith(
                                    color: AppColors.gray900,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  item.message,
                                  style: AppTextStyles.textSmRegular.copyWith(
                                    color: AppColors.gray600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          if (provider.isLoading) const AppLoadingOverlay(),
        ],
      ),
    );
  }
}
