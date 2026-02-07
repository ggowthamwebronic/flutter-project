// main.dart
import 'package:flutter/material.dart';
import 'package:supportapp/screens/chat_screen.dart';
import 'package:supportapp/screens/splash_screen.dart';
import 'package:supportapp/services/auth_service.dart';
import 'package:supportapp/screens/login_screen.dart';
import 'package:supportapp/screens/home_screen.dart';
import 'package:supportapp/widgets/floating_chat_widget.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize auth service
  final authService = AuthService();
  await authService.init();
  
  runApp(MyApp(isLoggedIn: authService.isLoggedIn));
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;

  const MyApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '24 SJU Store Monitor',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.red,
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: isLoggedIn ? const HomeScreen() : const SplashScreen(),
      // home: HomeScreen() ,
    );
  }
}