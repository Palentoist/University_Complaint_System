import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/complaint_model.dart';

class ComplaintCard extends StatelessWidget {
  final ComplaintModel complaint;
  final VoidCallback? onTap;

  const ComplaintCard({super.key, required this.complaint, this.onTap});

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

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: _statusColor(complaint.status).withOpacity(.15),
          child: Icon(Icons.report_problem,
              color: _statusColor(complaint.status)),
        ),
        title: Text(complaint.title,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          '${complaint.category} • ${DateFormat('dd MMM, hh:mm a').format(complaint.createdAt)}',
        ),
        trailing: Chip(
          label: Text(complaint.status.replaceAll('_', ' ')),
          backgroundColor: _statusColor(complaint.status).withOpacity(.15),
          labelStyle: TextStyle(color: _statusColor(complaint.status)),
        ),
      ),
    );
  }
}