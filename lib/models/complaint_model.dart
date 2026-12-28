class ComplaintModel {
  final String id;
  final String title;
  final String description;
  final String category;
  final String status;
  final String userId;
  final String userEmail;
  final String? imagePath;
  final double? latitude;
  final double? longitude;
  final DateTime createdAt;

  ComplaintModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.status,
    required this.userId,
    required this.userEmail,
    this.imagePath,
    this.latitude,
    this.longitude,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category,
        'status': status,
        'userId': userId,
        'userEmail': userEmail,
        'imagePath': imagePath,
        'latitude': latitude,
        'longitude': longitude,
        'createdAt': createdAt.toIso8601String(),
      };

  factory ComplaintModel.fromMap(Map<dynamic, dynamic> m) => ComplaintModel(
        id: m['id'] ?? '',
        title: m['title'] ?? '',
        description: m['description'] ?? '',
        category: m['category'] ?? 'Other',
        status: m['status'] ?? 'pending',
        userId: m['userId'] ?? '',
        userEmail: m['userEmail'] ?? '',
        imagePath: m['imagePath'],
        latitude: (m['latitude'] as num?)?.toDouble(),
        longitude: (m['longitude'] as num?)?.toDouble(),
        createdAt: DateTime.tryParse(m['createdAt'] ?? '') ?? DateTime.now(),
      );

  ComplaintModel copyWith({String? status}) => ComplaintModel(
        id: id,
        title: title,
        description: description,
        category: category,
        status: status ?? this.status,
        userId: userId,
        userEmail: userEmail,
        imagePath: imagePath,
        latitude: latitude,
        longitude: longitude,
        createdAt: createdAt,
      );
}