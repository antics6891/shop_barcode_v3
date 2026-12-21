import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:shop_barcode_scan_v3/api/employee_service.dart';
import 'package:shop_barcode_scan_v3/api/notification_service.dart';
import 'package:shop_barcode_scan_v3/providers/employee_provider.dart';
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
    final res = await EmployeeService().checkEmployee(idController.text);

    if (res != null) {
      setState(() {
        isLoading = false;
      });
      ref.read(employeeProvider.notifier).setEmployee(res);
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
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (notification != null)
              Card(
                color: Colors.pink.shade100,
                elevation: 3,
                // margin: const EdgeInsets.only(bottom: 24),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        notification!['title']?.toString() ?? 'Notification',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (notification!['description'] != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          notification!['description'].toString(),
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 16),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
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
