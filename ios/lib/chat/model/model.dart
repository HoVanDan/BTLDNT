// chat_models.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String? photoURL;
  final bool isOnline;
  final DateTime? lastSeen;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.photoURL,
    required this.isOnline,
    this.lastSeen,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      photoURL: map['photoURL'],
      isOnline: map['isOnline'] ?? false,
      lastSeen: map['lastSeen']?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'photoURL': photoURL,
      'isOnline': isOnline,
      'lastSeen': lastSeen,
    };
  }
}

class MessageRequestModel {
  final String id;
  final String senderId;
  final String receiverId;
  final String senderName;
  final String senderEmail;
  final String status; // 'pending', 'accepted', 'rejected'
  final DateTime createdAt;

  MessageRequestModel({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.senderName,
    required this.senderEmail,
    required this.status,
    required this.createdAt,
  });

  factory MessageRequestModel.fromMap(Map<String, dynamic> map) {
    return MessageRequestModel(
      id: map['id'] ?? '',
      senderId: map['senderId'] ?? '',
      receiverId: map['receiverId'] ?? '',
      senderName: map['senderName'] ?? '',
      senderEmail: map['senderEmail'] ?? '',
      status: map['status'] ?? 'pending',
      createdAt: map['createdAt']?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'senderId': senderId,
      'receiverId': receiverId,
      'senderName': senderName,
      'senderEmail': senderEmail,
      'status': status,
      'createdAt': createdAt,
    };
  }
}

class ChatModel {
  final String chatId;
  final List<String> participants;
  final String lastMessage;
  final String lastSenderId;
  final DateTime lastMessageTime;
  final Map<String, int> unreadCount;

  ChatModel({
    required this.chatId,
    required this.participants,
    required this.lastMessage,
    required this.lastSenderId,
    required this.lastMessageTime,
    required this.unreadCount,
  });

  factory ChatModel.fromMap(Map<String, dynamic> map) {
    return ChatModel(
      chatId: map['chatId'] ?? '',
      participants: List<String>.from(map['participants'] ?? []),
      lastMessage: map['lastMessage'] ?? '',
      lastSenderId: map['lastSenderId'] ?? '',
      lastMessageTime: map['lastMessageTime']?.toDate() ?? DateTime.now(),
      unreadCount: Map<String, int>.from(map['unreadCount'] ?? {}),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'chatId': chatId,
      'participants': participants,
      'lastMessage': lastMessage,
      'lastSenderId': lastSenderId,
      'lastMessageTime': lastMessageTime,
      'unreadCount': unreadCount,
    };
  }
}

// class MessageModel {
//   final String messageId;
//   final String senderId;
//   final String senderName;
//   final String message;
//   final DateTime timestamp;
//   final String type; // 'text', 'system'

//   MessageModel({
//     required this.messageId,
//     required this.senderId,
//     required this.senderName,
//     required this.message,
//     required this.timestamp,
//     this.type = 'text',
//   });

//   factory MessageModel.fromMap(Map<String, dynamic> map) {
//     return MessageModel(
//       messageId: map['messageId'] ?? '',
//       senderId: map['senderId'] ?? '',
//       senderName: map['senderName'] ?? '',
//       message: map['message'] ?? '',
//       timestamp: map['timestamp']?.toDate() ?? DateTime.now(),
//       type: map['type'] ?? 'text',
//     );
//   }

//   Map<String, dynamic> toMap() {
//     return {
//       'messageId': messageId,
//       'senderId': senderId,
//       'senderName': senderName,
//       'message': message,
//       'timestamp': timestamp,
//       'type': type,
//     };
//   }
// }


class MessageModel {
  final String messageId;
  final String senderId;
  final String senderName;
  final String message;
  final DateTime? timestamp; // ✅ Nullable now
  final String type;
  final Map<String, DateTime>? readBy;

  MessageModel({
    required this.messageId,
    required this.senderId,
    required this.senderName,
    required this.message,
    this.timestamp, // ✅ allow null
    this.type = 'text',
    this.readBy,
  });

  /// Factory to safely build from Firestore map
  // factory MessageModel.fromMap(Map<String, dynamic> map) {
  //   // --- Parse timestamp safely ---
  //   DateTime? safeTimestamp;
  //   if (map['timestamp'] is Timestamp) {
  //     safeTimestamp = (map['timestamp'] as Timestamp).toDate();
  //   } else if (map['timestamp'] is DateTime) {
  //     safeTimestamp = map['timestamp'] as DateTime;
  //   } else {
  //     safeTimestamp = null; // ✅ leave null until Firestore fills it
  //   }

  //   // --- Parse readBy safely ---
  //   Map<String, DateTime>? safeReadBy;
  //   if (map['readBy'] != null && map['readBy'] is Map) {
  //     safeReadBy = {};
  //     (map['readBy'] as Map).forEach((key, value) {
  //       if (value is Timestamp) {
  //         safeReadBy![key] = value.toDate();
  //       } else if (value is DateTime) {
  //         safeReadBy![key] = value;
  //       }
  //     });
  //   }

  //   return MessageModel(
  //     messageId: map['messageId'] ?? '',
  //     senderId: map['senderId'] ?? '',
  //     senderName: map['senderName'] ?? '',
  //     message: map['message'] ?? '',
  //     timestamp: safeTimestamp,
  //     type: map['type'] ?? 'text',
  //     readBy: safeReadBy,
  //   );
  // }
  // In your MessageModel class, update the fromMap method:

  factory MessageModel.fromMap(Map<String, dynamic> map) {
    return MessageModel(
      messageId: map['messageId'] ?? '',
      senderId: map['senderId'] ?? '',
      senderName: map['senderName'] ?? '',
      message: map['message'] ?? '',
      timestamp: map['timestamp'] != null
          ? (map['timestamp'] is Timestamp
                ? (map['timestamp'] as Timestamp).toDate()
                : map['timestamp'] is DateTime
                ? map['timestamp'] as DateTime
                : DateTime.now()) // Fallback for null timestamps
          : DateTime.now(),
      readBy: Map<String, DateTime>.from(
        (map['readBy'] as Map<String, dynamic>?)?.map(
              (key, value) => MapEntry(
                key,
                value is Timestamp
                    ? value.toDate()
                    : value is DateTime
                    ? value
                    : DateTime.now(),
              ),
            ) ??
            {},
      ),
      type: map['type'] ?? 'user', // Add type field with default
    );
  }

  /// Convert back to Firestore map
  Map<String, dynamic> toMap() {
    return {
      'messageId': messageId,
      'senderId': senderId,
      'senderName': senderName,
      'message': message,
      // ✅ if timestamp is null, use FieldValue.serverTimestamp()
      'timestamp': timestamp != null
          ? Timestamp.fromDate(timestamp!)
          : FieldValue.serverTimestamp(),
      'type': type,
      'readBy': readBy?.map((k, v) => MapEntry(k, Timestamp.fromDate(v))),
    };
  }
}

