import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../config.dart';
import 'verify_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override State<LoginScreen> createState() => _LoginScreenState();
}
class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  bool busy = false;
  String? error;
  Future<void> sendCode() async {
    setState(() { busy = true; error = null; });
    try {
      final response = await http.post(Uri.parse('${AppConfig.apiBaseUrl}/auth/request-code'),
        headers: {'Content-Type':'application/json'},
        body: jsonEncode({'email': email.text.trim()}));
      final data = jsonDecode(response.body);
      if (response.statusCode != 200) throw Exception(data['error'] ?? 'خطا در ارسال کد');
      if (!mounted) return;
      Navigator.push(context, MaterialPageRoute(builder: (_) => VerifyScreen(email: email.text.trim())));
    } catch (e) { setState(() => error = e.toString().replaceFirst('Exception: ','')); }
    finally { if (mounted) setState(() => busy = false); }
  }
  @override void dispose() { email.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Nova Messenger')),
    body: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: Column(
      mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Icon(Icons.forum_rounded, size: 72, color: Color(0xFF3390EC)),
        const SizedBox(height: 18),
        const Text('به نوا خوش آمدید', textAlign: TextAlign.center, style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('برای ورود، ایمیل خود را وارد کنید.', textAlign: TextAlign.center),
        const SizedBox(height: 24),
        TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'ایمیل', border: OutlineInputBorder(), prefixIcon: Icon(Icons.email))),
        if (error != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(error!, style: const TextStyle(color: Colors.red))),
        const SizedBox(height: 16),
        FilledButton(onPressed: busy ? null : sendCode, child: Padding(padding: const EdgeInsets.all(13), child: Text(busy ? 'در حال ارسال...' : 'دریافت کد ورود'))),
      ],
    ))),
  );
}
