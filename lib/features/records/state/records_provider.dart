import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/incident_record.dart';
import '../data/records_repository_provider.dart';
import '../../auth/state/auth_provider.dart';

final recordsProvider = StreamProvider<List<IncidentRecord>>((ref) async* {
  final authState = ref.watch(authProvider);
  final userId = authState.user?.id;
  
  if (userId == null) {
    yield [];
    return;
  }
  
  final repo = ref.watch(recordsRepositoryProvider);
  
  // Start with local records for instant feedback
  final prefs = await SharedPreferences.getInstance();
  final localJson = prefs.getStringList('local_incident_records') ?? [];
  final localRecords = localJson.map((j) {
    final data = jsonDecode(j);
    return IncidentRecord.fromMap(data, data['id'] ?? '');
  }).toList();
  
  yield localRecords;

  // Then stream from Firestore and merge
  await for (final remoteRecords in repo.watchUserRecords(userId)) {
    // Merge remote with local, preferring remote for existing ones (updates status)
    final Map<String, IncidentRecord> merged = {};
    
    // Add local first
    for (var r in localRecords) {
      merged[r.displayId] = r;
    }
    
    // Override/Add remote
    for (var r in remoteRecords) {
      merged[r.displayId] = r;
    }
    
    final result = merged.values.toList();
    result.sort((a, b) => b.reportedAt.compareTo(a.reportedAt));
    
    yield result;
  }
});
