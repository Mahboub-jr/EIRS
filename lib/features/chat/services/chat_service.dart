import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/incident_message_model.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Watch messages for a specific incident in real-time
  Stream<List<IncidentMessageModel>> watchMessages(String incidentId) {
    print("👀 [CHAT] Listening to messages for incident: $incidentId");
    return _firestore
        .collection('incident_chats')
        .doc(incidentId)
        .collection('messages')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) {
      print("📥 [CHAT] Received ${snapshot.docs.length} messages");
      return snapshot.docs
          .map((doc) => IncidentMessageModel.fromFirestore(doc))
          .toList();
    });
  }

  /// Send a message to the incident chat
  Future<void> sendMessage({
    required String incidentId,
    required String senderId,
    required String senderRole,
    required String message,
  }) async {
    print("📤 [CHAT] Sending message: $message (from: $senderRole)");
    
    final messageData = {
      'incidentId': incidentId,
      'senderId': senderId,
      'senderRole': senderRole,
      'message': message,
      'createdAt': FieldValue.serverTimestamp(),
      'isRead': false,
      'messageType': 'text',
    };

    await _firestore
        .collection('incident_chats')
        .doc(incidentId)
        .collection('messages')
        .add(messageData);

    // Update the last message or metadata in the main incident_chats document if needed
    await _firestore.collection('incident_chats').doc(incidentId).set({
      'lastMessage': message,
      'lastMessageAt': FieldValue.serverTimestamp(),
      'incidentId': incidentId,
    }, SetOptions(merge: true));
    
    print("✅ [CHAT] Message stored in Firestore");
  }

  /// Mark messages as read for an incident
  Future<void> markMessagesAsRead(String incidentId, String role) async {
    // Only mark messages from the OTHER role as read
    final otherRole = role == 'user' ? 'admin' : 'user';
    
    final querySnapshot = await _firestore
        .collection('incident_chats')
        .doc(incidentId)
        .collection('messages')
        .where('senderRole', isEqualTo: otherRole)
        .where('isRead', isEqualTo: false)
        .get();

    final batch = _firestore.batch();
    for (var doc in querySnapshot.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    
    if (querySnapshot.docs.isNotEmpty) {
      await batch.commit();
    }
  }
}
