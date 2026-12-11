import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../config.dart';
import 'home_screen.dart';

class VerifyScreen extends StatefulWidget {
  final String email;
  const VerifyScreen({super.key, required this.email});
  @override State<VerifyScreen> createState() => _VerifyScreenState();
}
class _VerifyScreenState extends State<VerifyScreen> {
  final code = TextEditingController();
  bool busy = false;
  String? error;
  Future<void> verify() async {
    setState(() { busy = true; error = null; });
    try {
      final response = await http.post(Uri.parse('${AppConfig.apiBaseUrl}/auth/verify-code'),
        headers: {'Content-Type':'application/json'},
        body: jsonEncode({'email': widget.email, 'code': code.text.trim()}));
      final data = jsonDecode(response.body);
      if (response.statusCode != 200) throw Exception(data['error'] ?? 'کد معتبر نیست');
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', data['token']);
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const HomeScreen()), (_) => false);
    } catch(e) { setState(() => error = e.toString().replaceFirst('Exception: ','')); }
    finally { if (mounted) setState(() => busy = false); }
  }
  @override void dispose() { code.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('تأیید ایمیل')),
    body: Padding(padding: const EdgeInsets.all(24), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('کد ارسال‌شده به ${widget.email} را وارد کنید.'),
      const SizedBox(height: 20),
      TextField(controller: code, keyboardType: TextInputType.number, maxLength: 6, decoration: const InputDecoration(labelText: 'کد شش رقمی', border: OutlineInputBorder())),
      if (error != null) Text(error!, style: const TextStyle(color: Colors.red)),
      const SizedBox(height: 12),
      FilledButton(onPressed: busy ? null : verify, child: Text(busy ? 'در حال بررسی...' : 'تأیید و ورود')),
    ])),
  );
}
