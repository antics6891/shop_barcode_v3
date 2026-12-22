import 'package:flutter/material.dart';

class NotificationCard extends StatelessWidget {
  Map<String, dynamic> notification;
  NotificationCard({super.key, required this.notification});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.pink.shade50,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadiusGeometry.circular(11),
        side: BorderSide(color: Colors.pink.shade200),
      ),

      // margin: const EdgeInsets.only(bottom: 24),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              notification['title']?.toString() ?? 'Notification',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            if (notification['description'] != null) ...[
              const SizedBox(height: 8),
              Text(
                notification['description'].toString(),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
