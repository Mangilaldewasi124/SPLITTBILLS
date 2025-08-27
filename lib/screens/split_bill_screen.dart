import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/firestore_service.dart';

class SplitBillScreen extends StatefulWidget {
  const SplitBillScreen({super.key});
  @override
  State<SplitBillScreen> createState() => _SplitBillScreenState();
}

class _SplitBillScreenState extends State<SplitBillScreen> {
  final amountController = TextEditingController();
  final noteController = TextEditingController(text: 'Shared bill');
  List<Map<String, dynamic>> friends = [];
  List<String> selectedIds = [];
  bool loading = false;
  List<Map<String, String>> generatedLinks = [];

  @override
  void initState() {
    super.initState();
    _loadFriends();
  }

  Future<void> _loadFriends() async {
    friends = await FirestoreService().getFriends();
    if (mounted) setState(() {});
  }

  Future<void> _create() async {
    final text = amountController.text.trim();
    final total = double.tryParse(text);
    if (total == null || total <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter valid amount')));
      return;
    }
    final selected = friends.where((f) => selectedIds.contains(f['id'])).toList();
    if (selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Select at least one friend')));
      return;
    }

    setState(() => loading = true);
    try {
      generatedLinks = await FirestoreService().createSplitRequests(totalAmount: total, note: noteController.text.trim(), selectedFriends: selected);
      if (mounted) setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Requests created')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _launch(String link) async {
    final uri = Uri.parse(link);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No UPI app found')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Split Bill')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: amountController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Total Amount (₹)')),
            const SizedBox(height: 8),
            TextField(controller: noteController, decoration: const InputDecoration(labelText: 'Note')),
            const SizedBox(height: 12),
            const Align(alignment: Alignment.centerLeft, child: Text('Select friends to split with:', style: TextStyle(fontWeight: FontWeight.bold))),
            const SizedBox(height: 8),
            Expanded(
              child: friends.isEmpty ? const Center(child: Text('No friends added')) : ListView.builder(
                itemCount: friends.length,
                itemBuilder: (_, i) {
                  final f = friends[i];
                  final id = f['id'] as String;
                  return CheckboxListTile(
                    value: selectedIds.contains(id),
                    title: Text(f['name'] ?? ''),
                    subtitle: Text(f['contact'] ?? ''),
                    onChanged: (v) {
                      setState(() {
                        if (v == true) selectedIds.add(id); else selectedIds.remove(id);
                      });
                    },
                  );
                },
              ),
            ),
            ElevatedButton(onPressed: loading ? null : _create, child: loading ? const CircularProgressIndicator() : const Text('Create Requests')),
            const SizedBox(height: 12),
            if (generatedLinks.isNotEmpty) const Text('Generated Links:'),
            ...generatedLinks.map((g) => Card(
              child: ListTile(
                title: Text(g['name'] ?? ''),
                subtitle: Text(g['link'] ?? ''),
                trailing: TextButton(onPressed: () => _launch(g['link']!), child: const Text('Open UPI')),
              ),
            )),
          ],
        ),
      ),
    );
  }
}
