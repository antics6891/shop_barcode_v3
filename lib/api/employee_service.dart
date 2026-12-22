import 'package:supabase_flutter/supabase_flutter.dart';

class EmployeeService {
  Future<List<Map<String, dynamic>>> checkEmployees(String empId) async {
    final dbRes = await Supabase.instance.client
        .from('employees')
        .select(
          'uuid,firstName:first_name,lastName:last_name,empId:emp_id,role',
        )
        .eq('emp_id', empId)
        .eq('is_active', true);

    return dbRes;
  }
}
