import 'package:get/get.dart';
import '../../../core/service/app_notification_service.dart';

class NotificationController extends GetxController {
  final notifications = <AppNotification>[].obs;
  @override
  void onInit() { super.onInit(); reload(); }
  Future<void> reload() async => notifications.assignAll(await AppNotificationService.getAll());
  Future<void> markAllRead() async { await AppNotificationService.markAllRead(); await reload(); }
}
