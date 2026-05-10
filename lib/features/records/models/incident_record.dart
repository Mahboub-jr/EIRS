import 'package:cloud_firestore/cloud_firestore.dart';

class IncidentRecord {
  final String id;
  final String displayId;
  final String type;
  final String description;
  final DateTime reportedAt;
  final List<String> mediaUrls;
  final double latitude;
  final double longitude;
  final String? voiceUrl;
  final String status;
  final String priority;

  IncidentRecord({
    required this.id,
    required this.displayId,
    required this.type,
    required this.description,
    required this.reportedAt,
    required this.mediaUrls,
    required this.latitude,
    required this.longitude,
    this.voiceUrl,
    required this.status,
    required this.priority,
  });

  factory IncidentRecord.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return IncidentRecord.fromMap(data, doc.id);
  }

  factory IncidentRecord.fromMap(Map<String, dynamic> data, String id) {
    final location = data['location'] as Map<String, dynamic>?;
    
    DateTime reportedAt;
    if (data['createdAt'] is Timestamp) {
      reportedAt = (data['createdAt'] as Timestamp).toDate();
    } else if (data['createdAt'] is String) {
      reportedAt = DateTime.parse(data['createdAt']);
    } else {
      reportedAt = DateTime.now();
    }

    return IncidentRecord(
      id: id,
      displayId: data['displayId'] ?? 'N/A',
      type: data['type'] ?? 'Other',
      description: data['description'] ?? '',
      reportedAt: reportedAt,
      mediaUrls: List<String>.from(data['mediaUrls'] ?? []),
      latitude: location?['latitude'] ?? 0.0,
      longitude: location?['longitude'] ?? 0.0,
      voiceUrl: data['voiceUrl'],
      status: data['status'] ?? 'submitted',
      priority: data['priority'] ?? 'medium',
    );
  }
}
