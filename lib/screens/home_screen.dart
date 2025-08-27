import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'add_friends_screen.dart';
import 'upi_settings_screen.dart';
import 'split_bill_screen.dart';
import 'requests_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;
    return Scaffold(
      appBar: AppBar(
        title: const Text('SplitBill Home'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await AuthService().signOut();
              if (context.mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text('Logged in as: ${user?.email ?? ''}'),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const UpiSettingsScreen())), child: const Text('UPI Settings')),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddFriendsScreen())), child: const Text('Add Friends')),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SplitBillScreen())), child: const Text('Split Bill')),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RequestsScreen())), child: const Text('My Requests')),
          ],
        ),
      ),
    );
  }
}
