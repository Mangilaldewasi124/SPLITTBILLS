import 'package:flutter/material.dart';
import '../services/firestore_service.dart';

class AddFriendsScreen extends StatefulWidget {
  const AddFriendsScreen({super.key});
  @override
  State<AddFriendsScreen> createState() => _AddFriendsScreenState();
}

class _AddFriendsScreenState extends State<AddFriendsScreen> {
  final nameController = TextEditingController();
  final contactController = TextEditingController();
  bool loading = false;

  Future<void> _add() async {
    final name = nameController.text.trim();
    final contact = contactController.text.trim();
    if (name.isEmpty) return;
    setState(() => loading = true);
    await FirestoreService().addFriend(name, contact);
    setState(() {
      loading = false;
      nameController.clear();
      contactController.clear();
    });
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Friend added')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Friend')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Name')),
            const SizedBox(height: 8),
            TextField(controller: contactController, decoration: const InputDecoration(labelText: 'Phone or Email (optional)')),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: loading ? null : _add, child: loading ? const CircularProgressIndicator() : const Text('Add')),
            const SizedBox(height: 16),
            Expanded(child: FutureBuilder<List<Map<String, dynamic>>>(
              future: FirestoreService().getFriends(),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                final list = snap.data ?? [];
                if (list.isEmpty) return const Center(child: Text('No friends yet'));
                return ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final f = list[i];
                    return ListTile(
                      title: Text(f['name'] ?? ''),
                      subtitle: Text(f['contact'] ?? ''),
                    );
                  },
                );
              },
            ))
          ],
        ),
      ),
    );
  }
}
