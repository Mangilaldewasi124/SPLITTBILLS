import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize Firebase. For Android this will read android/app/google-services.json
  await Firebase.initializeApp();
  runApp(const SplitBillApp());
}

class SplitBillApp extends StatelessWidget {
  const SplitBillApp({super.key});

  @override
  Widget build(BuildContext context) {
    final loggedIn = AuthService().currentUser != null;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Split Bill App",
      theme: ThemeData(primarySwatch: Colors.teal),
      home: loggedIn ? const HomeScreen() : const LoginScreen(),
    );
  }
}
