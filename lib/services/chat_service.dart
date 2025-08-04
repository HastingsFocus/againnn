import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String get currentUserId => _auth.currentUser!.uid;

  /// Send message between current user and otherUserId
  Future<void> sendMessage(String otherUserId, String message) async {
    final timestamp = FieldValue.serverTimestamp();
    final chatId = _getChatId(currentUserId, otherUserId);

    final messageData = {
      'senderId': currentUserId,
      'receiverId': otherUserId,
      'message': message,
      'timestamp': timestamp,
    };

    // Add to main chat collection
    await _firestore.collection('chats').doc(chatId).collection('messages').add(messageData);

    // Update recent chats for both users
    await _updateRecentChat(currentUserId, otherUserId, message, timestamp);
    await _updateRecentChat(otherUserId, currentUserId, message, timestamp);
  }

  /// Fetch messages stream for chat between currentUserId and otherUserId
  Stream<QuerySnapshot> getMessages(String otherUserId) {
    final chatId = _getChatId(currentUserId, otherUserId);

    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  /// Helper: get deterministic chatId (same for both users)
  String _getChatId(String uid1, String uid2) {
    return uid1.hashCode <= uid2.hashCode ? '${uid1}_$uid2' : '${uid2}_$uid1';
  }

  /// Update recent chats subcollection
  Future<void> _updateRecentChat(
      String userId,
      String otherUserId,
      String lastMessage,
      FieldValue timestamp,
      ) async {
    // get other user display name for UI
    final doc = await _firestore.collection('users').doc(otherUserId).get();
    final displayName = doc['displayName'] ?? 'Unknown';

    await _firestore
        .collection('recentChats')
        .doc(userId)
        .collection('chats')
        .doc(otherUserId)
        .set({
      'displayName': displayName,
      'lastMessage': lastMessage,
      'timestamp': timestamp,
    });
  }
}
