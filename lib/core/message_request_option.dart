// // screens/message_requests_screen.dart
// // OPTIONAL ENHANCEMENTS - Your current screen works fine as-is!

// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../services/firebase_service.dart';
// import '../providers/notification_provider.dart';
// import 'chat_screen.dart';

// class MessageRequestsScreen extends ConsumerWidget {
//   const MessageRequestsScreen({super.key});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final requestsAsync = ref.watch(messageRequestsProvider);

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Message Requests'),
//         // OPTIONAL: Add counter in title
//         // title: requestsAsync.when(
//         //   data: (requests) => Text('Message Requests (${requests.length})'),
//         //   loading: () => const Text('Message Requests'),
//         //   error: (_, __) => const Text('Message Requests'),
//         // ),
//       ),
//       body: requestsAsync.when(
//         data: (requests) {
//           if (requests.isEmpty) {
//             return const Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(Icons.mail_outline, size: 64, color: Colors.grey),
//                   SizedBox(height: 16),
//                   Text(
//                     'No message requests',
//                     style: TextStyle(fontSize: 18, color: Colors.grey),
//                   ),
//                 ],
//               ),
//             );
//           }

//           return ListView.builder(
//             itemCount: requests.length,
//             itemBuilder: (context, index) {
//               final request = requests[index];
//               return Card(
//                 margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                 child: ListTile(
//                   leading: CircleAvatar(
//                     backgroundImage: request.senderPhoto != null
//                         ? NetworkImage(request.senderPhoto!)
//                         : null,
//                     child: request.senderPhoto == null
//                         ? Text(
//                             request.senderName.isNotEmpty
//                                 ? request.senderName[0].toUpperCase()
//                                 : 'U',
//                           )
//                         : null,
//                   ),
//                   title: Text(request.senderName),
//                   subtitle: Text(
//                     'Sent ${_formatTime(request.timestamp)}',
//                     style: const TextStyle(color: Colors.grey),
//                   ),
//                   trailing: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       // OPTIONAL: Add loading state
//                       IconButton(
//                         icon: const Icon(Icons.close, color: Colors.red),
//                         onPressed: () async {
//                           // OPTIONAL: Show confirmation dialog
//                           // final confirm = await _showConfirmDialog(
//                           //   context,
//                           //   'Reject Request',
//                           //   'Are you sure you want to reject this message request?'
//                           // );
//                           // if (!confirm) return;

//                           await FirebaseService.respondToMessageRequest(
//                             request.id,
//                             false,
//                           );

//                           // OPTIONAL: Show snackbar
//                           if (context.mounted) {
//                             ScaffoldMessenger.of(context).showSnackBar(
//                               const SnackBar(
//                                 content: Text('Message request rejected'),
//                                 backgroundColor: Colors.red,
//                               ),
//                             );
//                           }
//                         },
//                       ),
//                       IconButton(
//                         icon: const Icon(Icons.check, color: Colors.green),
//                         onPressed: () async {
//                           await FirebaseService.respondToMessageRequest(
//                             request.id,
//                             true,
//                           );

//                           // Create chat and navigate
//                           final chatId = await FirebaseService.createOrGetChat(
//                             request.senderId,
//                           );

//                           if (context.mounted) {
//                             // OPTIONAL: Show success snackbar before navigation
//                             ScaffoldMessenger.of(context).showSnackBar(
//                               const SnackBar(
//                                 content: Text(
//                                   'Request accepted! Starting chat...',
//                                 ),
//                                 backgroundColor: Colors.green,
//                               ),
//                             );

//                             // Small delay to show snackbar
//                             await Future.delayed(
//                               const Duration(milliseconds: 500),
//                             );

//                             Navigator.pushReplacement(
//                               context,
//                               MaterialPageRoute(
//                                 builder: (context) => ChatScreen(
//                                   chatId: chatId,
//                                   otherUserId: request.senderId,
//                                 ),
//                               ),
//                             );
//                           }
//                         },
//                       ),
//                     ],
//                   ),
//                 ),
//               );
//             },
//           );
//         },
//         loading: () => const Center(child: CircularProgressIndicator()),
//         error: (error, stackTrace) => Center(child: Text('Error: $error')),
//       ),
//     );
//   }

//   String _formatTime(DateTime timestamp) {
//     final now = DateTime.now();
//     final difference = now.difference(timestamp);

//     if (difference.inMinutes < 1) {
//       return 'just now';
//     } else if (difference.inMinutes < 60) {
//       return '${difference.inMinutes}m ago';
//     } else if (difference.inHours < 24) {
//       return '${difference.inHours}h ago';
//     } else if (difference.inDays < 7) {
//       return '${difference.inDays}d ago';
//     } else {
//       return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
//     }
//   }

//   // OPTIONAL: Confirmation dialog helper
//   Future<bool> _showConfirmDialog(
//     BuildContext context,
//     String title,
//     String content,
//   ) async {
//     return await showDialog<bool>(
//           context: context,
//           builder: (BuildContext context) {
//             return AlertDialog(
//               title: Text(title),
//               content: Text(content),
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.of(context).pop(false),
//                   child: const Text('Cancel'),
//                 ),
//                 TextButton(
//                   onPressed: () => Navigator.of(context).pop(true),
//                   child: const Text('Confirm'),
//                 ),
//               ],
//             );
//           },
//         ) ??
//         false;
//   }
// }

// // ALTERNATIVE: If you want to add swipe-to-dismiss functionality
// class MessageRequestsScreenWithSwipe extends ConsumerWidget {
//   const MessageRequestsScreenWithSwipe({super.key});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final requestsAsync = ref.watch(messageRequestsProvider);

//     return Scaffold(
//       appBar: AppBar(title: const Text('Message Requests')),
//       body: requestsAsync.when(
//         data: (requests) {
//           if (requests.isEmpty) {
//             return const Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(Icons.mail_outline, size: 64, color: Colors.grey),
//                   SizedBox(height: 16),
//                   Text(
//                     'No message requests',
//                     style: TextStyle(fontSize: 18, color: Colors.grey),
//                   ),
//                 ],
//               ),
//             );
//           }

//           return ListView.builder(
//             itemCount: requests.length,
//             itemBuilder: (context, index) {
//               final request = requests[index];

//               // OPTIONAL: Swipe-to-dismiss functionality
//               return Dismissible(
//                 key: Key(request.id),
//                 background: Container(
//                   color: Colors.green,
//                   alignment: Alignment.centerLeft,
//                   padding: const EdgeInsets.only(left: 20),
//                   child: const Icon(Icons.check, color: Colors.white, size: 32),
//                 ),
//                 secondaryBackground: Container(
//                   color: Colors.red,
//                   alignment: Alignment.centerRight,
//                   padding: const EdgeInsets.only(right: 20),
//                   child: const Icon(Icons.close, color: Colors.white, size: 32),
//                 ),
//                 confirmDismiss: (direction) async {
//                   if (direction == DismissDirection.startToEnd) {
//                     // Accept request
//                     await FirebaseService.respondToMessageRequest(
//                       request.id,
//                       true,
//                     );

//                     final chatId = await FirebaseService.createOrGetChat(
//                       request.senderId,
//                     );

//                     if (context.mounted) {
//                       Navigator.pushReplacement(
//                         context,
//                         MaterialPageRoute(
//                           builder: (context) => ChatScreen(
//                             chatId: chatId,
//                             otherUserId: request.senderId,
//                           ),
//                         ),
//                       );
//                     }
//                     return true;
//                   } else {
//                     // Reject request
//                     await FirebaseService.respondToMessageRequest(
//                       request.id,
//                       false,
//                     );
//                     return true;
//                   }
//                 },
//                 child: Card(
//                   margin: const EdgeInsets.symmetric(
//                     horizontal: 16,
//                     vertical: 8,
//                   ),
//                   child: ListTile(
//                     leading: CircleAvatar(
//                       backgroundImage: request.senderPhoto != null
//                           ? NetworkImage(request.senderPhoto!)
//                           : null,
//                       child: request.senderPhoto == null
//                           ? Text(
//                               request.senderName.isNotEmpty
//                                   ? request.senderName[0].toUpperCase()
//                                   : 'U',
//                             )
//                           : null,
//                     ),
//                     title: Text(request.senderName),
//                     subtitle: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           'Sent ${_formatTime(request.timestamp)}',
//                           style: const TextStyle(color: Colors.grey),
//                         ),
//                         const SizedBox(height: 4),
//                         const Text(
//                           'Swipe right to accept • Swipe left to reject',
//                           style: TextStyle(color: Colors.grey, fontSize: 12),
//                         ),
//                       ],
//                     ),
//                     trailing: Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         IconButton(
//                           icon: const Icon(Icons.close, color: Colors.red),
//                           onPressed: () async {
//                             await FirebaseService.respondToMessageRequest(
//                               request.id,
//                               false,
//                             );
//                           },
//                         ),
//                         IconButton(
//                           icon: const Icon(Icons.check, color: Colors.green),
//                           onPressed: () async {
//                             await FirebaseService.respondToMessageRequest(
//                               request.id,
//                               true,
//                             );

//                             final chatId =
//                                 await FirebaseService.createOrGetChat(
//                                   request.senderId,
//                                 );

//                             if (context.mounted) {
//                               Navigator.pushReplacement(
//                                 context,
//                                 MaterialPageRoute(
//                                   builder: (context) => ChatScreen(
//                                     chatId: chatId,
//                                     otherUserId: request.senderId,
//                                   ),
//                                 ),
//                               );
//                             }
//                           },
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               );
//             },
//           );
//         },
//         loading: () => const Center(child: CircularProgressIndicator()),
//         error: (error, stackTrace) => Center(child: Text('Error: $error')),
//       ),
//     );
//   }

//   String _formatTime(DateTime timestamp) {
//     final now = DateTime.now();
//     final difference = now.difference(timestamp);

//     if (difference.inMinutes < 1) {
//       return 'just now';
//     } else if (difference.inMinutes < 60) {
//       return '${difference.inMinutes}m ago';
//     } else if (difference.inHours < 24) {
//       return '${difference.inHours}h ago';
//     } else if (difference.inDays < 7) {
//       return '${difference.inDays}d ago';
//     } else {
//       return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
//     }
//   }
// }
