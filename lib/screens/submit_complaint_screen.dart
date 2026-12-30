import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../models/complaint_model.dart';
import '../providers/auth_provider.dart';
import '../services/database_service.dart';

class SubmitComplaintScreen extends ConsumerStatefulWidget {
  const SubmitComplaintScreen({super.key});

  @override
  ConsumerState<SubmitComplaintScreen> createState() =>
      _SubmitComplaintScreenState();
}

class _SubmitComplaintScreenState extends ConsumerState<SubmitComplaintScreen> {
  final _title = TextEditingController();
  final _desc = TextEditingController();
  String _category = 'Academic';
  bool _loading = false;

  XFile? _image;
  Position? _position;

  static const _categories = [
    'Academic', 'Hostel', 'Transport', 'Cafeteria', 'Infrastructure', 'Other'
  ];

  String? get _uid => ref.read(authStateProvider).valueOrNull?.uid;

  @override
  void initState() {
    super.initState();
    _restoreDraft();
  }

  Future<void> _restoreDraft() async {
    final uid = _uid;
    if (uid == null) return;
    final d = await DatabaseService.getDraft(uid);
    if (d == null || !mounted) return;
    setState(() {
      _title.text = d['title'];
      _desc.text = d['description'];
      _category = d['category'];
    });
  }

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: !kIsWeb && (Platform.isAndroid || Platform.isIOS)
          ? ImageSource.camera
          : ImageSource.gallery,
      imageQuality: 70,
    );
    if (picked == null) return;
    var file = picked;
    if (!kIsWeb) {
      // Copy out of the temporary cache so the photo isn't lost
      final dir = await getApplicationDocumentsDirectory();
      final path = p.join(dir.path, '${DateTime.now().microsecondsSinceEpoch}_${picked.name}');
      await picked.saveTo(path);
      file = XFile(path);
    }
    if (mounted) setState(() => _image = file);
  }

  Future<void> _getLocation() async {
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Allow location access in settings')));
        }
        return;
      }
      final pos = await Geolocator.getCurrentPosition();
      if (!mounted) return;
      setState(() => _position = pos);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Location: ${pos.latitude}, ${pos.longitude}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Location error: $e')));
      }
    }
  }

  Future<void> _submit() async {
    if (_title.text.trim().isEmpty || _desc.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fill title & description')),
      );
      return;
    }
    setState(() => _loading = true);
    try {
      final user = ref.read(authStateProvider).maybeWhen(
            data: (u) => u,
            orElse: () => null,
          );
      if (user == null) throw Exception('Not logged in');

      final complaint = ComplaintModel(
        id: '',
        title: _title.text.trim(),
        description: _desc.text.trim(),
        category: _category,
        status: 'pending',
        userId: user.uid,
        userEmail: user.email,
        imagePath: _image?.path,
        latitude: _position?.latitude,
        longitude: _position?.longitude,
        createdAt: DateTime.now(),
      );
      await DatabaseService.addComplaint(complaint.toMap());
      await DatabaseService.deleteDraft(user.uid);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Complaint submitted!')),
        );
        _title.clear();
        _desc.clear();
        setState(() {
          _image = null;
          _position = null;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _saveDraft() async {
    final uid = _uid;
    if (uid == null) return;
    await DatabaseService.saveDraft(uid, _title.text, _desc.text, _category);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Draft saved locally')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Submit Complaint'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            tooltip: 'Save Draft',
            onPressed: _saveDraft,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              children: [
                TextField(
                  controller: _title,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _desc,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _category,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                  items: _categories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setState(() => _category = v!),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickImage,
                        icon: const Icon(Icons.camera_alt),
                        label: Text(_image == null ? 'Add Photo' : 'Photo Added'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _getLocation,
                        icon: const Icon(Icons.location_on),
                        label: Text(
                            _position == null ? 'Add Location' : 'Location Set'),
                      ),
                    ),
                  ],
                ),
                if (_image != null && !kIsWeb)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(File(_image!.path),
                          height: 140, fit: BoxFit.cover),
                    ),
                  ),
                if (_image != null && kIsWeb)
                  const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: Text('Photo selected (preview not shown on web)'),
                  ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: _loading ? null : _submit,
                    icon: _loading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.send),
                    label: const Text('Submit Complaint'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}