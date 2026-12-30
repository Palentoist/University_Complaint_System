import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/complaint_model.dart';

class ComplaintDetailScreen extends StatelessWidget {
  final ComplaintModel complaint;
  const ComplaintDetailScreen({super.key, required this.complaint});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Complaint Detail')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(complaint.title,
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Chip(label: Text(complaint.category)),
            const SizedBox(height: 12),
            Text(complaint.description),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.info_outline, size: 18, color: Colors.grey),
                const SizedBox(width: 6),
                Text('Status: ${complaint.status}',
                    style: const TextStyle(color: Colors.grey)),
              ],
            ),
            if (!kIsWeb &&
                complaint.imagePath != null &&
                File(complaint.imagePath!).existsSync()) ...[
              const SizedBox(height: 16),
              const Text('Attachment',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(File(complaint.imagePath!),
                    height: 200, fit: BoxFit.cover),
              ),
            ],
            if (complaint.latitude != null && complaint.longitude != null) ...[
              const SizedBox(height: 16),
              const Text('Location',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              SizedBox(
                height: 220,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: kIsWeb ||
                          !(Platform.isAndroid || Platform.isIOS)
                      ? Center(
                          child: Text(
                            'Lat: ${complaint.latitude}\nLng: ${complaint.longitude}',
                          ),
                        )
                      : GoogleMap(
                          initialCameraPosition: CameraPosition(
                            target: LatLng(
                                complaint.latitude!, complaint.longitude!),
                            zoom: 15,
                          ),
                          markers: {
                            Marker(
                              markerId: const MarkerId('complaint'),
                              position: LatLng(
                                  complaint.latitude!, complaint.longitude!),
                            )
                          },
                        ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}