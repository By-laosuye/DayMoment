import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:daymoment/services/notification_service.dart';

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NotificationService.instance,
);
