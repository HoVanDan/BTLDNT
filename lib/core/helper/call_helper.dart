// // ADD these helper methods to your _ChatScreenState:

// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';

// Color _getCallStatusColor(String? status) {
//   switch (status) {
//     case 'answered':
//     case 'ended':
//       return Colors.green;
//     case 'missed':
//     case 'rejected':
//       return Colors.red;
//     case 'calling':
//     default:
//       return Colors.orange;
//   }
// }

// String _getCallDisplayText(Map<String, dynamic> messageData) {
//   final callType = messageData['callType'] ?? 'audio';
//   final callStatus = messageData['callStatus'] ?? 'calling';
//   final callDuration = messageData['callDuration'] as int?;
//   final isMe = messageData['senderId'] == FirebaseAuth.instance.currentUser?.uid;
  
//   String prefix = isMe ? 'Outgoing' : 'Incoming';
//   String type = callType == 'video' ? 'video call' : 'voice call';
  
//   switch (callStatus) {
//     case 'answered':
//     case 'ended':
//       if (callDuration != null && callDuration > 0) {
//         return '$prefix $type - ${_formatCallDuration(callDuration)}';
//       }
//       return '$prefix $type - Connected';
//     case 'missed':
//       return '$prefix $type - Missed';
//     case 'rejected':
//       return '$prefix $type - Declined';
//     case 'calling':
//     default:
//       return '$prefix $type';
//   }
// }

// String _formatCallDuration(int seconds) {
//   final duration = Duration(seconds: seconds);
//   final minutes = duration.inMinutes;
//   final secs = duration.inSeconds % 60;
  
//   if (minutes > 0) {
//     return '${minutes}m ${secs}s';
//   }
//   return '${secs}s';
// }