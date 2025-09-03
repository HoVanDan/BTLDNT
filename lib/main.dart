// // main.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_firebase_chat_app/auth/screen/user_login_screen.dart';
import 'package:flutter_firebase_chat_app/chat/provider/provider.dart';
import 'package:flutter_firebase_chat_app/chat/screens/app_home_screen.dart';
import 'package:flutter_firebase_chat_app/chat/screens/app_state_manager.dart';
import 'package:flutter_firebase_chat_app/firebase_options.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
//   runApp(const ProviderScope(child: MyApp()));
// }

// class MyApp extends ConsumerStatefulWidget {
//   const MyApp({super.key});

//   @override
//   ConsumerState<MyApp> createState() => _MyAppState();
// }

// class _MyAppState extends ConsumerState<MyApp> with WidgetsBindingObserver {
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addObserver(this);
//   }

//   @override
//   void dispose() {
//     WidgetsBinding.instance.removeObserver(this);
//     AppStateManager().dispose();
//     super.dispose();
//   }

//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     final appManager = AppStateManager();

//     switch (state) {
//       case AppLifecycleState.resumed:
//         appManager.updateOnlineStatus(true);
//         if (mounted) {
//           AppStateManager.refreshAllProviders(ref);
//         }
//         break;
//       case AppLifecycleState.paused:
//       case AppLifecycleState.detached:
//         appManager.updateOnlineStatus(false);
//         break;
//       default:
//         break;
//     }
//   }
//   @override
//   Widget build(BuildContext context) {
//     // Watch the enhanced auth state
//     final authState = ref.watch(enhancedAuthStateProvider);

//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       home: authState.when(
//         data: (user) {
//           if (user != null) {
//             return const AuthenticatedWrapper();
//           } else {
//             return const UserLoginScreen();
//           }
//         },
//         loading: () => const Scaffold(
//           body: Center(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 CircularProgressIndicator(),
//                 SizedBox(height: 16),
//                 Text('Loading...'),
//               ],
//             ),
//           ),
//         ),
//         error: (error, _) => Scaffold(
//           body: Center(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 const Icon(Icons.error, size: 64, color: Colors.red),
//                 const SizedBox(height: 16),
//                 Text('Error: $error'),
//                 const SizedBox(height: 16),
//                 ElevatedButton(
//                   onPressed: () => ref.invalidate(enhancedAuthStateProvider),
//                   child: const Text('Retry'),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// // Wrapper to handle authenticated state properly
// class AuthenticatedWrapper extends ConsumerStatefulWidget {
//   const AuthenticatedWrapper({super.key});

//   @override
//   ConsumerState<AuthenticatedWrapper> createState() =>
//       _AuthenticatedWrapperState();
// }

// class _AuthenticatedWrapperState extends ConsumerState<AuthenticatedWrapper> {
//   bool _isInitialized = false;

//   @override
//   void initState() {
//     super.initState();
//     _initializeSession();
//   }

//   Future<void> _initializeSession() async {
//     final appManager = ref.read(appStateManagerProvider);
//     await appManager.initializeUserSession();

//     if (mounted) {
//       setState(() {
//         _isInitialized = true;
//       });

//       // Force refresh all providers after initialization
//       await Future.delayed(const Duration(milliseconds: 500));
//       if (mounted) {
//         AppStateManager.refreshAllProviders(ref);
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (!_isInitialized) {
//       return const Scaffold(
//         body: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               CircularProgressIndicator(),
//               SizedBox(height: 16),
//               Text('Setting up your account...'),
//             ],
//           ),
//         ),
//       );
//     }

//     return const MainHomeScreen();
//   }
// }
// main.dart

// no loop which decrease a read/write on firebase

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
//   runApp(const ProviderScope(child: MyApp()));
// }

// class MyApp extends ConsumerStatefulWidget {
//   const MyApp({super.key});

//   @override
//   ConsumerState<MyApp> createState() => _MyAppState();
// }

// class _MyAppState extends ConsumerState<MyApp> with WidgetsBindingObserver {
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addObserver(this);
//   }

//   @override
//   void dispose() {
//     WidgetsBinding.instance.removeObserver(this);
//     AppStateManager().dispose();
//     super.dispose();
//   }

//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     switch (state) {
//       case AppLifecycleState.resumed:
//         AppStateManager().updateOnlineStatus(true);
//         break;
//       case AppLifecycleState.paused:
//       case AppLifecycleState.detached:
//         AppStateManager().updateOnlineStatus(false);
//         break;
//       default:
//         break;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final authState = ref.watch(enhancedAuthStateProvider);

//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       home: authState.when(
//         data: (user) {
//           if (user != null) {
//             return const AuthenticatedWrapper();
//           } else {
//             return const UserLoginScreen();
//           }
//         },
//         loading: () => const Scaffold(
//           body: Center(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 CircularProgressIndicator(),
//                 SizedBox(height: 16),
//                 Text('Loading...'),
//               ],
//             ),
//           ),
//         ),
//         error: (error, _) => Scaffold(
//           body: Center(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 const Icon(Icons.error, size: 64, color: Colors.red),
//                 const SizedBox(height: 16),
//                 Text('Error: $error'),
//                 const SizedBox(height: 16),
//                 ElevatedButton(
//                   onPressed: () => ref.invalidate(enhancedAuthStateProvider),
//                   child: const Text('Retry'),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// // Wrapper to handle authenticated state properly
// class AuthenticatedWrapper extends ConsumerStatefulWidget {
//   const AuthenticatedWrapper({super.key});

//   @override
//   ConsumerState<AuthenticatedWrapper> createState() =>
//       _AuthenticatedWrapperState();
// }

// class _AuthenticatedWrapperState extends ConsumerState<AuthenticatedWrapper> {
//   bool _isInitialized = false;

//   @override
//   void initState() {
//     super.initState();
//     _initializeSession();
//   }

//   Future<void> _initializeSession() async {
//     try {
//       final appManager = ref.read(appStateManagerProvider);

//       // Initialize user session with timeout
//       await appManager.initializeUserSession().timeout(
//         const Duration(seconds: 10),
//         onTimeout: () {
//           throw TimeoutException('Session initialization timed out');
//         },
//       );

//       if (mounted) {
//         setState(() {
//           _isInitialized = true;
//         });
//       }
//     } catch (e) {
//       print('Error in _initializeSession: $e');
//       // Set initialized to true even on error to prevent infinite loading
//       if (mounted) {
//         setState(() {
//           _isInitialized = true;
//         });
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (!_isInitialized) {
//       return const Scaffold(
//         body: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               CircularProgressIndicator(),
//               SizedBox(height: 16),
//               Text('Setting up your account...'),
//             ],
//           ),
//         ),
//       );
//     }

//     return const MainHomeScreen();
//   }
// }

// chat gpt code

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: authState.when(
        data: (user) {
          if (user != null) {
            return const AuthenticatedWrapper();
          } else {
            return const UserLoginScreen();
          }
        },
        loading: () =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (error, _) => Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text('Error: $error'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => ref.invalidate(authStateProvider),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AuthenticatedWrapper extends ConsumerStatefulWidget {
  const AuthenticatedWrapper({super.key});

  @override
  ConsumerState<AuthenticatedWrapper> createState() =>
      _AuthenticatedWrapperState();
}

class _AuthenticatedWrapperState extends ConsumerState<AuthenticatedWrapper> {
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeSession();
  }

  Future<void> _initializeSession() async {
    try {
      final appManager = ref.read(appStateManagerProvider);

      // Initialize user session with timeout
      await Future.any([
        appManager.initializeUserSession(),
        Future.delayed(
          const Duration(seconds: 10),
          () => throw TimeoutException('Session init timed out'),
        ),
      ]);

      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    } catch (e) {
      print('Error initializing session: $e');
      if (mounted) {
        setState(() {
          _isInitialized = true; // prevent infinite loading
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Setting up your account...'),
            ],
          ),
        ),
      );
    }

    return const MainHomeScreen();
  }
}
