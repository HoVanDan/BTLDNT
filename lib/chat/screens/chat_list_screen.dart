// For ChatListScreen - add this method
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_firebase_chat_app/auth/screen/user_login_screen.dart';
import 'package:flutter_firebase_chat_app/auth/service/google_auth_service.dart';
import 'package:flutter_firebase_chat_app/chat/model/model.dart';
import 'package:flutter_firebase_chat_app/chat/provider/provider.dart';
import 'package:flutter_firebase_chat_app/chat/screens/chat_screen.dart';
import 'package:flutter_firebase_chat_app/chat/screens/request_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ChatListScreen extends ConsumerStatefulWidget {
  const ChatListScreen({super.key});

  @override
  ConsumerState<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends ConsumerState<ChatListScreen> {
  @override
  void initState() {
    super.initState();
    // Refresh when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.invalidate(chatsProvider);
      ref.invalidate(requestsProvider);
    });
  }

  Future<void> _onRefresh() async {
    ref.invalidate(chatsProvider);
    ref.invalidate(requestsProvider);
    await Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Widget build(BuildContext context) {
    final chats = ref.watch(chatsProvider);
    final pendingRequests = ref.watch(requestsProvider);

    final requestCount = pendingRequests.when(
      data: (requests) => requests.length,
      loading: () => 0,
      error: (_, __) => 0,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chats'),
        actions: [
          if (requestCount > 0)
            IconButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const RequestsScreen()),
              ),
              icon: Stack(
                children: [
                  const Icon(Icons.notifications),
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '$requestCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          IconButton(
            onPressed: _onRefresh,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
          
          IconButton(
            onPressed: () {
            
              FirebaseServices().signOut();
              ref.invalidate(usersProvider);
              ref.invalidate(requestsProvider);
              ref.invalidate(chatsProvider);
              ref.invalidate(searchQueryProvider);
              ref.invalidate(filteredUsersProvider);

              if (context.mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const UserLoginScreen(),
                  ),
                );

              }
            },
            icon: Icon(Icons.exit_to_app),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: chats.when(
          data: (chatList) {
            if (chatList.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 200),
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 64,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'No chats yet',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Go to Users tab to send message requests',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }

            return ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: chatList.length,
              itemBuilder: (context, index) {
                final chat = chatList[index];
                return FutureBuilder<UserModel?>(
                  future: _getOtherUser(chat.participants),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const SizedBox();

                    final otherUser = snapshot.data!;
                    // final currentUserId =
                    //     FirebaseAuth.instance.currentUser?.uid;
                    final currentUserId =
                        FirebaseAuth.instance.currentUser?.uid;
                    if (currentUserId == null) return const SizedBox();
                    final unreadCount = chat.unreadCount[currentUserId] ?? 0;

                    final shouldShowUnread =
                        unreadCount > 0 && chat.lastSenderId != currentUserId;

                    return ListTile(
                      leading: CircleAvatar(
                        backgroundImage: otherUser.photoURL != null
                            ? NetworkImage(otherUser.photoURL!)
                            : null,
                        child: otherUser.photoURL == null
                            ? Text(
                                otherUser.name.isNotEmpty
                                    ? otherUser.name[0].toUpperCase()
                                    : 'U',
                              )
                            : null,
                      ),
                      title: Text(
                        otherUser.name,
                        style: TextStyle(
                          fontWeight: shouldShowUnread
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                      subtitle: Text(
                        chat.lastMessage,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: shouldShowUnread
                              ? Colors.black87
                              : Colors.grey,
                          fontWeight: shouldShowUnread
                              ? FontWeight.w500
                              : FontWeight.normal,
                        ),
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _formatTime(chat.lastMessageTime),
                            style: TextStyle(
                              fontSize: 12,
                              color: shouldShowUnread
                                  ? Colors.blue
                                  : Colors.grey,
                            ),
                          ),
                          if (shouldShowUnread)
                            Container(
                              margin: const EdgeInsets.only(top: 4),
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.blue,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '$unreadCount',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                        ],
                      ),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ChatScreen(
                            chatId: chat.chatId,
                            otherUser: otherUser,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => ListView(
            children: [
              SizedBox(height: 200),
              Center(
                child: Column(
                  children: [
                    Text('Error: $error'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _onRefresh,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<UserModel?> _getOtherUser(List<String> participants) async {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    if (currentUserId == null) return null;
    final otherUserId = participants.firstWhere((id) => id != currentUserId);

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(otherUserId)
          .get();

      return doc.exists ? UserModel.fromMap(doc.data()!) : null;
    } catch (e) {
      print('Error getting other user: $e');
      return null;
    }
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inDays > 0) {
      return '${difference.inDays}d';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m';
    } else {
      return 'now';
    }
  }
}
