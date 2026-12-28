import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/complaint_model.dart';
import '../providers/complaint_provider.dart';
import '../widgets/complaint_card.dart';
import '../widgets/responsive_layout.dart';
import 'complaint_detail_screen.dart';

class ComplaintListScreen extends ConsumerWidget {
  const ComplaintListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncList = ref.watch(myComplaintsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Complaints')),
      body: asyncList.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (maps) {
          final complaints =
              maps.map((m) => ComplaintModel.fromMap(m)).toList();
          if (complaints.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.inbox, size: 64, color: Colors.grey),
                  Text('No complaints yet',
                      style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          return ResponsiveLayout(
            mobile: ListView.builder(
              itemCount: complaints.length,
              itemBuilder: (_, i) => ComplaintCard(
                complaint: complaints[i],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        ComplaintDetailScreen(complaint: complaints[i]),
                  ),
                ),
              ),
            ),
            tablet: GridView.builder(
              padding: const EdgeInsets.all(8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 3.4,
              ),
              itemCount: complaints.length,
              itemBuilder: (_, i) => ComplaintCard(
                complaint: complaints[i],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        ComplaintDetailScreen(complaint: complaints[i]),
                  ),
                ),
              ),
            ),
            desktop: GridView.builder(
              padding: const EdgeInsets.all(8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 3.2,
              ),
              itemCount: complaints.length,
              itemBuilder: (_, i) => ComplaintCard(
                complaint: complaints[i],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        ComplaintDetailScreen(complaint: complaints[i]),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}