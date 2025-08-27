import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/firestore_service.dart';

class RequestsScreen extends StatelessWidget {
  const RequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fs = FirestoreService();
    return Scaffold(
      appBar: AppBar(title: const Text('My Requests')),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: fs.streamMyRequests(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          final list = snap.data ?? [];
          if (list.isEmpty) return const Center(child: Text('No requests'));
          return ListView.builder(
            itemCount: list.length,
            itemBuilder: (_, i) {
              final it = list[i];
              final id = it['id'] as String? ?? '';
              final name = it['friendName'] as String? ?? '';
              final amount = it['amount']?.toString() ?? '';
              final status = it['status'] as String? ?? 'pending';
              final link = it['upiLink'] as String? ?? '';
              return Card(
                child: ListTile(
                  title: Text(name),
                  subtitle: Text('₹$amount • ${it['note'] ?? ''}\nStatus: ${status.toUpperCase()}'),
                  isThreeLine: true,
                  trailing: status == 'paid'
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : PopupMenuButton<String>(
                          onSelected: (c) async {
                            if (c == 'Mark Paid') {
                              await fs.updateRequestStatus(id, 'paid');
                              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Marked paid')));
                            } else if (c == 'Open UPI') {
                              final uri = Uri.parse(link);
                              if (await canLaunchUrl(uri)) {
                                await launchUrl(uri, mode: LaunchMode.externalApplication);
                              } else if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No UPI app found')));
                              }
                            }
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'Mark Paid', child: Text('Mark Paid')),
                            PopupMenuItem(value: 'Open UPI', child: Text('Open UPI')),
                          ],
                        ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
