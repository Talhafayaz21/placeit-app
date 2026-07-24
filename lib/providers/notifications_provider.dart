import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/app_notification.dart';

class NotificationsNotifier extends StateNotifier<List<AppNotification>> {
  NotificationsNotifier()
      : super([
          AppNotification(
            id: 'n1',
            title: 'Order Shipped',
            body: 'Your Oslo Velvet Sofa is on its way!',
            receivedAt: DateTime.now().subtract(const Duration(hours: 2)),
            type: AppNotificationType.order,
          ),
          AppNotification(
            id: 'n2',
            title: 'Summer Sale',
            body: 'Up to 40% off on all sofas — today only.',
            receivedAt: DateTime.now().subtract(const Duration(hours: 6)),
            type: AppNotificationType.promo,
          ),
          AppNotification(
            id: 'n3',
            title: 'Welcome to PlaceIt AI',
            body: 'Try our AR camera to visualize furniture in your room.',
            receivedAt: DateTime.now().subtract(const Duration(days: 1)),
            type: AppNotificationType.system,
            isRead: true,
          ),
        ]);

  void markRead(String id) {
    state = [
      for (final n in state)
        if (n.id == id) n.copyWith(isRead: true) else n,
    ];
  }

  void markAllRead() {
    state = [for (final n in state) n.copyWith(isRead: true)];
  }
}

final notificationsProvider =
    StateNotifierProvider<NotificationsNotifier, List<AppNotification>>(
  (ref) => NotificationsNotifier(),
);

final unreadNotificationCountProvider = Provider<int>((ref) {
  return ref.watch(notificationsProvider).where((n) => !n.isRead).length;
});
