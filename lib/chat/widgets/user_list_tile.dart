// Updated UserListTile with safe context handling
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_firebase_chat_app/chat/model/model.dart';
import 'package:flutter_firebase_chat_app/chat/provider/provider.dart';
import 'package:flutter_firebase_chat_app/chat/provider/user_status_provider.dart';
import 'package:flutter_firebase_chat_app/chat/screens/chat_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class UserListTile extends ConsumerStatefulWidget {
  final UserModel user;

  const UserListTile({super.key, required this.user});

  @override
  ConsumerState<UserListTile> createState() => _UserListTileState();
}

class _UserListTileState extends ConsumerState<UserListTile> {
  bool _isLoading = false;
  String? _requestStatus;
  bool _areFriends = false;
  bool _isRequestSender = false;
  String? _pendingRequestId;

  @override
  void initState() {
    super.initState();
    _checkRelationship();
  }

  // SAFE: Check if widget is still mounted before showing snackbars
  void _showSnackBar(String message) {
    if (mounted && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _checkRelationship() async {
    if (!mounted) return;

    final chatService = ref.read(chatServiceProvider);
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;

    // Check if they are friends
    final friends = await chatService.areUsersFriends(
      currentUserId,
      widget.user.uid,
    );

    if (!mounted) return; // Check again after async operation

    if (friends) {
      setState(() {
        _areFriends = true;
        _requestStatus = null;
        _isRequestSender = false;
        _pendingRequestId = null;
      });
      return;
    }

    // Check for pending requests in both directions
    final sentRequestId = '${currentUserId}_${widget.user.uid}';
    final receivedRequestId = '${widget.user.uid}_$currentUserId';

    // Check if current user sent a request
    final sentRequestDoc = await FirebaseFirestore.instance
        .collection('messageRequests')
        .doc(sentRequestId)
        .get();

    // Check if current user received a request
    final receivedRequestDoc = await FirebaseFirestore.instance
        .collection('messageRequests')
        .doc(receivedRequestId)
        .get();

    if (!mounted) return; // Check again after async operations

    String? finalStatus;
    bool isSender = false;
    String? requestId;

    if (sentRequestDoc.exists) {
      final sentData = sentRequestDoc.data()!;
      final sentStatus = sentData['status'];

      if (sentStatus == 'pending') {
        finalStatus = 'pending';
        isSender = true;
        requestId = sentRequestId;
      }
    }

    if (receivedRequestDoc.exists && finalStatus == null) {
      final receivedData = receivedRequestDoc.data()!;
      final receivedStatus = receivedData['status'];

      if (receivedStatus == 'pending') {
        finalStatus = 'pending';
        isSender = false;
        requestId = receivedRequestId;
      }
    }

    if (mounted) {
      setState(() {
        _areFriends = false;
        _requestStatus = finalStatus;
        _isRequestSender = isSender;
        _pendingRequestId = requestId;
      });
    }
  }

  Future<void> _sendRequest() async {
    if (!mounted) return;

    setState(() => _isLoading = true);

    final chatService = ref.read(chatServiceProvider);
    final result = await chatService.sendMessageRequest(
      receiverId: widget.user.uid,
      receiverName: widget.user.name,
      receiverEmail: widget.user.email,
    );

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (result == 'success') {
      setState(() {
        _requestStatus = 'pending';
        _isRequestSender = true;
        _pendingRequestId =
            '${FirebaseAuth.instance.currentUser!.uid}_${widget.user.uid}';
      });
      _showSnackBar('Request sent successfully!');
    } else {
      _showSnackBar(result);
    }
  }

  Future<void> _acceptRequest() async {
    if (_pendingRequestId == null || !mounted) return;

    setState(() => _isLoading = true);

    final chatService = ref.read(chatServiceProvider);
    final result = await chatService.acceptMessageRequest(
      _pendingRequestId!,
      widget.user.uid,
    );

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (result == 'success') {
      setState(() {
        _areFriends = true;
        _requestStatus = null;
        _isRequestSender = false;
        _pendingRequestId = null;
      });
      _showSnackBar('Request accepted!');

      // IMPORTANT: Refresh providers to update UI immediately
      ref.invalidate(chatsProvider);
      ref.invalidate(requestsProvider);
    } else {
      _showSnackBar('Failed to accept request: $result');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundImage: widget.user.photoURL != null
            ? NetworkImage(widget.user.photoURL!)
            : null,
        child: widget.user.photoURL == null
            ? Text(
                widget.user.name.isNotEmpty
                    ? widget.user.name[0].toUpperCase()
                    : 'U',
              )
            : null,
      ),
      title: Text(widget.user.name),
      subtitle: Consumer(
        builder: (context, ref, _) {
          final statusAsync = ref.watch(userStatusProvider(widget.user.uid));

          return statusAsync.when(
            data: (isOnline) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.user.email),
                Text(
                  isOnline ? 'Online' : 'Offline',
                  style: TextStyle(
                    color: isOnline ? Colors.green : Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            loading: () => Text(widget.user.email),
            error: (_, __) => Text(widget.user.email),
          );
        },
      ),

      //  Column(
      //   crossAxisAlignment: CrossAxisAlignment.start,
      //   children: [
      //     Text(widget.user.email),

      //     if (widget.user.isOnline)
      //       const Text(
      //         'Online',
      //         style: TextStyle(color: Colors.green, fontSize: 12),
      //       ),
      //   ],
      // ),
      trailing: _buildTrailingWidget(),
    );
  }

  Widget _buildTrailingWidget() {
    if (_isLoading) {
      return const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }

    if (_areFriends) {
      return ElevatedButton(
        onPressed: () => _navigateToChat(),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
        ),
        child: const Text('Chat'),
      );
    }

    if (_requestStatus == 'pending') {
      if (_isRequestSender) {
        return ElevatedButton(
          onPressed: null,
          style: ElevatedButton.styleFrom(backgroundColor: Colors.grey),
          child: const Text('Pending'),
        );
      } else {
        return ElevatedButton(
          onPressed: _acceptRequest,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
          ),
          child: const Text('Accept'),
        );
      }
    }

    return ElevatedButton(
      onPressed: _sendRequest,
      child: const Text('Send Request'),
    );
  }

  Future<void> _navigateToChat() async {
    if (!mounted) return;

    // final chatService = ref.read(chatServiceProvider);
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;
    final chatId = _generateChatId(currentUserId, widget.user.uid);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ChatScreen(chatId: chatId, otherUser: widget.user),
      ),
    );
  }

  String _generateChatId(String userId1, String userId2) {
    final ids = [userId1, userId2];
    ids.sort();
    return '${ids[0]}_${ids[1]}';
  }
}
