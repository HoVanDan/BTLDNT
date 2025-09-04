import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_firebase_chat_app/chat/model/message_model.dart';
import 'package:flutter_firebase_chat_app/chat/model/model.dart';
import 'package:flutter_firebase_chat_app/chat/provider/provider.dart';
import 'package:flutter_firebase_chat_app/chat/provider/user_status_provider.dart';
import 'package:flutter_firebase_chat_app/chat/widgets/dot_indicator.dart';
import 'package:flutter_firebase_chat_app/chat/widgets/image_full_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final String chatId;
  final UserModel otherUser;

  const ChatScreen({super.key, required this.chatId, required this.otherUser});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

// class _ChatScreenState extends ConsumerState<ChatScreen> {
//   final TextEditingController _messageController = TextEditingController();
//   final ScrollController _scrollController = ScrollController();
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance; // ADD THIS

//   @override
//   void initState() {
//     super.initState();
//     // FIXED: Mark messages as read when chat opens
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _markAsRead();
//     });
//   }

//   // NEW: Mark messages as read
//   Future<void> _markAsRead() async {
//     final chatService = ref.read(chatServiceProvider);
//     await chatService.markMessagesAsRead(widget.chatId);
//   }

//   @override
//   void dispose() {
//     _messageController.dispose();
//     _scrollController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final chatService = ref.read(chatServiceProvider);

//     return Scaffold(
//       appBar: AppBar(
//         title: Consumer(
//           builder: (context, ref, _) {
//             final statusAsync = ref.watch(
//               userStatusProvider(widget.otherUser.uid),
//             );

//             return statusAsync.when(
//               data: (isOnline) => Row(
//                 children: [
//                   CircleAvatar(
//                     radius: 16,
//                     backgroundImage: widget.otherUser.photoURL != null
//                         ? NetworkImage(widget.otherUser.photoURL!)
//                         : null,
//                     child: widget.otherUser.photoURL == null
//                         ? Text(
//                             widget.otherUser.name[0].toUpperCase(),
//                             style: const TextStyle(fontSize: 14),
//                           )
//                         : null,
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           widget.otherUser.name,
//                           style: const TextStyle(fontSize: 16),
//                         ),
//                         if (isOnline)
//                           const Text(
//                             'Online',
//                             style: TextStyle(fontSize: 12, color: Colors.green),
//                           ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//               loading: () => Text(widget.otherUser.name),
//               error: (_, __) => Text(widget.otherUser.name),
//             );
//           },
//         ),

//         actions: [
//           PopupMenuButton<String>(
//             onSelected: (value) async {
//               if (value == 'unfriend') {
//                 final result = await showDialog<bool>(
//                   context: context,
//                   builder: (context) => AlertDialog(
//                     title: const Text('Unfriend User'),
//                     content: Text(
//                       'Are you sure you want to unfriend ${widget.otherUser.name}?',
//                     ),
//                     actions: [
//                       TextButton(
//                         onPressed: () => Navigator.pop(context, false),
//                         child: const Text('Cancel'),
//                       ),
//                       TextButton(
//                         onPressed: () => Navigator.pop(context, true),
//                         child: const Text('Unfriend'),
//                       ),
//                     ],
//                   ),
//                 );

//                 if (result == true) {
//                   final unfriendResult = await chatService.unfriendUser(
//                     widget.chatId,
//                     widget.otherUser.uid,
//                   );

//                   if (unfriendResult == 'success') {
//                     Navigator.pop(context);
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       const SnackBar(content: Text('User unfriended')),
//                     );
//                   }
//                 }
//               }
//             },
//             itemBuilder: (context) => [
//               const PopupMenuItem(value: 'unfriend', child: Text('Unfriend')),
//             ],
//           ),
//         ],
//       ),
//       body: Column(
//         children: [
//           Expanded(
//             child: StreamBuilder<List<MessageModel>>(
//               stream: chatService.getChatMessages(widget.chatId),
//               builder: (context, snapshot) {
//                 if (snapshot.connectionState == ConnectionState.waiting) {
//                   return const Center(child: CircularProgressIndicator());
//                 }

//                 if (snapshot.hasError) {
//                   return Center(child: Text('Error: ${snapshot.error}'));
//                 }

//                 // ADD THIS: Mark as read when new messages arrive
//                 if (snapshot.hasData && snapshot.data!.isNotEmpty) {
//                   WidgetsBinding.instance.addPostFrameCallback((_) {
//                     _markAsRead();
//                   });
//                 }
//                 final messages = snapshot.data ?? [];

//                 if (messages.isEmpty) {
//                   return const Center(
//                     child: Text(
//                       'No messages yet. Start the conversation!',
//                       style: TextStyle(color: Colors.grey),
//                     ),
//                   );
//                 }

//                 return ListView.builder(
//                   controller: _scrollController,
//                   reverse: true,
//                   itemCount: messages.length,
//                   itemBuilder: (context, index) {
//                     final message = messages[index];
//                     final isMe =
//                         message.senderId ==
//                         FirebaseAuth.instance.currentUser!.uid;
//                     final isSystem = message.type == 'system';

//                     if (isSystem) {
//                       return Container(
//                         margin: const EdgeInsets.symmetric(
//                           vertical: 8,
//                           horizontal: 16,
//                         ),
//                         padding: const EdgeInsets.all(12),
//                         decoration: BoxDecoration(
//                           color: Colors.grey[200],
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: Text(
//                           message.message,
//                           textAlign: TextAlign.center,
//                           style: const TextStyle(
//                             fontStyle: FontStyle.italic,
//                             color: Colors.grey,
//                           ),
//                         ),
//                       );
//                     }

//                     return Container(
//                       margin: const EdgeInsets.symmetric(
//                         vertical: 4,
//                         horizontal: 8,
//                       ),
//                       child: Row(
//                         mainAxisAlignment: isMe
//                             ? MainAxisAlignment.end
//                             : MainAxisAlignment.start,
//                         children: [
//                           if (!isMe) ...[
//                             CircleAvatar(
//                               radius: 16,
//                               backgroundImage: widget.otherUser.photoURL != null
//                                   ? NetworkImage(widget.otherUser.photoURL!)
//                                   : null,
//                               child: widget.otherUser.photoURL == null
//                                   ? Text(
//                                       widget.otherUser.name[0].toUpperCase(),
//                                       style: const TextStyle(fontSize: 12),
//                                     )
//                                   : null,
//                             ),
//                             const SizedBox(width: 8),
//                           ],
//                           Flexible(
//                             child: Container(
//                               padding: const EdgeInsets.symmetric(
//                                 horizontal: 16,
//                                 vertical: 10,
//                               ),
//                               decoration: BoxDecoration(
//                                 color: isMe ? Colors.blue : Colors.grey[300],
//                                 borderRadius: BorderRadius.circular(20),
//                               ),
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Text(
//                                     message.message,
//                                     style: TextStyle(
//                                       color: isMe
//                                           ? Colors.white
//                                           : Colors.black87,
//                                     ),
//                                   ),
//                                   const SizedBox(height: 4),
//                                   Row(
//                                     mainAxisSize: MainAxisSize.min,
//                                     children: [
//                                       Text(
//                                         _formatMessageTime(message.timestamp),
//                                         style: TextStyle(
//                                           fontSize: 10,
//                                           color: isMe
//                                               ? Colors.white70
//                                               : Colors.grey,
//                                         ),
//                                       ),
//                                       if (isMe) ...[
//                                         const SizedBox(width: 4),
//                                         buildMessageStatusIcon(message),
//                                       ],
//                                     ],
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                           if (isMe) const SizedBox(width: 8),
//                         ],
//                       ),
//                     );
//                   },
//                 );
//               },
//             ),
//           ),
//           Container(
//             padding: const EdgeInsets.all(8),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.grey.withOpacity(0.2),
//                   spreadRadius: 1,
//                   blurRadius: 3,
//                   offset: const Offset(0, -1),
//                 ),
//               ],
//             ),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: TextField(
//                     controller: _messageController,
//                     decoration: InputDecoration(
//                       hintText: 'Type a message...',
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(25),
//                         borderSide: BorderSide.none,
//                       ),
//                       filled: true,
//                       fillColor: Colors.grey[100],
//                       contentPadding: const EdgeInsets.symmetric(
//                         horizontal: 20,
//                         vertical: 10,
//                       ),
//                     ),
//                     maxLines: null,
//                     onSubmitted: (value) => _sendMessage(),
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 FloatingActionButton(
//                   onPressed: _sendMessage,
//                   mini: true,
//                   child: const Icon(Icons.send),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _sendMessage() async {
//     final message = _messageController.text.trim();
//     if (message.isEmpty) return;

//     _messageController.clear();

//     final chatService = ref.read(chatServiceProvider);
//     final result = await chatService.sendMessage(
//       chatId: widget.chatId,
//       message: message,
//     );

//     if (result != 'success') {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Failed to send message: $result')),
//       );
//     }
//   }
//   String _formatMessageTime(DateTime? time) {
//     if (time == null) {
//       return "…"; // placeholder until Firestore fills it
//     }

//     final now = DateTime.now();
//     final today = DateTime(now.year, now.month, now.day);
//     final messageDate = DateTime(time.year, time.month, time.day);

//     if (messageDate == today) {
//       // Show only time (HH:mm) if today
//       return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
//     } else {
//       // Show DD/MM HH:mm if not today
//       return '${time.day}/${time.month} ${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
//     }
//   }

//   Widget buildMessageStatusIcon(MessageModel message) {
//     final currentUserId = FirebaseAuth.instance.currentUser?.uid;

//     if (message.senderId != currentUserId) {
//       return const SizedBox();
//     }
//     return StreamBuilder<DocumentSnapshot>(
//       stream: _firestore
//           .collection('users')
//           .doc(widget.otherUser.uid)
//           .snapshots(),
//       builder: (context, userSnapshot) {
//         bool isReceiverOnline = false;

//         if (userSnapshot.hasData && userSnapshot.data!.exists) {
//           final userData = userSnapshot.data!.data() as Map<String, dynamic>;
//           isReceiverOnline = userData['isOnline'] ?? false;
//         }
//         final isMessageRead =
//             message.readBy?.containsKey(widget.otherUser.uid) ?? false;

//         // FIXED LOGIC: Prioritize read status over online status
//         if (isMessageRead) {
//           // Case 3: Message is read - always show green (regardless of current online status)
//           return const Icon(Icons.done_all, size: 16, color: Colors.green);
//         } else if (isReceiverOnline) {
//           // Case 2: Receiver online but message not read - double black tick
//           return const Icon(Icons.done_all, size: 16, color: Colors.black54);
//         } else {
//           // Case 1: Receiver offline and message not read - single black tick
//           return const Icon(Icons.check, size: 16, color: Colors.black54);
//         }
//       },
//     );
//   }
// }

// In your ChatScreen class, replace the initState and build methods:

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool _hasMarkedAsRead = false; // Add this flag
  final ImagePicker _imagePicker = ImagePicker();
  bool _isUploadingImage = false;

  @override
  void initState() {
    super.initState();
    // Remove the immediate mark as read - let it happen when messages load
    // / Add focus listener
    _textFieldFocusNode.addListener(() {
      if (_textFieldFocusNode.hasFocus) {
        _handleTextFieldFocus();
      } else {
        _handleTextFieldUnfocus();
      }
    });
  }

  // Update this method to prevent excessive calls
  Future<void> _markAsRead() async {
    if (_hasMarkedAsRead) return; // Prevent multiple calls

    final chatService = ref.read(chatServiceProvider);
    await chatService.markMessagesAsRead(widget.chatId);
    _hasMarkedAsRead = true;

    // Reset flag after a delay to allow for new messages
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) _hasMarkedAsRead = false;
    });
  }
  // ADD THESE METHODS TO YOUR _ChatScreenState class:

  // Timer? _typingTimer;
  // bool _isCurrentlyTyping = false;

  // void _handleTextChange(String text) {
  //   if (text.trim().isNotEmpty) {
  //     _handleTypingStart();
  //   } else {
  //     _handleTypingStop();
  //   }
  // }

  // void _handleTypingStart() {
  //   if (!_isCurrentlyTyping) {
  //     _isCurrentlyTyping = true;
  //     ref.read(typingProvider(widget.chatId).notifier).setTyping(true);
  //   }

  //   // Reset the timer
  //   _typingTimer?.cancel();
  //   _typingTimer = Timer(const Duration(seconds: 2), () {
  //     _handleTypingStop();
  //   });
  // }

  // void _handleTypingStop() {
  //   if (_isCurrentlyTyping) {
  //     _isCurrentlyTyping = false;
  //     ref.read(typingProvider(widget.chatId).notifier).setTyping(false);
  //   }
  //   _typingTimer?.cancel();
  // }

  // // UPDATE your existing _sendMessage method to include typing stop:
  // Future<void> _sendMessage() async {
  //   final message = _messageController.text.trim();
  //   if (message.isEmpty) return;

  //   _messageController.clear();

  //   // Stop typing when message is sent
  //   _handleTypingStop();

  //   // Reset the flag to allow marking as read for responses
  //   _hasMarkedAsRead = false;

  //   final chatService = ref.read(chatServiceProvider);
  //   final result = await chatService.sendMessage(
  //     chatId: widget.chatId,
  //     message: message,
  //   );

  //   if (result != 'success') {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text('Failed to send message: $result')),
  //     );
  //   }

  //   // Auto scroll to bottom after sending
  //   WidgetsBinding.instance.addPostFrameCallback((_) {
  //     if (_scrollController.hasClients) {
  //       _scrollController.animateTo(
  //         0.0,
  //         duration: const Duration(milliseconds: 300),
  //         curve: Curves.easeOut,
  //       );
  //     }
  //   });
  // }

  // // UPDATE your dispose method to include timer cleanup:
  // @override
  // void dispose() {
  //   _messageController.dispose();
  //   _scrollController.dispose();
  //   _typingTimer?.cancel();
  //   // Stop typing when leaving chat
  //   if (_isCurrentlyTyping) {
  //     ref.read(typingProvider(widget.chatId).notifier).setTyping(false);
  //   }
  //   super.dispose();
  // }
  // REPLACE your typing handler methods in _ChatScreenState with these:

  Timer? _typingTimer;
  bool _isCurrentlyTyping = false;
  bool _isTextFieldFocused = false;

  void _handleTextChange(String text) {
    // Only start typing if text field is focused and has content
    if (_isTextFieldFocused && text.trim().isNotEmpty) {
      _handleTypingStart();
    } else if (text.trim().isEmpty) {
      _handleTypingStop();
    }
  }

  void _handleTypingStart() {
    if (!_isCurrentlyTyping) {
      _isCurrentlyTyping = true;
      ref.read(typingProvider(widget.chatId).notifier).setTyping(true);
    }

    // Cancel any existing timer - DON'T set a new one
    _typingTimer?.cancel();
  }

  void _handleTypingStop() {
    if (_isCurrentlyTyping) {
      _isCurrentlyTyping = false;
      ref.read(typingProvider(widget.chatId).notifier).setTyping(false);
    }
    _typingTimer?.cancel();
  }

  void _handleTextFieldFocus() {
    _isTextFieldFocused = true;
    // Start typing indicator if there's already text
    if (_messageController.text.trim().isNotEmpty) {
      _handleTypingStart();
    }
  }

  void _handleTextFieldUnfocus() {
    _isTextFieldFocused = false;
    _handleTypingStop();
  }

  // UPDATE your existing _sendMessage method:
  Future<void> _sendMessage() async {
    final message = _messageController.text.trim();
    if (message.isEmpty) return;

    _messageController.clear();

    // Stop typing when message is sent
    _handleTypingStop();

    // Reset the flag to allow marking as read for responses
    _hasMarkedAsRead = false;

    final chatService = ref.read(chatServiceProvider);
    final result = await chatService.sendMessage(
      chatId: widget.chatId,
      message: message,
    );

    if (result != 'success') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to send message: $result')),
      );
    }

    // Auto scroll to bottom after sending
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0.0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // UPDATE your dispose method to include focus node disposal:
  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _textFieldFocusNode.dispose(); // Add this
    _typingTimer?.cancel();
    // Stop typing when leaving chat
    if (_isCurrentlyTyping) {
      ref.read(typingProvider(widget.chatId).notifier).setTyping(false);
    }
    super.dispose();
  }

  final FocusNode _textFieldFocusNode =
      FocusNode(); // Add this as a class variable
  @override
  Widget build(BuildContext context) {
    final chatService = ref.read(chatServiceProvider);

    return Scaffold(
      appBar: AppBar(
        // ... your existing AppBar code remains the same
        title: Consumer(
          builder: (context, ref, _) {
            final statusAsync = ref.watch(
              userStatusProvider(widget.otherUser.uid),
            );
            final typingStatus = ref.watch(typingProvider(widget.chatId));
            final isOtherUserTyping =
                typingStatus[widget.otherUser.uid] ?? false;

            return statusAsync.when(
              data: (isOnline) => Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundImage: widget.otherUser.photoURL != null
                        ? NetworkImage(widget.otherUser.photoURL!)
                        : null,
                    child: widget.otherUser.photoURL == null
                        ? Text(
                            widget.otherUser.name[0].toUpperCase(),
                            style: const TextStyle(fontSize: 14),
                          )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.otherUser.name,
                          style: const TextStyle(fontSize: 16),
                        ),
                        // TYPING INDICATOR LOGIC
                        if (isOtherUserTyping)
                          Row(
                            children: [
                              Text(
                                'typing',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.blue[600],
                                ),
                              ),
                              SizedBox(width: 4),
                              ThreeDots(),
                              // SizedBox(
                              //   width: 12,
                              //   height: 12,
                              //   child: CircularProgressIndicator(
                              //     strokeWidth: 1.5,
                              //     color: Colors.blue[600],
                              //   ),
                              // ),
                            ],
                          )
                        else if (isOnline)
                          const Text(
                            'Online',
                            style: TextStyle(fontSize: 12, color: Colors.green),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              loading: () => Text(widget.otherUser.name),
              error: (_, __) => Text(widget.otherUser.name),
            );
          },
        ),
        // title: Consumer(
        //   builder: (context, ref, _) {
        //     final statusAsync = ref.watch(
        //       userStatusProvider(widget.otherUser.uid),
        //     );

        //     return statusAsync.when(
        //       data: (isOnline) => Row(
        //         children: [
        //           CircleAvatar(
        //             radius: 16,
        //             backgroundImage: widget.otherUser.photoURL != null
        //                 ? NetworkImage(widget.otherUser.photoURL!)
        //                 : null,
        //             child: widget.otherUser.photoURL == null
        //                 ? Text(
        //                     widget.otherUser.name[0].toUpperCase(),
        //                     style: const TextStyle(fontSize: 14),
        //                   )
        //                 : null,
        //           ),
        //           const SizedBox(width: 12),
        //           Expanded(
        //             child: Column(
        //               crossAxisAlignment: CrossAxisAlignment.start,
        //               children: [
        //                 Text(
        //                   widget.otherUser.name,
        //                   style: const TextStyle(fontSize: 16),
        //                 ),
        //                 if (isOnline)
        //                   const Text(
        //                     'Online',
        //                     style: TextStyle(fontSize: 12, color: Colors.green),
        //                   ),
        //               ],
        //             ),
        //           ),
        //         ],
        //       ),
        //       loading: () => Text(widget.otherUser.name),
        //       error: (_, __) => Text(widget.otherUser.name),
        //     );
        //   },
        // ),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'unfriend') {
                final result = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Unfriend User'),
                    content: Text(
                      'Are you sure you want to unfriend ${widget.otherUser.name}?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Unfriend'),
                      ),
                    ],
                  ),
                );

                if (result == true) {
                  final unfriendResult = await chatService.unfriendUser(
                    widget.chatId,
                    widget.otherUser.uid,
                  );

                  if (unfriendResult == 'success') {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('User unfriended')),
                    );
                  }
                }
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'unfriend', child: Text('Unfriend')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<MessageModel>>(
              stream: chatService.getChatMessages(widget.chatId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                final messages = snapshot.data ?? [];

                // FIXED: Only mark as read once when messages first load and when new unread messages arrive
                if (snapshot.hasData &&
                    messages.isNotEmpty &&
                    !_hasMarkedAsRead) {
                  final hasUnreadMessages = messages.any(
                    (msg) =>
                        msg.senderId !=
                            FirebaseAuth.instance.currentUser!.uid &&
                        !(msg.readBy?.containsKey(
                              FirebaseAuth.instance.currentUser!.uid,
                            ) ??
                            false),
                  );

                  if (hasUnreadMessages) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      _markAsRead();
                    });
                  }
                }

                if (messages.isEmpty) {
                  return const Center(
                    child: Text(
                      'No messages yet. Start the conversation!',
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }

                return ListView.builder(
                  controller: _scrollController,
                  reverse: true,
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    final isMe =
                        message.senderId ==
                        FirebaseAuth.instance.currentUser!.uid;
                    final isSystem = message.type == 'system';

                    if (isSystem) {
                      return Container(
                        margin: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 16,
                        ),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          message.message,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontStyle: FontStyle.italic,
                            color: Colors.grey,
                          ),
                        ),
                      );
                    }

                    return
                    // Container(
                    //   margin: const EdgeInsets.symmetric(
                    //     vertical: 4,
                    //     horizontal: 8,
                    //   ),
                    //   child: Row(
                    //     mainAxisAlignment: isMe
                    //         ? MainAxisAlignment.end
                    //         : MainAxisAlignment.start,
                    //     children: [
                    //       if (!isMe) ...[
                    //         CircleAvatar(
                    //           radius: 16,
                    //           backgroundImage: widget.otherUser.photoURL != null
                    //               ? NetworkImage(widget.otherUser.photoURL!)
                    //               : null,
                    //           child: widget.otherUser.photoURL == null
                    //               ? Text(
                    //                   widget.otherUser.name[0].toUpperCase(),
                    //                   style: const TextStyle(fontSize: 12),
                    //                 )
                    //               : null,
                    //         ),
                    //         const SizedBox(width: 8),
                    //       ],
                    //       Flexible(
                    //         child: Container(
                    //           padding: const EdgeInsets.symmetric(
                    //             horizontal: 16,
                    //             vertical: 10,
                    //           ),
                    //           decoration: BoxDecoration(
                    //             color: isMe ? Colors.blue : Colors.grey[300],
                    //             borderRadius: BorderRadius.circular(20),
                    //           ),
                    //           child: Column(
                    //             crossAxisAlignment: CrossAxisAlignment.start,
                    //             children: [
                    //               Text(
                    //                 message.message,
                    //                 style: TextStyle(
                    //                   color: isMe
                    //                       ? Colors.white
                    //                       : Colors.black87,
                    //                 ),
                    //               ),
                    //               const SizedBox(height: 4),
                    //               Row(
                    //                 mainAxisSize: MainAxisSize.min,
                    //                 children: [
                    //                   Text(
                    //                     _formatMessageTime(message.timestamp),
                    //                     style: TextStyle(
                    //                       fontSize: 10,
                    //                       color: isMe
                    //                           ? Colors.white70
                    //                           : Colors.grey,
                    //                     ),
                    //                   ),
                    //                   if (isMe) ...[
                    //                     const SizedBox(width: 4),
                    //                     buildMessageStatusIcon(message),
                    //                   ],
                    //                 ],
                    //               ),
                    //             ],
                    //           ),
                    //         ),
                    //       ),
                    //       if (isMe) const SizedBox(width: 8),
                    //     ],
                    //   ),
                    // );
                    // REPLACE the message bubble Container in your ListView.builder itemBuilder with this:
                    Container(
                      margin: const EdgeInsets.symmetric(
                        vertical: 4,
                        horizontal: 8,
                      ),
                      child: Row(
                        mainAxisAlignment: isMe
                            ? MainAxisAlignment.end
                            : MainAxisAlignment.start,
                        children: [
                          if (!isMe) ...[
                            CircleAvatar(
                              radius: 16,
                              backgroundImage: widget.otherUser.photoURL != null
                                  ? NetworkImage(widget.otherUser.photoURL!)
                                  : null,
                              child: widget.otherUser.photoURL == null
                                  ? Text(
                                      widget.otherUser.name[0].toUpperCase(),
                                      style: const TextStyle(fontSize: 12),
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 8),
                          ],
                          Flexible(
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: message.type == 'image' ? 8 : 10,
                                vertical: message.type == 'image' ? 4 : 10,
                              ),
                              decoration: BoxDecoration(
                                color: isMe ? Colors.blue : Colors.grey[300],
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Image display
                                  if (message.type == 'image' &&
                                      message.imageUrl != null) ...[
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(16),
                                      child: GestureDetector(
                                        onTap: () => showFullScreenImage(
                                          message.imageUrl!,context
                                        ),
                                        child: Container(
                                          constraints: const BoxConstraints(
                                            maxWidth: 250,
                                            maxHeight: 300,
                                          ),
                                          child: Image.network(
                                            message.imageUrl!,
                                            fit: BoxFit.cover,
                                            loadingBuilder: (context, child, loadingProgress) {
                                              if (loadingProgress == null)
                                                return child;
                                              return Container(
                                                height: 200,
                                                child: Center(
                                                  child: CircularProgressIndicator(
                                                    value:
                                                        loadingProgress
                                                                .expectedTotalBytes !=
                                                            null
                                                        ? loadingProgress
                                                                  .cumulativeBytesLoaded /
                                                              loadingProgress
                                                                  .expectedTotalBytes!
                                                        : null,
                                                  ),
                                                ),
                                              );
                                            },
                                            errorBuilder:
                                                (context, error, stackTrace) {
                                                  return Container(
                                                    height: 200,
                                                    color: Colors.grey[300],
                                                    child: const Icon(
                                                      Icons.broken_image,
                                                      size: 50,
                                                      color: Colors.grey,
                                                    ),
                                                  );
                                                },
                                          ),
                                        ),
                                      ),
                                    ),
                                    if (message.message.isNotEmpty)
                                      const SizedBox(height: 8),
                                  ],

                                  // Text message (for regular messages or image captions)
                                  if (message.message.isNotEmpty)
                                    Text(
                                      message.message,
                                      style: TextStyle(
                                        color: isMe
                                            ? Colors.white
                                            : Colors.black87,
                                      ),
                                    ),

                                  const SizedBox(height: 4),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        _formatMessageTime(message.timestamp),
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: isMe
                                              ? Colors.white70
                                              : Colors.grey,
                                        ),
                                      ),
                                      if (isMe) ...[
                                        const SizedBox(width: 4),
                                        buildMessageStatusIcon(message),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (isMe) const SizedBox(width: 8),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
          // Message input area remains the same
          // Container(
          //   padding: const EdgeInsets.all(8),
          //   decoration: BoxDecoration(
          //     color: Colors.white,
          //     boxShadow: [
          //       BoxShadow(
          //         color: Colors.grey.withOpacity(0.2),
          //         spreadRadius: 1,
          //         blurRadius: 3,
          //         offset: const Offset(0, -1),
          //       ),
          //     ],
          //   ),
          //   child: Row(
          //     children: [
          //       Expanded(
          //         child: TextField(
          //           controller: _messageController,
          //           focusNode: _textFieldFocusNode,
          //           decoration: InputDecoration(
          //             hintText: 'Type a message...',
          //             border: OutlineInputBorder(
          //               borderRadius: BorderRadius.circular(25),
          //               borderSide: BorderSide.none,
          //             ),
          //             filled: true,
          //             fillColor: Colors.grey[100],
          //             contentPadding: const EdgeInsets.symmetric(
          //               horizontal: 20,
          //               vertical: 10,
          //             ),
          //           ),

          //           maxLines: null,
          //           onSubmitted: (value) => _sendMessage(),
          //           onChanged: _handleTextChange,
          //           onTap: _handleTextFieldFocus,
          //           // maxLines: null,
          //           // onSubmitted: (value) => _sendMessage(),
          //           // ADD THESE TYPING HANDLERS
          //           // onChanged: _handleTextChange,
          //           // onTap: () => _handleTypingStart(),
          //         ),
          //         // TextField(
          //         //   controller: _messageController,
          //         //   decoration: InputDecoration(
          //         //     hintText: 'Type a message...',
          //         //     border: OutlineInputBorder(
          //         //       borderRadius: BorderRadius.circular(25),
          //         //       borderSide: BorderSide.none,
          //         //     ),
          //         //     filled: true,
          //         //     fillColor: Colors.grey[100],
          //         //     contentPadding: const EdgeInsets.symmetric(
          //         //       horizontal: 20,
          //         //       vertical: 10,
          //         //     ),
          //         //   ),
          //         //   maxLines: null,
          //         //   onSubmitted: (value) => _sendMessage(),
          //         // ),
          //       ),
          //       const SizedBox(width: 8),
          //       FloatingActionButton(
          //         onPressed: _sendMessage,
          //         mini: true,
          //         child: const Icon(Icons.send),
          //       ),
          //     ],
          //   ),
          // ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  spreadRadius: 1,
                  blurRadius: 3,
                  offset: const Offset(0, -1),
                ),
              ],
            ),
            child: Row(
              children: [
                // Image picker button
                IconButton(
                  onPressed: _isUploadingImage
                      ? null
                      : () => _showImageOptions(),
                  icon: Icon(
                    Icons.image,
                    color: _isUploadingImage ? Colors.grey : Colors.blue,
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    focusNode: _textFieldFocusNode,
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                    ),
                    maxLines: null,
                    onSubmitted: (value) => _sendMessage(),
                    onChanged: _handleTextChange,
                    onTap: _handleTextFieldFocus,
                  ),
                ),
                const SizedBox(width: 8),
                FloatingActionButton(
                  onPressed: _isUploadingImage ? null : _sendMessage,
                  mini: true,
                  backgroundColor: _isUploadingImage ? Colors.grey : null,
                  child: _isUploadingImage
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Update the _sendMessage method
  // Future<void> _sendMessage() async {
  //   final message = _messageController.text.trim();
  //   if (message.isEmpty) return;

  //   _messageController.clear();

  //   // Reset the flag to allow marking as read for responses
  //   _hasMarkedAsRead = false;

  //   final chatService = ref.read(chatServiceProvider);
  //   final result = await chatService.sendMessage(
  //     chatId: widget.chatId,
  //     message: message,
  //   );

  //   if (result != 'success') {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text('Failed to send message: $result')),
  //     );
  //   }

  //   // Auto scroll to bottom after sending
  //   WidgetsBinding.instance.addPostFrameCallback((_) {
  //     if (_scrollController.hasClients) {
  //       _scrollController.animateTo(
  //         0.0,
  //         duration: const Duration(milliseconds: 300),
  //         curve: Curves.easeOut,
  //       );
  //     }
  //   });
  // }

  // Keep your existing helper methods
  String _formatMessageTime(DateTime? time) {
    if (time == null) {
      return "…"; // placeholder until Firestore fills it
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDate = DateTime(time.year, time.month, time.day);

    if (messageDate == today) {
      // Show only time (HH:mm) if today
      return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    } else {
      // Show DD/MM HH:mm if not today
      return '${time.day}/${time.month} ${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    }
  }

  Widget buildMessageStatusIcon(MessageModel message) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;

    if (message.senderId != currentUserId) {
      return const SizedBox();
    }

    return StreamBuilder<DocumentSnapshot>(
      stream: _firestore
          .collection('users')
          .doc(widget.otherUser.uid)
          .snapshots(),
      builder: (context, userSnapshot) {
        bool isReceiverOnline = false;

        if (userSnapshot.hasData && userSnapshot.data!.exists) {
          final userData = userSnapshot.data!.data() as Map<String, dynamic>;
          isReceiverOnline = userData['isOnline'] ?? false;
        }

        final isMessageRead =
            message.readBy?.containsKey(widget.otherUser.uid) ?? false;

        if (isMessageRead) {
          return const Icon(Icons.done_all, size: 16, color: Colors.green);
        } else if (isReceiverOnline) {
          return const Icon(Icons.done_all, size: 16, color: Colors.black54);
        } else {
          return const Icon(Icons.check, size: 16, color: Colors.black54);
        }
      },
    );
  }
  // these methods is for image picker :

  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take Photo'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.cancel),
              title: const Text('Cancel'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        final File imageFile = File(pickedFile.path);
        await _showImagePreview(imageFile);
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error picking image: $e')));
    }
  }

  Future<void> _showImagePreview(File imageFile) async {
    final TextEditingController captionController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        contentPadding: const EdgeInsets.all(16),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              constraints: const BoxConstraints(maxHeight: 300),
              child: Image.file(imageFile, fit: BoxFit.contain),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: captionController,
              decoration: const InputDecoration(
                hintText: 'Add a caption (optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Send'),
          ),
        ],
      ),
    );

    if (result == true) {
      await _sendImageMessage(imageFile, captionController.text.trim());
    }
  }

  Future<void> _sendImageMessage(File imageFile, String caption) async {
    setState(() {
      _isUploadingImage = true;
    });

    try {
      final chatService = ref.read(chatServiceProvider);
      final result = await chatService.sendImageWithUpload(
        chatId: widget.chatId,
        imageFile: imageFile,
        caption: caption.isEmpty ? null : caption,
      );

      if (result == 'success') {
        // Auto scroll to bottom after sending
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollController.hasClients) {
            _scrollController.animateTo(
              0.0,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send image: $result')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error sending image: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isUploadingImage = false;
        });
      }
    }
  }
}
