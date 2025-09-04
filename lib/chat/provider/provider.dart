// / =================== PROVIDERS ===================
// import 'dart:async';
// import 'package:chat_app_flutter/chat/model/model.dart';
// import 'package:chat_app_flutter/chat/services/service.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// class UsersNotifier extends StateNotifier<AsyncValue<List<UserModel>>> {
//   final ChatService _chatService;
//   StreamSubscription<List<UserModel>>? _subscription;
//   Timer? _retryTimer;

//   UsersNotifier(this._chatService) : super(const AsyncValue.loading()) {
//     _loadUsers();
//   }

//   void _loadUsers() {
//     // Cancel existing subscription
//     _subscription?.cancel();
//     _retryTimer?.cancel();

//     // Check if user is authenticated
//     if (FirebaseAuth.instance.currentUser == null) {
//       state = const AsyncValue.data([]);
//       return;
//     }

//     try {
//       _subscription = _chatService.getAllUsers().listen(
//         (users) {
//           if (mounted) {
//             state = AsyncValue.data(users);
//           }
//         },
//         onError: (error) {
//           print('UsersNotifier error: $error');
//           if (mounted) {
//             state = AsyncValue.error(error, StackTrace.current);
//             // Retry after 3 seconds
//             _retryTimer = Timer(const Duration(seconds: 3), () {
//               if (mounted) _loadUsers();
//             });
//           }
//         },
//       );
//     } catch (e) {
//       if (mounted) {
//         state = AsyncValue.error(e, StackTrace.current);
//       }
//     }
//   }

//   void refresh() {
//     _loadUsers();
//   }

//   @override
//   void dispose() {
//     _subscription?.cancel();
//     _retryTimer?.cancel();
//     super.dispose();
//   }
// }

// class RequestsNotifier
//     extends StateNotifier<AsyncValue<List<MessageRequestModel>>> {
//   final ChatService _chatService;
//   StreamSubscription<List<MessageRequestModel>>? _subscription;
//   Timer? _retryTimer;

//   RequestsNotifier(this._chatService) : super(const AsyncValue.loading()) {
//     _loadRequests();
//   }

//   void _loadRequests() {
//     _subscription?.cancel();
//     _retryTimer?.cancel();

//     if (FirebaseAuth.instance.currentUser == null) {
//       state = const AsyncValue.data([]);
//       return;
//     }

//     try {
//       _subscription = _chatService.getPendingRequests().listen(
//         (requests) {
//           if (mounted) {
//             state = AsyncValue.data(requests);
//           }
//         },
//         onError: (error) {
//           print('RequestsNotifier error: $error');
//           if (mounted) {
//             state = AsyncValue.error(error, StackTrace.current);
//             _retryTimer = Timer(const Duration(seconds: 3), () {
//               if (mounted) _loadRequests();
//             });
//           }
//         },
//       );
//     } catch (e) {
//       if (mounted) {
//         state = AsyncValue.error(e, StackTrace.current);
//       }
//     }
//   }

//   Future<void> acceptRequest(String requestId, String senderId) async {
//     final result = await _chatService.acceptMessageRequest(requestId, senderId);
//     if (result != 'success') {
//       print('Failed to accept request: $result');
//     }
//     // Force refresh after accepting
//     _loadRequests();
//   }

//   Future<void> rejectRequest(String requestId) async {
//     final result = await _chatService.rejectMessageRequest(
//       requestId,
//       deleteRequest: true,
//     );
//     if (result != 'success') {
//       print('Failed to reject request: $result');
//     }
//     // Force refresh after rejecting
//     _loadRequests();
//   }

//   void refresh() {
//     _loadRequests();
//   }

//   @override
//   void dispose() {
//     _subscription?.cancel();
//     _retryTimer?.cancel();
//     super.dispose();
//   }
// }

// class ChatsNotifier extends StateNotifier<AsyncValue<List<ChatModel>>> {
//   final ChatService _chatService;
//   StreamSubscription<List<ChatModel>>? _subscription;
//   Timer? _retryTimer;

//   ChatsNotifier(this._chatService) : super(const AsyncValue.loading()) {
//     _loadChats();
//   }

//   void _loadChats() {
//     _subscription?.cancel();
//     _retryTimer?.cancel();

//     if (FirebaseAuth.instance.currentUser == null) {
//       state = const AsyncValue.data([]);
//       return;
//     }

//     try {
//       _subscription = _chatService.getUserChats().listen(
//         (chats) {
//           if (mounted) {
//             state = AsyncValue.data(chats);
//           }
//         },
//         onError: (error) {
//           print('ChatsNotifier error: $error');
//           if (mounted) {
//             state = AsyncValue.error(error, StackTrace.current);
//             _retryTimer = Timer(const Duration(seconds: 3), () {
//               if (mounted) _loadChats();
//             });
//           }
//         },
//       );
//     } catch (e) {
//       if (mounted) {
//         state = AsyncValue.error(e, StackTrace.current);
//       }
//     }
//   }

//   void refresh() {
//     _loadChats();
//   }

//   @override
//   void dispose() {
//     _subscription?.cancel();
//     _retryTimer?.cancel();
//     super.dispose();
//   }
// }

// // ENHANCED: Auto-refresh providers
// final usersProvider =
//     StateNotifierProvider<UsersNotifier, AsyncValue<List<UserModel>>>((ref) {
//       final chatService = ref.watch(chatServiceProvider);
//       return UsersNotifier(chatService);
//     });

// final requestsProvider =
//     StateNotifierProvider<
//       RequestsNotifier,
//       AsyncValue<List<MessageRequestModel>>
//     >((ref) {
//       final chatService = ref.watch(chatServiceProvider);
//       return RequestsNotifier(chatService);
//     });

// final chatsProvider =
//     StateNotifierProvider<ChatsNotifier, AsyncValue<List<ChatModel>>>((ref) {
//       final chatService = ref.watch(chatServiceProvider);
//       return ChatsNotifier(chatService);
//     });

// final searchQueryProvider = StateProvider<String>((ref) => '');

// final filteredUsersProvider = Provider<AsyncValue<List<UserModel>>>((ref) {
//   final users = ref.watch(usersProvider);
//   final query = ref.watch(searchQueryProvider);

//   return users.when(
//     data: (userList) {
//       if (query.isEmpty) return AsyncValue.data(userList);

//       final filtered = userList
//           .where(
//             (user) =>
//                 user.name.toLowerCase().contains(query.toLowerCase()) ||
//                 user.email.toLowerCase().contains(query.toLowerCase()),
//           )
//           .toList();

//       return AsyncValue.data(filtered);
//     },
//     loading: () => const AsyncValue.loading(),
//     error: (error, stackTrace) => AsyncValue.error(error, stackTrace),
//   );
// });

// // NEW: Auth state provider to track authentication changes
// final authStateProvider = StreamProvider<User?>((ref) {
//   return FirebaseAuth.instance.authStateChanges();
// });

// // NEW: Provider that auto-refreshes when auth state changes
// final autoRefreshProvider = Provider<void>((ref) {
//   ref.listen<AsyncValue<User?>>(authStateProvider, (previous, next) {
//     next.whenData((user) {
//       if (user != null) {
//         // User signed in - refresh all providers after a short delay
//         Future.delayed(const Duration(milliseconds: 1000), () {
//           ref.invalidate(usersProvider);
//           ref.invalidate(requestsProvider);
//           ref.invalidate(chatsProvider);
//         });
//       }
//     });
//   });
// });

import 'dart:async';
import 'package:flutter_firebase_chat_app/chat/model/model.dart';
import 'package:flutter_firebase_chat_app/chat/services/service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

// -------------------- CHAT SERVICE --------------------
final chatServiceProvider = Provider<ChatService>((ref) => ChatService());

// -------------------- AUTH STATE --------------------
final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

// -------------------- USERS --------------------
class UsersNotifier extends StateNotifier<AsyncValue<List<UserModel>>> {
  final ChatService _chatService;
  StreamSubscription<List<UserModel>>? _subscription;

  UsersNotifier(this._chatService) : super(const AsyncValue.loading()) {
    _init();
  }

  void _init() {
    _subscription?.cancel();

    _subscription = _chatService.getAllUsers().listen(
      (users) => state = AsyncValue.data(users),
      onError: (e, st) => state = AsyncValue.error(e, st),
    );
  }

  void refresh() => _init();

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

final usersProvider =
    StateNotifierProvider<UsersNotifier, AsyncValue<List<UserModel>>>((ref) {
      final service = ref.watch(chatServiceProvider);
      return UsersNotifier(service);
    });

// -------------------- REQUESTS --------------------
class RequestsNotifier
    extends StateNotifier<AsyncValue<List<MessageRequestModel>>> {
  final ChatService _chatService;
  StreamSubscription<List<MessageRequestModel>>? _subscription;

  RequestsNotifier(this._chatService) : super(const AsyncValue.loading()) {
    _init();
  }

  void _init() {
    _subscription?.cancel();

    _subscription = _chatService.getPendingRequests().listen(
      (requests) => state = AsyncValue.data(requests),
      onError: (e, st) => state = AsyncValue.error(e, st),
    );
  }

  Future<void> acceptRequest(String requestId, String senderId) async {
    await _chatService.acceptMessageRequest(requestId, senderId);
    _init();
  }

  Future<void> rejectRequest(String requestId) async {
    await _chatService.rejectMessageRequest(requestId);
    _init();
  }

  void refresh() => _init();

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

final requestsProvider =
    StateNotifierProvider<
      RequestsNotifier,
      AsyncValue<List<MessageRequestModel>>
    >((ref) {
      final service = ref.watch(chatServiceProvider);
      return RequestsNotifier(service);
    });

// -------------------- CHATS --------------------
class ChatsNotifier extends StateNotifier<AsyncValue<List<ChatModel>>> {
  final ChatService _chatService;
  StreamSubscription<List<ChatModel>>? _subscription;

  ChatsNotifier(this._chatService) : super(const AsyncValue.loading()) {
    _init();
  }

  void _init() {
    _subscription?.cancel();

    _subscription = _chatService.getUserChats().listen(
      (chats) => state = AsyncValue.data(chats),
      onError: (e, st) => state = AsyncValue.error(e, st),
    );
  }

  void refresh() => _init();

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

final chatsProvider =
    StateNotifierProvider<ChatsNotifier, AsyncValue<List<ChatModel>>>((ref) {
      final service = ref.watch(chatServiceProvider);
      return ChatsNotifier(service);
    });

// -------------------- SEARCH --------------------
final searchQueryProvider = StateProvider<String>((ref) => '');

final filteredUsersProvider = Provider<AsyncValue<List<UserModel>>>((ref) {
  final users = ref.watch(usersProvider);
  final query = ref.watch(searchQueryProvider);
  return users.when(
    data: (list) {
      if (query.isEmpty) return AsyncValue.data(list);
      return AsyncValue.data(
        list
            .where(
              (u) =>
                  u.name.toLowerCase().contains(query.toLowerCase()) ||
                  u.email.toLowerCase().contains(query.toLowerCase()),
            )
            .toList(),
      );
    },
    loading: () => const AsyncValue.loading(),
    error: (e, st) => AsyncValue.error(e, st),
  );
});

// -------------------- AUTO REFRESH ON AUTH CHANGE --------------------
final autoRefreshProvider = Provider<void>((ref) {
  ref.listen<AsyncValue<User?>>(authStateProvider, (prev, next) {
    next.whenData((user) {
      if (user != null) {
        Future.delayed(const Duration(milliseconds: 500), () {
          ref.invalidate(usersProvider);
          ref.invalidate(requestsProvider);
          ref.invalidate(chatsProvider);
        });
      }
    });
  });
});

// ADD THIS TO YOUR provider.dart file

// -------------------- TYPING INDICATOR --------------------
// class TypingNotifier extends StateNotifier<Map<String, bool>> {
//   final ChatService _chatService;
//   StreamSubscription<DocumentSnapshot>? _subscription;
//   final String chatId;

//   TypingNotifier(this._chatService, this.chatId) : super({}) {
//     _listenToTypingStatus();
//   }

//   void _listenToTypingStatus() {
//     _subscription?.cancel();
//     _subscription = _chatService // error:  A value of type StreamSubscription<Map <String, bool>> can't be assigned to a variable of type  StreamSubscription<DocumentSnapshot<Object?>>?
//         .getTypingStatus(chatId)
//         .listen(
//           (typingData) => state = Map<String, bool>.from(typingData),
//           onError: (e) => state = {},
//         );
//   }

//   Future<void> setTyping(bool isTyping) async {
//     await _chatService.setTypingStatus(chatId, isTyping);
//   }

//   @override
//   void dispose() {
//     _subscription?.cancel();
//     super.dispose();
//   }
// }
// ADD THIS TO YOUR provider.dart file

// -------------------- TYPING INDICATOR --------------------
class TypingNotifier extends StateNotifier<Map<String, bool>> {
  final ChatService _chatService;
  StreamSubscription<Map<String, bool>>? _subscription;
  final String chatId;

  TypingNotifier(this._chatService, this.chatId) : super({}) {
    _listenToTypingStatus();
  }

  void _listenToTypingStatus() {
    _subscription?.cancel();
    _subscription = _chatService
        .getTypingStatus(chatId)
        .listen(
          (typingData) => state = Map<String, bool>.from(typingData),
          onError: (e) => state = {},
        );
  }

  Future<void> setTyping(bool isTyping) async {
    await _chatService.setTypingStatus(chatId, isTyping);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

final typingProvider =
    StateNotifierProvider.family<TypingNotifier, Map<String, bool>, String>((
      ref,
      chatId,
    ) {
      final service = ref.watch(chatServiceProvider);
      return TypingNotifier(service, chatId);
    });
