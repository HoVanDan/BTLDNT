import 'package:cloud_firestore/cloud_firestore.dart';

class MessageModel {
  final String messageId;
  final String senderId;
  final String senderName;
  final String message;
  final DateTime? timestamp; // ✅ Nullable now
  final String type;
  final Map<String, DateTime>? readBy;
  final String? imageUrl; // Add this field for image

  MessageModel({
    required this.messageId,
    required this.senderId,
    required this.senderName,
    required this.message,
    this.timestamp, // ✅ allow null
    this.type = 'text',
    this.readBy,
    this.imageUrl,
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
      imageUrl: map['imageUrl'],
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
      'imageUrl': imageUrl,
      'readBy': readBy?.map((k, v) => MapEntry(k, Timestamp.fromDate(v))),
    };
  }
}
