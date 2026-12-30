import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import 'complaint_list_screen.dart';
import 'submit_complaint_screen.dart';
import 'notices_screen.dart';
import 'profile_screen.dart';
import 'admin_complaints_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authStateProvider);
    final user = auth.maybeWhen(data: (u) => u, orElse: () => null);
    final isAdmin = user?.isAdmin ?? false;

    final pages = isAdmin
        ? const [
            AdminComplaintsScreen(),
            NoticesScreen(),
            ProfileScreen(),
          ]
        : const [
            ComplaintListScreen(),
            SubmitComplaintScreen(),
            NoticesScreen(),
            ProfileScreen(),
          ];

    final destinations = isAdmin
        ? const [
            NavigationDestination(
                icon: Icon(Icons.admin_panel_settings), label: 'All Complaints'),
            NavigationDestination(icon: Icon(Icons.announcement), label: 'Notices'),
            NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
          ]
        : const [
            NavigationDestination(icon: Icon(Icons.list), label: 'Complaints'),
            NavigationDestination(icon: Icon(Icons.add), label: 'New'),
            NavigationDestination(icon: Icon(Icons.announcement), label: 'Notices'),
            NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
          ];

    // If index is out of range after role change, reset
    final safeIndex = _index >= pages.length ? 0 : _index;

    return Scaffold(
      body: IndexedStack(index: safeIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: safeIndex,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: destinations,
      ),
    );
  }
}