import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shop_barcode_scan_v3/api/auth_service.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: BottomAppBar(
        color: Colors.transparent,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [Text('Ver 1.00')],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: 300, maxWidth: 400),
          child: Column(
            spacing: 16,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image(
                image: AssetImage('assets/logo_clear.png'),
                height: 180,
                width: 180,
              ),
              Align(
                alignment: AlignmentGeometry.centerLeft,
                child: Text(
                  'Enter Credentials To Begin',
                  style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                ),
              ),
              TextField(
                style: TextStyle(fontSize: 23),
                controller: _emailController,
                decoration: InputDecoration(
                  label: Text('Email'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
              ),
              TextField(
                style: TextStyle(fontSize: 23),
                controller: _passwordController,
                decoration: InputDecoration(
                  label: Text('Password'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
                obscureText: true,
              ),

              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(elevation: 3),
                  onPressed: () async {
                    setState(() {
                      isLoading = true;
                    });
                    try {
                      await AuthService().signInEmail(
                        _emailController.text,
                        _passwordController.text,
                      );
                      isLoading = false;
                    } catch (e) {
                      setState(() {
                        isLoading = false;
                      });
                      _emailController.clear();
                      _passwordController.clear();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: Colors.red,
                            content: Text('Check Credentials and Retry!'),
                          ),
                        );
                      }
                    }
                  },
                  child: isLoading
                      ? CircularProgressIndicator()
                      : Text('SUBMIT', style: TextStyle(fontSize: 21)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
