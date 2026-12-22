import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:shop_barcode_scan_v3/api/employee_service.dart';
import 'package:shop_barcode_scan_v3/api/notification_service.dart';
import 'package:shop_barcode_scan_v3/providers/employee_provider.dart';
import 'package:shop_barcode_scan_v3/screens/attendance/components/notification_card.dart';
import 'package:toastification/toastification.dart';
import 'package:virtual_keypad/virtual_keypad.dart';

final pinLayout = [
  [
    VirtualKey.character(text: '1'),
    VirtualKey.character(text: '2'),
    VirtualKey.character(text: '3'),
  ],
  [
    VirtualKey.character(text: '4'),
    VirtualKey.character(text: '5'),
    VirtualKey.character(text: '6'),
  ],
  [
    VirtualKey.character(text: '7'),
    VirtualKey.character(text: '8'),
    VirtualKey.character(text: '9'),
  ],
  [
    VirtualKey.action(action: KeyAction.backSpace),
    VirtualKey.character(text: '0'),
    VirtualKey.action(action: KeyAction.done, label: '✓'),
  ],
];

class IdInput extends ConsumerStatefulWidget {
  const IdInput({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _IdInputState();
}

class _IdInputState extends ConsumerState<IdInput> {
  final controller = TextEditingController();
  final idController = VirtualKeypadController();
  bool isLoading = false;
  late FocusNode focusNode;
  Map<String, dynamic>? notification;

  Future<void> fetchTodayNotification() async {
    try {
      final response = await NotificationService().getTodayNotification();
      if (!mounted) return;
      setState(() => notification = response);
    } on Exception catch (error) {
      debugPrint('Unable to load today\'s notification: $error');
      if (!mounted) return;
      toastification.show(
        title: const Text('Unable to load notification'),
        autoCloseDuration: const Duration(seconds: 2),
        type: ToastificationType.error,
        style: ToastificationStyle.fillColored,
        alignment: Alignment.bottomCenter,
        icon: const FaIcon(FontAwesomeIcons.exclamation),
      );
    }
  }

  void handleIdCheck() async {
    setState(() {
      isLoading = true;
    });
    final employees = await EmployeeService().checkEmployees(idController.text);
    if (!mounted) return;

    if (employees.length == 1) {
      setState(() {
        isLoading = false;
      });
      ref.read(employeeProvider.notifier).setEmployee(employees.first);
    } else if (employees.length > 1) {
      setState(() {
        isLoading = false;
      });
      if (!mounted) return;

      final selectedEmployee = await showDialog<Map<String, dynamic>>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadiusGeometry.circular(11),
            ),
            title: const Text('Select Employee'),
            content: Column(
              spacing: 13,
              children: [
                const Text(
                  'Multiple employees share this ID number. Choose your name.',
                ),
                ...employees.map((e) {
                  return ElevatedButton(
                    onPressed: () {
                      Navigator.of(dialogContext).pop(e);
                    },
                    child: Text('${e['firstName']} ${e['lastName']}'),
                  );
                }),
              ],
            ),
            // actions: employees
            //     .map(
            //       (employee) => TextButton(
            //         onPressed: () {
            //           Navigator.of(dialogContext).pop(employee);
            //         },
            //         child: Text(
            //           '${employee['firstName']} ${employee['lastName']}',
            //         ),
            //       ),
            //     )
            //     .toList(),
            // actionsOverflowButtonSpacing: 8,
          );
        },
      );

      if (!mounted || selectedEmployee == null) return;
      ref.read(employeeProvider.notifier).setEmployee(selectedEmployee);
    } else {
      setState(() {
        isLoading = false;
      });
      if (context.mounted) {
        toastification.show(
          title: Text('Check ID Number'),
          autoCloseDuration: const Duration(seconds: 2),
          type: ToastificationType.error,
          style: ToastificationStyle.fillColored,
          alignment: Alignment.bottomCenter,
          icon: FaIcon(FontAwesomeIcons.exclamation),
          callbacks: ToastificationCallbacks(
            onAutoCompleteCompleted: (value) {
              // ref.watch(employeeProvider.notifier).clearEmployee();
              idController.clear();
              focusNode.requestFocus();
            },
          ),
        );
      }
    }
  }

  @override
  void initState() {
    super.initState();
    focusNode = FocusNode();
    fetchTodayNotification();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      focusNode.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 400),
        child: Column(
          spacing: 28,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (notification != null)
              NotificationCard(notification: notification!),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 8,
              children: [
                Icon(Icons.badge_outlined),
                Text(
                  'Enter Employee ID Number',
                  style: TextStyle(fontSize: 20),
                ),
              ],
            ),
            TextField(
              focusNode: focusNode,
              textAlign: TextAlign.center,
              autofocus: true,

              decoration: InputDecoration(
                label: Text('ID Number'),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              style: TextStyle(fontSize: 40, letterSpacing: 0.2),
              controller: idController,
            ),
            VirtualKeypad(
              theme: VirtualKeypadTheme(
                backgroundColor: Colors.white,
                // keyColor: Colors.white,
                keyTextSize: 27,
                keyTextColor: Colors.black87,
                verticalGap: 10,
                horizontalGap: 10,
                actionKeyColor: Colors.blue.shade500,
                keyBorderRadius: 8,
                splashColor: Colors.white30,
              ),

              customLayout: pinLayout,
              type: KeyboardType.custom,
              standalone: true,
              onStandaloneInputAction: (action, text) async {
                if (action == KeyAction.done && idController.text.isNotEmpty) {
                  handleIdCheck();
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
