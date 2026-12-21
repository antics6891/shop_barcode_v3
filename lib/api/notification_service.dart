import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NotificationService {
  Future<Map<String, dynamic>?> getTodayNotification() async {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final response = await Supabase.instance.client
        .from('notifications')
        .select('title,description')
        // The table column is spelled "notifcation_date".
        .eq('notifcation_date', today)
        .limit(1);

    return response.isEmpty ? null : response.first;
  }
}
