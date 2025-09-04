// chat_service.dart
// import 'package:chat_app_flutter/chat/model/model.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// class ChatService {
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
//   final FirebaseAuth _auth = FirebaseAuth.instance;

//   String get currentUserId => _auth.currentUser?.uid ?? '';

//   Stream<List<UserModel>> getAllUsers() {
//     if (currentUserId.isEmpty) {
//       return Stream.value([]); // Return empty if not authenticated
//     }

//     return _firestore
//         .collection('users')
//         .where('uid', isNotEqualTo: currentUserId)
//         .snapshots()
//         .map((snapshot) {
//           return snapshot.docs
//               .map((doc) => UserModel.fromMap(doc.data()))
//               .where(
//                 (user) => user.uid != currentUserId,
//               ) // Double check to exclude current user
//               .toList();
//         });
//   }

//   // UPDATED: Update user online status
//   Future<void> updateUserOnlineStatus(bool isOnline) async {
//     if (currentUserId.isEmpty) return;

//     try {
//       await _firestore.collection('users').doc(currentUserId).update({
//         'isOnline': isOnline,
//         'lastSeen': FieldValue.serverTimestamp(),
//       });
//     } catch (e) {
//       print('Error updating online status: $e');
//     }
//   }
//   Future<void> markMessagesAsRead(String chatId) async {
//     try {
//       final currentUser = FirebaseAuth.instance.currentUser;
//       if (currentUser == null) return;
//       final chatRef = _firestore.collection('chats').doc(chatId);
//       await chatRef.update({'unreadCount.${currentUser.uid}': 0});

//       // ADD THIS: Mark individual messages as read
//       final messagesQuery = await _firestore
//           .collection('messages')
//           .where('chatId', isEqualTo: chatId)
//           .where('senderId', isNotEqualTo: currentUser.uid)
//           .get();
//       final batch = _firestore.batch();
//       for (var doc in messagesQuery.docs) {
//         batch.update(doc.reference, {
//           'readBy.${currentUser.uid}': FieldValue.serverTimestamp(),
//         });
//       }
//       await batch.commit();
//     } catch (e) {
//       print('Error marking messages as read: $e');
//     }
//   }
//   Future<String> sendMessage({
//     required String chatId,
//     required String message,
//   }) async {
//     try {
//       final currentUser = _auth.currentUser!;
//       final messageId = _firestore.collection('messages').doc().id;

//       final messageModel = MessageModel(
//         messageId: messageId,
//         senderId: currentUserId,
//         senderName: currentUser.displayName ?? 'User',
//         message: message,
//         timestamp: DateTime.now(),
//         readBy: {}, // ADD THIS
//         // deliveredTo: {},
//       );

//       final batch = _firestore.batch();

//       // Add message
//       batch.set(_firestore.collection('messages').doc(messageId), {
//         ...messageModel.toMap(),
//         'chatId': chatId,
//       });

//       // Update chat - FIXED: Only increment unread count for OTHER user
//       final chatDoc = await _firestore.collection('chats').doc(chatId).get();
//       final chatData = chatDoc.data()!;
//       final participants = List<String>.from(chatData['participants']);
//       final otherUserId = participants.firstWhere((id) => id != currentUserId);

//       batch.update(_firestore.collection('chats').doc(chatId), {
//         'lastMessage': message,
//         'lastMessageTime': FieldValue.serverTimestamp(),
//         'lastSenderId': currentUserId,
//         'unreadCount.$otherUserId': FieldValue.increment(1),
//         'unreadCount.$currentUserId': 0, // ADD THIS LINE
//         // Don't increment for current user (sender)
//       });

//       await batch.commit();
//       return 'success';
//     } catch (e) {
//       return e.toString();
//     }
//   }

//   // UPDATED: Send message request - allow sending after rejection
//   Future<String> sendMessageRequest({
//     required String receiverId,
//     required String receiverName,
//     required String receiverEmail,
//   }) async {
//     try {
//       final currentUser = _auth.currentUser!;
//       final requestId = '${currentUserId}_$receiverId';

//       // Check if request already exists
//       final existingRequest = await _firestore
//           .collection('messageRequests')
//           .doc(requestId)
//           .get();

//       if (existingRequest.exists) {
//         final status = existingRequest.data()!['status'];
//         // FIXED: Only prevent if status is 'pending', allow if 'rejected'
//         if (status == 'pending') {
//           return 'Request already sent';
//         }
//         // If status is 'rejected', we'll overwrite it below
//       }

//       final request = MessageRequestModel(
//         id: requestId,
//         senderId: currentUserId,
//         receiverId: receiverId,
//         senderName: currentUser.displayName ?? 'User',
//         senderEmail: currentUser.email ?? '',
//         status: 'pending',
//         createdAt: DateTime.now(),
//       );

//       // FIXED: Use set() instead of add to overwrite rejected requests
//       await _firestore
//           .collection('messageRequests')
//           .doc(requestId)
//           .set(request.toMap());

//       return 'success';
//     } catch (e) {
//       return e.toString();
//     }
//   }

//   // Get pending requests for current user
//   Stream<List<MessageRequestModel>> getPendingRequests() {
//     return _firestore
//         .collection('messageRequests')
//         .where('receiverId', isEqualTo: currentUserId)
//         .where('status', isEqualTo: 'pending')
//         .snapshots()
//         .map(
//           (snapshot) => snapshot.docs
//               .map((doc) => MessageRequestModel.fromMap(doc.data()))
//               .toList(),
//         );
//   }

//   // ALTERNATIVE APPROACH: Delete rejected requests completely
//   // Add this method to completely remove rejected requests
//   Future<void> cleanupRejectedRequests() async {
//     try {
//       // Get all rejected requests involving current user
//       final rejectedAsSender = await _firestore
//           .collection('messageRequests')
//           .where('senderId', isEqualTo: currentUserId)
//           .where('status', isEqualTo: 'rejected')
//           .get();

//       final rejectedAsReceiver = await _firestore
//           .collection('messageRequests')
//           .where('receiverId', isEqualTo: currentUserId)
//           .where('status', isEqualTo: 'rejected')
//           .get();

//       final batch = _firestore.batch();

//       // Delete all rejected requests
//       for (final doc in rejectedAsSender.docs) {
//         batch.delete(doc.reference);
//       }
//       for (final doc in rejectedAsReceiver.docs) {
//         batch.delete(doc.reference);
//       }

//       await batch.commit();
//     } catch (e) {
//       print('Error cleaning up rejected requests: $e');
//     }
//   }

//   // Accept message request
//   Future<String> acceptMessageRequest(String requestId, String senderId) async {
//     try {
//       final batch = _firestore.batch();

//       // Update request status
//       batch.update(_firestore.collection('messageRequests').doc(requestId), {
//         'status': 'accepted',
//       });

//       // Create friendship document
//       final friendshipId = _generateChatId(currentUserId, senderId);
//       batch.set(_firestore.collection('friendships').doc(friendshipId), {
//         'participants': [currentUserId, senderId],
//         'createdAt': FieldValue.serverTimestamp(),
//       });

//       // Create chat document
//       batch.set(_firestore.collection('chats').doc(friendshipId), {
//         'chatId': friendshipId,
//         'participants': [currentUserId, senderId],
//         'lastMessage': '',
//         'lastSenderId': '',
//         'lastMessageTime': FieldValue.serverTimestamp(),
//         'unreadCount': {currentUserId: 0, senderId: 0},
//       });

//       // Send system message
//       final messageId = _firestore.collection('messages').doc().id;
//       batch.set(_firestore.collection('messages').doc(messageId), {
//         'messageId': messageId,
//         'chatId': friendshipId,
//         'senderId': 'system',
//         'senderName': 'System',
//         'message':
//             'Your request has been accepted. You can now start chatting!',
//         'timestamp': FieldValue.serverTimestamp(),
//         'type': 'system',
//       });

//       await batch.commit();
//       return 'success';
//     } catch (e) {
//       return e.toString();
//     }
//   }

//   Future<String> rejectMessageRequest(
//     String requestId, {
//     bool deleteRequest = true,
//   }) async {
//     try {
//       if (deleteRequest) {
//         // OPTION 1: Delete the request completely (recommended)
//         await _firestore.collection('messageRequests').doc(requestId).delete();
//       } else {
//         // OPTION 2: Keep the request but mark as rejected
//         await _firestore.collection('messageRequests').doc(requestId).update({
//           'status': 'rejected',
//         });
//       }
//       return 'success';
//     } catch (e) {
//       return e.toString();
//     }
//   }

//   // Get user's chats (friends only)
//   Stream<List<ChatModel>> getUserChats() {
//     return _firestore
//         .collection('chats')
//         .where('participants', arrayContains: currentUserId)
//         .orderBy('lastMessageTime', descending: true)
//         .snapshots()
//         .map(
//           (snapshot) => snapshot.docs
//               .map((doc) => ChatModel.fromMap(doc.data()))
//               .toList(),
//         );
//   }
//   // Get messages for a chat
//   Stream<List<MessageModel>> getChatMessages(String chatId) {
//     return _firestore
//         .collection('messages')
//         .where('chatId', isEqualTo: chatId)
//         .orderBy('timestamp', descending: true)
//         .snapshots()
//         .map(
//           (snapshot) => snapshot.docs
//               .map((doc) => MessageModel.fromMap(doc.data()))
//               .toList(),
//         );
//   }

//   // Unfriend user
//   Future<String> unfriendUser(String chatId, String friendId) async {
//     try {
//       final batch = _firestore.batch();

//       // Delete friendship
//       batch.delete(_firestore.collection('friendships').doc(chatId));

//       // Delete chat
//       batch.delete(_firestore.collection('chats').doc(chatId));

//       // Delete all messages in the chat
//       final messages = await _firestore
//           .collection('messages')
//           .where('chatId', isEqualTo: chatId)
//           .get();

//       for (final doc in messages.docs) {
//         batch.delete(doc.reference);
//       }

//       await batch.commit();
//       return 'success';
//     } catch (e) {
//       return e.toString();
//     }
//   }

//   // Check if users are friends
//   Future<bool> areUsersFriends(String userId1, String userId2) async {
//     final chatId = _generateChatId(userId1, userId2);
//     final friendship = await _firestore
//         .collection('friendships')
//         .doc(chatId)
//         .get();
//     return friendship.exists;
//   }

//   // Check if request exists
//   Future<String?> getRequestStatus(String userId1, String userId2) async {
//     final requestId1 = '${userId1}_$userId2';
//     final requestId2 = '${userId2}_$userId1';

//     final request1 = await _firestore
//         .collection('messageRequests')
//         .doc(requestId1)
//         .get();

//     if (request1.exists) {
//       return request1.data()!['status'];
//     }

//     final request2 = await _firestore
//         .collection('messageRequests')
//         .doc(requestId2)
//         .get();

//     if (request2.exists) {
//       return request2.data()!['status'];
//     }

//     return null;
//   }

//   String _generateChatId(String userId1, String userId2) {
//     final ids = [userId1, userId2];
//     ids.sort();
//     return '${ids[0]}_${ids[1]}';
//   }
// }

// final chatServiceProvider = Provider<ChatService>((ref) {
//   return ChatService();
// });

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_firebase_chat_app/chat/model/message_model.dart';
import 'package:flutter_firebase_chat_app/chat/model/model.dart';
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';


class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get currentUserId => _auth.currentUser?.uid ?? '';

  // -------------------- USERS --------------------
  Stream<List<UserModel>> getAllUsers() {
    if (currentUserId.isEmpty) return Stream.value([]);

    return _firestore
        .collection('users')
        .where('uid', isNotEqualTo: currentUserId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => UserModel.fromMap(doc.data()))
            .where((user) => user.uid != currentUserId)
            .toList());
  }

  Future<void> updateUserOnlineStatus(bool isOnline) async {
    if (currentUserId.isEmpty) return;
    try {
      await _firestore.collection('users').doc(currentUserId).update({
        'isOnline': isOnline,
        'lastSeen': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error updating online status: $e');
    }
  }

  // -------------------- MESSAGES --------------------
  Future<void> markMessagesAsRead(String chatId) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    final batch = _firestore.batch();

    // Mark chat unread count 0 for current user
    final chatRef = _firestore.collection('chats').doc(chatId);
    batch.update(chatRef, {'unreadCount.${currentUser.uid}': 0});

    // Mark individual messages as read
    final messagesQuery = await _firestore
        .collection('messages')
        .where('chatId', isEqualTo: chatId)
        .where('senderId', isNotEqualTo: currentUser.uid)
        .get();

    for (var doc in messagesQuery.docs) {
      batch.update(doc.reference, {'readBy.${currentUser.uid}': FieldValue.serverTimestamp()});
    }

    await batch.commit();
  }

  // Future<String> sendMessage({required String chatId, required String message}) async {
  //   try {
  //     final currentUser = _auth.currentUser!;
  //     final messageId = _firestore.collection('messages').doc().id;

  //     final messageModel = MessageModel(
  //       messageId: messageId,
  //       senderId: currentUserId,
  //       senderName: currentUser.displayName ?? 'User',
  //       message: message,
  //       timestamp: DateTime.now(),
        
  //       readBy: {},
  //     );

  //     final batch = _firestore.batch();

  //     batch.set(_firestore.collection('messages').doc(messageId), {
  //       ...messageModel.toMap(),
  //       'chatId': chatId,
  //     });

  //     final chatDoc = await _firestore.collection('chats').doc(chatId).get();
  //     final chatData = chatDoc.data()!;
  //     final participants = List<String>.from(chatData['participants']);
  //     final otherUserId = participants.firstWhere((id) => id != currentUserId);

  //     batch.update(_firestore.collection('chats').doc(chatId), {
  //       'lastMessage': message,
  //       'lastMessageTime': FieldValue.serverTimestamp(),
  //       'lastSenderId': currentUserId,
  //       'unreadCount.$otherUserId': FieldValue.increment(1),
  //       'unreadCount.$currentUserId': 0,
  //     });

  //     await batch.commit();
  //     return 'success';
  //   } catch (e) {
  //     return e.toString();
  //   }
  // }
// Replace your sendMessage method in ChatService with this:

  Future<String> sendMessage({
    required String chatId,
    required String message,
  }) async {
    try {
      final currentUser = _auth.currentUser!;
      final messageId = _firestore.collection('messages').doc().id;

      // final messageModel = MessageModel(
      //   messageId: messageId,
      //   senderId: currentUserId,
      //   senderName: currentUser.displayName ?? 'User',
      //   message: message,
      //   timestamp:
      //       DateTime.now(), // Keep local timestamp for immediate UI update
      //   readBy: {},
      // );

      final batch = _firestore.batch();

      // Use server timestamp for consistency across devices
      batch.set(_firestore.collection('messages').doc(messageId), {
        'messageId': messageId,
        'senderId': currentUserId,
        'senderName': currentUser.displayName ?? 'User',
        'message': message,
        'timestamp':
            FieldValue.serverTimestamp(), // Server timestamp for consistency
        'readBy': {},
        'chatId': chatId,
        'type': 'user', // Add message type
      });

      final chatDoc = await _firestore.collection('chats').doc(chatId).get();
      if (!chatDoc.exists) {
        return 'Chat not found';
      }

      final chatData = chatDoc.data()!;
      final participants = List<String>.from(chatData['participants']);
      final otherUserId = participants.firstWhere((id) => id != currentUserId);

      batch.update(_firestore.collection('chats').doc(chatId), {
        'lastMessage': message,
        'lastMessageTime': FieldValue.serverTimestamp(),
        'lastSenderId': currentUserId,
        'unreadCount.$otherUserId': FieldValue.increment(1),
        'unreadCount.$currentUserId': 0,
      });

      await batch.commit();
      return 'success';
    } catch (e) {
      print('Error sending message: $e');
      return e.toString();
    }
  }
  // -------------------- MESSAGE REQUESTS --------------------
  Future<String> sendMessageRequest({
    required String receiverId,
    required String receiverName,
    required String receiverEmail,
  }) async {
    try {
      final currentUser = _auth.currentUser!;
      final requestId = '${currentUserId}_$receiverId';

      final existingRequest = await _firestore.collection('messageRequests').doc(requestId).get();
      if (existingRequest.exists && existingRequest.data()?['status'] == 'pending') {
        return 'Request already sent';
      }

      final request = MessageRequestModel(
        id: requestId,
        senderId: currentUserId,
        receiverId: receiverId,
        senderName: currentUser.displayName ?? 'User',
        senderEmail: currentUser.email ?? '',
        status: 'pending',
        createdAt: DateTime.now(),
      );

      await _firestore.collection('messageRequests').doc(requestId).set(request.toMap());
      return 'success';
    } catch (e) {
      return e.toString();
    }
  }

  Stream<List<MessageRequestModel>> getPendingRequests() {
    if (currentUserId.isEmpty) return Stream.value([]);
    return _firestore
        .collection('messageRequests')
        .where('receiverId', isEqualTo: currentUserId)
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => MessageRequestModel.fromMap(doc.data())).toList());
  }

  Future<String> acceptMessageRequest(String requestId, String senderId) async {
    try {
      final batch = _firestore.batch();

      // Update request status
      batch.update(_firestore.collection('messageRequests').doc(requestId), {'status': 'accepted'});

      // Create friendship
      final friendshipId = _generateChatId(currentUserId, senderId);
      batch.set(_firestore.collection('friendships').doc(friendshipId), {
        'participants': [currentUserId, senderId],
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Create chat
      batch.set(_firestore.collection('chats').doc(friendshipId), {
        'chatId': friendshipId,
        'participants': [currentUserId, senderId],
        'lastMessage': '',
        'lastSenderId': '',
        'lastMessageTime': FieldValue.serverTimestamp(),
        'unreadCount': {currentUserId: 0, senderId: 0},
      });

      // System message
      final messageId = _firestore.collection('messages').doc().id;
      batch.set(_firestore.collection('messages').doc(messageId), {
        'messageId': messageId,
        'chatId': friendshipId,
        'senderId': 'system',
        'senderName': 'System',
        'message': 'Your request has been accepted. You can now start chatting!',
        'timestamp': FieldValue.serverTimestamp(),
        'type': 'system',
      });

      await batch.commit();
      return 'success';
    } catch (e) {
      return e.toString();
    }
  }

  Future<String> rejectMessageRequest(String requestId, {bool deleteRequest = true}) async {
    try {
      if (deleteRequest) {
        await _firestore.collection('messageRequests').doc(requestId).delete();
      } else {
        await _firestore.collection('messageRequests').doc(requestId).update({'status': 'rejected'});
      }
      return 'success';
    } catch (e) {
      return e.toString();
    }
  }

  // -------------------- CHATS --------------------
  Stream<List<ChatModel>> getUserChats() {
    if (currentUserId.isEmpty) return Stream.value([]);
    return _firestore
        .collection('chats')
        .where('participants', arrayContains: currentUserId)
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => ChatModel.fromMap(doc.data())).toList());
  }

  Stream<List<MessageModel>> getChatMessages(String chatId) {
    return _firestore
        .collection('messages')
        .where('chatId', isEqualTo: chatId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => MessageModel.fromMap(doc.data())).toList());
  }
    // Unfriend user
  Future<String> unfriendUser(String chatId, String friendId) async {
    try {
      final batch = _firestore.batch();

      // Delete friendship
      batch.delete(_firestore.collection('friendships').doc(chatId));

      // Delete chat
      batch.delete(_firestore.collection('chats').doc(chatId));

      // Delete all messages in the chat
      final messages = await _firestore
          .collection('messages')
          .where('chatId', isEqualTo: chatId)
          .get();

      for (final doc in messages.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
      return 'success';
    } catch (e) {
      return e.toString();
    }
  }

  // Check if users are friends
  Future<bool> areUsersFriends(String userId1, String userId2) async {
    final chatId = _generateChatId(userId1, userId2);
    final friendship = await _firestore
        .collection('friendships')
        .doc(chatId)
        .get();
    return friendship.exists;
  }

  // -------------------- UTILS --------------------
  String _generateChatId(String userId1, String userId2) {
    final ids = [userId1, userId2]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  // -------------------- TYPING INDICATOR --------------------
  // Future<void> setTypingStatus(String chatId, bool isTyping) async {
  //   if (currentUserId.isEmpty) return;

  //   try {
  //     await _firestore.collection('chats').doc(chatId).update({
  //       'typing.$currentUserId': isTyping,
  //       'typingTimestamp.$currentUserId': FieldValue.serverTimestamp(),
  //     });

  //     // Auto-remove typing status after 3 seconds of inactivity
  //     if (isTyping) {
  //       Future.delayed(const Duration(seconds: 3), () async {
  //         try {
  //           await _firestore.collection('chats').doc(chatId).update({
  //             'typing.$currentUserId': false,
  //           });
  //         } catch (e) {
  //           // Ignore errors for cleanup
  //         }
  //       });
  //     }
  //   } catch (e) {
  //     print('Error updating typing status: $e');
  //   }
  // }
  // REPLACE your setTypingStatus method in ChatService with this:

  Future<void> setTypingStatus(String chatId, bool isTyping) async {
    if (currentUserId.isEmpty) return;

    try {
      await _firestore.collection('chats').doc(chatId).update({
        'typing.$currentUserId': isTyping,
        'typingTimestamp.$currentUserId': FieldValue.serverTimestamp(),
      });

      // Only set cleanup timer when stopping typing (for safety)
      if (!isTyping) {
        Future.delayed(const Duration(seconds: 1), () async {
          try {
            await _firestore.collection('chats').doc(chatId).update({
              'typing.$currentUserId': false,
            });
          } catch (e) {
            // Ignore errors for cleanup
          }
        });
      }
    } catch (e) {
      print('Error updating typing status: $e');
    }
  }

  Stream<Map<String, bool>> getTypingStatus(String chatId) {
    return _firestore.collection('chats').doc(chatId).snapshots().map((doc) {
      if (!doc.exists) return <String, bool>{};

      final data = doc.data() as Map<String, dynamic>;
      final typing = data['typing'] as Map<String, dynamic>? ?? {};
      final typingTimestamp =
          data['typingTimestamp'] as Map<String, dynamic>? ?? {};

      final result = <String, bool>{};
      final now = DateTime.now();

      typing.forEach((userId, isTyping) {
        if (userId != currentUserId) {
          // Check if typing status is recent (within 5 seconds)
          final timestamp = typingTimestamp[userId];
          if (timestamp != null && isTyping == true) {
            final typingTime = (timestamp as Timestamp).toDate();
            final isRecent = now.difference(typingTime).inSeconds < 5;
            result[userId] = isRecent;
          } else {
            result[userId] = false;
          }
        }
      });

      return result;
    });
  }
// -------------------- IMAGE MESSAGES --------------------
Future<String> uploadImage(File imageFile, String chatId) async {
  try {
    final fileName = '${DateTime.now().millisecondsSinceEpoch}_${currentUserId}.jpg';
    final storageRef = FirebaseStorage.instance
        .ref()
        .child('chat_images')
        .child(chatId)
        .child(fileName);

    final uploadTask = storageRef.putFile(imageFile);
    final snapshot = await uploadTask.whenComplete(() {});
    final downloadUrl = await snapshot.ref.getDownloadURL();
    
    return downloadUrl;
  } catch (e) {
    print('Error uploading image: $e');
    return '';
  }
}

Future<String> sendImageMessage({
  required String chatId,
  required String imageUrl,
  String? caption,
}) async {
  try {
    final currentUser = _auth.currentUser!;
    final messageId = _firestore.collection('messages').doc().id;

    final batch = _firestore.batch();

    // Create image message
    batch.set(_firestore.collection('messages').doc(messageId), {
      'messageId': messageId,
      'senderId': currentUserId,
      'senderName': currentUser.displayName ?? 'User',
      'message': caption ?? '', // Caption text
      'imageUrl': imageUrl,
      'timestamp': FieldValue.serverTimestamp(),
      'readBy': {},
      'chatId': chatId,
      'type': 'image',
    });

    // Update chat with last message
    final chatDoc = await _firestore.collection('chats').doc(chatId).get();
    if (!chatDoc.exists) {
      return 'Chat not found';
    }
    
    final chatData = chatDoc.data()!;
    final participants = List<String>.from(chatData['participants']);
    final otherUserId = participants.firstWhere((id) => id != currentUserId);

    batch.update(_firestore.collection('chats').doc(chatId), {
      'lastMessage': caption?.isNotEmpty == true ? caption : '📷 Photo',
      'lastMessageTime': FieldValue.serverTimestamp(),
      'lastSenderId': currentUserId,
      'unreadCount.$otherUserId': FieldValue.increment(1),
      'unreadCount.$currentUserId': 0,
    });

    await batch.commit();
    return 'success';
  } catch (e) {
    print('Error sending image message: $e');
    return e.toString();
  }
}

Future<String> sendImageWithUpload({
  required String chatId,
  required File imageFile,
  String? caption,
}) async {
  // Upload image first
  final imageUrl = await uploadImage(imageFile, chatId);
  if (imageUrl.isEmpty) {
    return 'Failed to upload image';
  }

  // Send image message
  return await sendImageMessage(
    chatId: chatId,
    imageUrl: imageUrl,
    caption: caption,
  );
}
}
