import 'package:flutter_local_notifications/flutter_local_notifications.dart';

void main() async {
  final plugin = FlutterLocalNotificationsPlugin();
  await plugin.show(
    id: 0,
    title: 'title',
    body: 'body',
    notificationDetails: const NotificationDetails(
      android: AndroidNotificationDetails('a', 'b'),
    ),
  );
}
