import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../notification_controller/notification_controller.dart';

class NotificationScreen extends GetView<NotificationController> {
  const NotificationScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(title: Text('Notifications', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)), actions: [TextButton(onPressed: controller.markAllRead, child: const Text('Read all'))]),
      body: Obx(() {
        if (controller.notifications.isEmpty) return const Center(child: Text('No notifications yet'));
        return RefreshIndicator(onRefresh: controller.reload, child: ListView.separated(padding: const EdgeInsets.all(16), itemCount: controller.notifications.length, separatorBuilder: (_, __) => const SizedBox(height: 10), itemBuilder: (_, i) { final n = controller.notifications[i]; return Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.notifications_active_rounded, color: Color(0xFFFF4B18)), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(n.title, style: GoogleFonts.poppins(fontWeight: FontWeight.w700)), const SizedBox(height: 4), Text(n.body, style: GoogleFonts.poppins(fontSize: 12, color: Colors.black54)), const SizedBox(height: 5), Text(n.time.toString(), style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey))]))])); }));
      }),
    );
  }
}
