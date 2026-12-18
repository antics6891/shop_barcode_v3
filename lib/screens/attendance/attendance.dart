import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shop_barcode_scan_v3/api/auth_service.dart';
import 'package:shop_barcode_scan_v3/providers/employee_provider.dart';
import 'package:shop_barcode_scan_v3/providers/error_provider.dart';
import 'package:shop_barcode_scan_v3/screens/attendance/components/emp_timecard.dart';
import 'package:shop_barcode_scan_v3/screens/attendance/components/id_input.dart';
import 'package:toastification/toastification.dart';

class Attendance extends ConsumerStatefulWidget {
  const Attendance({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _AttendanceState();
}

class _AttendanceState extends ConsumerState<Attendance> {
  final controller = TextEditingController();
  String? reasonWhy;
  DateTime? selectedDate;
  DateTime? returnDate;

  Map<String, dynamic> getTime() {
    return {
      'time': DateFormat('h:mm a').format(DateTime.now()),
      'date': DateFormat('MM/dd/yyyy').format(DateTime.now()),
    };
  }

  final isError = false;

  Future<void> _selectedDate() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now(),
    );

    setState(() {
      selectedDate = pickedDate;
    });
  }

  Future<void> _returnDate() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 7)),
    );

    setState(() {
      returnDate = pickedDate;
    });
  }

  @override
  Widget build(BuildContext context) {
    final emp = ref.watch(employeeProvider);
    ref.listen(isErrorProvider, (previous, next) {
      if (next != null) {
        toastification.show(
          alignment: Alignment.bottomCenter,
          autoCloseDuration: Duration(seconds: 2),
          style: ToastificationStyle.flatColored,
          type: ToastificationType.error,
          title: Text(next['message']),
          callbacks: ToastificationCallbacks(
            onAutoCompleteCompleted: (value) => controller.clear(),
          ),
        );
      }
    });

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        tooltip: 'Time off Request',
        elevation: 4,
        shape: CircleBorder(),
        foregroundColor: Colors.white,
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) {
              return StatefulBuilder(
                builder: (context, setState) {
                  return (AlertDialog.adaptive(
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadiusGeometry.circular(9),
                    ),
                    content: Builder(
                      builder: (context) {
                        var height = MediaQuery.of(context).size.height;
                        var width = MediaQuery.of(context).size.width;

                        return SizedBox(
                          width: width * 0.60,
                          height: height * 0.70,
                          child: Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Column(
                              spacing: 16,
                              children: [
                                Text(
                                  'Time Off Request Form',
                                  style: TextStyle(
                                    fontSize: 21,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Divider(),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Employee: ${emp!.firstName} ${emp.lastName}',
                                    ),
                                    Text('ID: ${emp.empId}'),
                                  ],
                                ),
                                SizedBox(
                                  width: double.infinity,
                                  child: DropdownButton(
                                    value: reasonWhy,
                                    hint: Text('Select Reason'),
                                    items: [
                                      DropdownMenuItem(
                                        value: 'Vacation',
                                        child: Text('Vacation'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'Personal',
                                        child: Text('Personal'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'Sick',
                                        child: Text('Sick'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'Other',
                                        child: Text('Other'),
                                      ),
                                      DropdownMenuItem(
                                        value: "Early Leave",
                                        child: Text('Early Leave'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'Late Arrival',
                                        child: Text('Late Arrival'),
                                      ),
                                    ].toList(),
                                    onChanged: (value) {
                                      setState(() {
                                        reasonWhy = value;
                                      });
                                    },
                                  ),
                                ),
                                Row(
                                  children: [
                                    selectedDate == null
                                        ? ElevatedButton(
                                            onPressed: _selectedDate,
                                            child: Text('Select First Day Off'),
                                          )
                                        : Text(
                                            '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
                                          ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    returnDate == null
                                        ? ElevatedButton(
                                            onPressed: _returnDate,
                                            child: Text('Select Return Date'),
                                          )
                                        : Text(
                                            '${returnDate!.day}/${returnDate!.month}/${returnDate!.year}',
                                          ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ));
                },
              );
            },
          );
        },
        backgroundColor: Colors.deepOrange,
        child: Icon(Icons.timelapse),
      ),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        shadowColor: Colors.grey.shade200,
        elevation: 2,
        actionsPadding: EdgeInsets.only(right: 16),

        title: StreamBuilder(
          stream: Stream.periodic(Duration(seconds: 1)),
          builder: (context, snapshot) {
            return Row(
              children: [
                Text(getTime()['date'], style: TextStyle(fontSize: 21)),
                SizedBox(width: 8),
                Text(getTime()['time'], style: TextStyle(fontSize: 21)),
              ],
            );
          },
        ),

        actions: [
          ref.watch(employeeProvider) == null
              ? IconButton(
                  onPressed: () {
                    AuthService().signOut();
                  },
                  icon: Icon(Icons.logout_outlined),
                )
              : IconButton(
                  color: Colors.transparent,
                  onPressed: () {
                    ref.watch(employeeProvider.notifier).clearEmployee();
                  },
                  icon: Icon(Icons.refresh_outlined, color: Colors.red),
                ),
        ],
      ),
      backgroundColor: Colors.white,
      body: Padding(
        padding: EdgeInsetsGeometry.all(20),
        child: ref.watch(employeeProvider) == null ? IdInput() : EmpTimecard(),
      ),
    );
  }
}
