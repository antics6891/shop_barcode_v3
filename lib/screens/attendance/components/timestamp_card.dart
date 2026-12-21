import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;

class TimestampCard extends StatelessWidget {
  final String label;
  final DateTime timestamp;
  const TimestampCard({
    super.key,
    required this.label,
    required this.timestamp,
  });

  Icon setIcon() {
    Icon displayIcon;
    switch (label) {
      case 'Clock In':
        displayIcon = Icon(Icons.play_circle_outline);
      case 'Lunch Start':
        displayIcon = Icon(Icons.coffee_outlined);
      case 'Lunch End':
        displayIcon = Icon(Icons.play_circle_outline);
      case 'Clock Out':
        displayIcon = Icon(Icons.stop_circle_outlined);
      default:
        displayIcon = FaIcon(FontAwesomeIcons.question);
    }
    return displayIcon;
  }

  @override
  Widget build(BuildContext context) {
    final utcInstant = DateTime.parse(timestamp.toString()).toUtc();
    final losAnglesesTime = tz.TZDateTime.from(
      utcInstant,
      tz.getLocation('America/Los_Angeles'),
    );
    return ListTile(
      leading: setIcon(),
      title: Text(label, style: TextStyle(fontSize: 19)),
      trailing: Text(
        // DateFormat('h:mm a').format(timestamp),
        DateFormat('h:mm a').format(losAnglesesTime),
        style: TextStyle(fontSize: 19),
      ),
    );
  }
}
