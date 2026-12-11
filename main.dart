import 'package:flutter/material.dart';
import 'screens/login_screen.dart';

void main() => runApp(const NovaApp());

class NovaApp extends StatelessWidget {
  const NovaApp({super.key});
  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF17212B);
    const blue = Color(0xFF3390EC);
    return MaterialApp(
      title: 'Nova Messenger',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: blue),
        scaffoldBackgroundColor: const Color(0xFFF4F6F8),
        appBarTheme: const AppBarTheme(backgroundColor: navy, foregroundColor: Colors.white),
      ),
      home: const LoginScreen(),
    );
  }
}
