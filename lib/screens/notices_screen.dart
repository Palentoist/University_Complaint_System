import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/notice_model.dart';
import '../providers/auth_provider.dart';
import '../providers/notice_provider.dart';
import '../services/database_service.dart';
import '../widgets/notice_card.dart';

class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  Future<void> _showAddDialog(BuildContext context, WidgetRef ref) async {
    final title = TextEditingController();
    final body = TextEditingController();

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add Notice'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: title,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: body,
              decoration: const InputDecoration(labelText: 'Body'),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (title.text.trim().isEmpty || body.text.trim().isEmpty) return;
              final user = ref.read(authStateProvider).maybeWhen(
                    data: (u) => u,
                    orElse: () => null,
                  );
              final notice = NoticeModel(
                id: '',
                title: title.text.trim(),
                body: body.text.trim(),
                author: user?.email ?? 'Admin',
                createdAt: DateTime.now(),
              );
              await DatabaseService.addNotice(notice.toMap());
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Post'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncList = ref.watch(noticesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Notices & Announcements')),
      floatingActionButton: ref.watch(authStateProvider).valueOrNull?.isAdmin != true
          ? null
          : FloatingActionButton(
        onPressed: () => _showAddDialog(context, ref),
        child: const Icon(Icons.add),
      ),
      body: asyncList.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (maps) {
          final notices = maps.map((m) => NoticeModel.fromMap(m)).toList();
          if (notices.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.announcement, size: 64, color: Colors.grey),
                  Text('No notices yet',
                      style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }
          return ListView.builder(
            itemCount: notices.length,
            itemBuilder: (_, i) => NoticeCard(notice: notices[i]),
          );
        },
      ),
    );
  }
}