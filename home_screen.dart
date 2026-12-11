import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  Future<void> logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Nova Messenger'), actions: [
      IconButton(onPressed: () => logout(context), icon: const Icon(Icons.logout))
    ]),
    body: const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.chat_bubble_outline, size: 64, color: Color(0xFF3390EC)),
      SizedBox(height: 12),
      Text('حساب شما فعال شد', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      SizedBox(height: 6),
      Text('مرحله بعد: فهرست گفتگوها و پیام‌رسانی زنده'),
    ])),
  );
}
