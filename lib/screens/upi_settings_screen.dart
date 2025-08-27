import 'package:flutter/material.dart';
import '../services/firestore_service.dart';

class UpiSettingsScreen extends StatefulWidget {
  const UpiSettingsScreen({super.key});
  @override
  State<UpiSettingsScreen> createState() => _UpiSettingsScreenState();
}

class _UpiSettingsScreenState extends State<UpiSettingsScreen> {
  final upiController = TextEditingController();
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final upi = await FirestoreService().getUserUpiId();
    upiController.text = upi;
    if (mounted) setState(() => loading = false);
  }

  Future<void> _save() async {
    final upi = upiController.text.trim();
    if (upi.isEmpty || !upi.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a valid UPI ID')));
      return;
    }
    await FirestoreService().setUserUpiId(upi);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('UPI ID saved')));
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return Scaffold(
      appBar: AppBar(title: const Text('UPI Settings')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: upiController, decoration: const InputDecoration(labelText: '7878215571@ybl (e.g., name@bank)')),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
