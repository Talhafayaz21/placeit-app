import 'package:equatable/equatable.dart';

enum AppNotificationType { order, promo, system }

/// AppNotification — a single entry in NotificationsScreen.
class AppNotification extends Equatable {
  final String id;
  final String title;
  final String body;
  final DateTime receivedAt;
  final AppNotificationType type;
  final bool isRead;

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.receivedAt,
    required this.type,
    this.isRead = false,
  });

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      title: title,
      body: body,
      receivedAt: receivedAt,
      type: type,
      isRead: isRead ?? this.isRead,
    );
  }

  @override
  List<Object?> get props => [id, title, body, receivedAt, type, isRead];
}
