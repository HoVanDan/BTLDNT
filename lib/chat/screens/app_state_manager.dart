// // Create a new file: lib/core/app_state_manager.dart

// import 'dart:async';
// import 'package:chat_app_flutter/chat/provider/provider.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// class AppStateManager {
//   static final _instance = AppStateManager._internal();
//   factory AppStateManager() => _instance;
//   AppStateManager._internal();

//   Timer? _refreshTimer;
//   bool _isInitialized = false;

//   // Initialize app state when user logs in
//   Future<void> initializeUserSession() async {
//     final user = FirebaseAuth.instance.currentUser;
//     if (user == null) return;

//     try {
//       // Ensure user document exists
//       final userDoc = FirebaseFirestore.instance.collection('users').doc(user.uid);
//       final docSnapshot = await userDoc.get();
      
//       if (!docSnapshot.exists) {
//         await userDoc.set({
//           'uid': user.uid,
//           'name': user.displayName ?? 'User',
//           'email': user.email ?? '',
//           'photoURL': user.photoURL,
//           'provider': _getProvider(user),
//           'isOnline': true,
//           'lastSeen': FieldValue.serverTimestamp(),
//           'createdAt': FieldValue.serverTimestamp(),
//         });
//       } else {
//         // Update existing user
//         await userDoc.update({
//           'isOnline': true,
//           'lastSeen': FieldValue.serverTimestamp(),
//         });
//       }

//       _isInitialized = true;
//     } catch (e) {
//       print('Error initializing user session: $e');
//     }
//   }

//   String _getProvider(User user) {
//     for (final info in user.providerData) {
//       if (info.providerId == 'google.com') return 'google';
//       if (info.providerId == 'password') return 'email';
//     }
//     return 'email';
//   }

//   // Update online status
//   Future<void> updateOnlineStatus(bool isOnline) async {
//     final user = FirebaseAuth.instance.currentUser;
//     if (user == null) return;

//     try {
//       await FirebaseFirestore.instance
//           .collection('users')
//           .doc(user.uid)
//           .update({
//         'isOnline': isOnline,
//         'lastSeen': FieldValue.serverTimestamp(),
//       });
//     } catch (e) {
//       print('Error updating online status: $e');
//     }
//   }

//   // Force refresh all providers
//   static void refreshAllProviders(WidgetRef ref) {
//     ref.invalidate(usersProvider);
//     ref.invalidate(requestsProvider);
//     ref.invalidate(chatsProvider);
//   }

//   void dispose() {
//     _refreshTimer?.cancel();
//     _isInitialized = false;
//   }

//   bool get isInitialized => _isInitialized;
// }

// // Provider for app state manager
// final appStateManagerProvider = Provider<AppStateManager>((ref) {
//   return AppStateManager();
// });

// // Enhanced auth state provider with initialization
// final enhancedAuthStateProvider = StreamProvider<User?>((ref) {
//   final stream = FirebaseAuth.instance.authStateChanges();
  
//   stream.listen((user) async {
//     final appManager = ref.read(appStateManagerProvider);
    
//     if (user != null) {
//       // User signed in - initialize session
//       await appManager.initializeUserSession();
      
//       // Refresh providers after initialization
//       Future.delayed(const Duration(milliseconds: 1000), () {
//         ref.invalidate(usersProvider);
//         ref.invalidate(requestsProvider);
//         ref.invalidate(chatsProvider);
//       });
//     } else {
//       // User signed out - cleanup
//       appManager.dispose();
//     }
//   });
  
//   return stream;
// });
// app_state_manager.dart


// code of no loop
// import 'dart:async';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// class AppStateManager {
//   static final _instance = AppStateManager._internal();
//   factory AppStateManager() => _instance;
//   AppStateManager._internal();

//   bool _isInitialized = false;

//   // Initialize app state when user logs in - ONLY ONCE
//   Future<void> initializeUserSession() async {
//     if (_isInitialized) return; // Prevent multiple initializations

//     final user = FirebaseAuth.instance.currentUser;
//     if (user == null) return;

//     try {
//       // Ensure user document exists
//       final userDoc = FirebaseFirestore.instance
//           .collection('users')
//           .doc(user.uid);
//       final docSnapshot = await userDoc.get();

//       if (!docSnapshot.exists) {
//         await userDoc.set({
//           'uid': user.uid,
//           'name': user.displayName ?? 'User',
//           'email': user.email ?? '',
//           'photoURL': user.photoURL,
//           'provider': _getProvider(user),
//           'isOnline': true,
//           'lastSeen': FieldValue.serverTimestamp(),
//           'createdAt': FieldValue.serverTimestamp(),
//         });
//       } else {
//         // Update existing user
//         await userDoc.update({
//           'isOnline': true,
//           'lastSeen': FieldValue.serverTimestamp(),
//         });
//       }

//       _isInitialized = true;
//     } catch (e) {
//       print('Error initializing user session: $e');
//     }
//   }

//   String _getProvider(User user) {
//     for (final info in user.providerData) {
//       if (info.providerId == 'google.com') return 'google';
//       if (info.providerId == 'password') return 'email';
//     }
//     return 'email';
//   }

//   // Update online status
//   Future<void> updateOnlineStatus(bool isOnline) async {
//     final user = FirebaseAuth.instance.currentUser;
//     if (user == null) return;

//     try {
//       await FirebaseFirestore.instance.collection('users').doc(user.uid).update(
//         {'isOnline': isOnline, 'lastSeen': FieldValue.serverTimestamp()},
//       );
//     } catch (e) {
//       print('Error updating online status: $e');
//     }
//   }

//   void dispose() {
//     _isInitialized = false;
//   }

//   bool get isInitialized => _isInitialized;
// }

// // Provider for app state manager
// final appStateManagerProvider = Provider<AppStateManager>((ref) {
//   return AppStateManager();
// });

// // Simple auth state provider - NO INITIALIZATION HERE
// final enhancedAuthStateProvider = StreamProvider<User?>((ref) {
//   return FirebaseAuth.instance.authStateChanges();
// });

// chat gpt code 

import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final appStateManagerProvider = ChangeNotifierProvider<AppStateManager>((ref) {
  return AppStateManager();
});

class AppStateManager extends ChangeNotifier with WidgetsBindingObserver {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _isInitialized = false;

  AppStateManager() {
    WidgetsBinding.instance.addObserver(this);
    initializeUserSession();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _setOnlineStatus(false);
    super.dispose();
  }

  /// Handle app lifecycle to update online/offline
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _setOnlineStatus(true);
        break;
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        _setOnlineStatus(false);
        break;
           default:
              break;
    }
  }

  /// Initialize user session (runs once per app start)
  Future<void> initializeUserSession() async {
    if (_isInitialized) return;

    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final userDoc = _firestore.collection('users').doc(user.uid);
      final snapshot = await userDoc.get();

      if (!snapshot.exists) {
        await userDoc.set({
          'uid': user.uid,
          'name': user.displayName ?? 'User',
          'email': user.email ?? '',
          'photoURL': user.photoURL,
          'provider': _getProvider(user),
          'isOnline': true,
          'lastSeen': FieldValue.serverTimestamp(),
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        await userDoc.update({
          'isOnline': true,
          'lastSeen': FieldValue.serverTimestamp(),
        });
      }

      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      print('Error initializing session: $e');
      _isInitialized = true; // prevent retry loop
    }
  }

  /// Set user online/offline
  Future<void> _setOnlineStatus(bool isOnline) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      await _firestore.collection('users').doc(user.uid).update({
        'isOnline': isOnline,
        'lastSeen': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error updating online status: $e');
    }
  }

  /// Public method to manually set online status
  Future<void> updateOnlineStatus(bool isOnline) async {
    await _setOnlineStatus(isOnline);
  }

  String _getProvider(User user) {
    for (final info in user.providerData) {
      if (info.providerId == 'google.com') return 'google';
      if (info.providerId == 'password') return 'email';
    }
    return 'email';
  }

  bool get isInitialized => _isInitialized;
}
