import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/complaint_model.dart';
import '../providers/complaint_provider.dart';
import 'complaint_detail_screen.dart';
import '../services/database_service.dart';

class AdminComplaintsScreen extends ConsumerWidget {
  const AdminComplaintsScreen({super.key});

  Future<void> _setStatus(
      BuildContext context, String id, String status) async {
    await DatabaseService.updateComplaintStatus(id, status);
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Marked as $status')));
    }
  }

  Future<void> _delete(
      BuildContext context, String id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete complaint?'),
        content: const Text(
            'This will permanently remove it. Use this only for fake/invalid complaints.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await DatabaseService.deleteComplaint(id);
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Complaint deleted')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncList = ref.watch(allComplaintsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin — All Complaints'),
      ),
      body: asyncList.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (maps) {
          final complaints = maps.map((m) => ComplaintModel.fromMap(m)).toList();
          if (complaints.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.verified, size: 64, color: Colors.green),
                  Text('No complaints to review',
                      style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }
          return ListView.builder(
            itemCount: complaints.length,
            itemBuilder: (_, i) {
              final c = complaints[i];
              return Card(
                margin:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: InkWell(
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => ComplaintDetailScreen(complaint: c))),
                  child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(c.title,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16)),
                          ),
                          Chip(
                            label: Text(c.status.replaceAll('_', ' ')),
                            backgroundColor: _statusColor(c.status).withValues(alpha: .15),
                            labelStyle: TextStyle(color: _statusColor(c.status)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text('${c.category} • by ${c.userEmail}',
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 12)),
                      const SizedBox(height: 8),
                      Text(c.description),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () =>
                                _setStatus(context, c.id, 'in_progress'),
                            icon: const Icon(Icons.timelapse, size: 18),
                            label: const Text('In Progress'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () =>
                                _setStatus(context, c.id, 'resolved'),
                            icon: const Icon(Icons.check_circle, size: 18),
                            label: const Text('Resolve'),
                          ),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red, foregroundColor: Colors.white),
                            onPressed: () => _delete(context, c.id),
                            icon: const Icon(Icons.delete, size: 18),
                            label: const Text('Delete'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Color _statusColor(String s) {
    switch (s) {
      case 'resolved':
        return Colors.green;
      case 'in_progress':
        return Colors.orange;
      default:
        return Colors.red;
    }
  }
}