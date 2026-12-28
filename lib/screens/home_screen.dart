import 'package:flutter/material.dart';
import 'complaint_list_screen.dart';
import 'submit_complaint_screen.dart';
import 'notices_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  final _pages = const [
    ComplaintListScreen(),
    SubmitComplaintScreen(),
    NoticesScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.list), label: 'Complaints'),
          NavigationDestination(icon: Icon(Icons.add), label: 'New'),
          NavigationDestination(icon: Icon(Icons.announcement), label: 'Notices'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}