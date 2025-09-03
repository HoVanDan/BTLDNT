import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// class AuthMethod {
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
//   final FirebaseAuth _auth = FirebaseAuth.instance;
//   // In your existing auth_service.dart, update the signUpUser method:
//   Future<String> signUpUser({
//     required String email,
//     required String password,
//     required String name,
//   }) async {
//     try {
//       if (email.isEmpty || password.isEmpty || name.isEmpty) {
//         return "Please enter all fields";
//       }
//       UserCredential cred = await _auth.createUserWithEmailAndPassword(
//         email: email,
//         password: password,
//       );

//       // Update user profile
//       await cred.user!.updateDisplayName(name);

//       // Store created user
//       await _firestore.collection("users").doc(cred.user!.uid).set({
//         "uid": cred.user!.uid,
//         "name": name,
//         "email": email,
//         "photoURL": null,
//         "isOnline": false,
//         "provider": "email",
//         'lastSeen': FieldValue.serverTimestamp(),
//         "createdAt": FieldValue.serverTimestamp(),
//       });
//       return "success";
//     } catch (e) {
//       return e.toString();
//     }
//   }

//   // login
//   Future<String> loginUser({
//     required String email,
//     required String password,
//   }) async {
//     try {
//       if (email.isEmpty || password.isEmpty) {
//         return "Please enter all fields";
//       }
//       await _auth.signInWithEmailAndPassword(email: email, password: password);
//       return "success";
//     } catch (e) {
//       return e.toString();
//     }
//   }
// }
// Updated AuthMethod class - Replace your existing one

class AuthMethod {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<String> signUpUser({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      if (email.isEmpty || password.isEmpty || name.isEmpty) {
        return "Please enter all fields";
      }

      UserCredential cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update user profile
      await cred.user!.updateDisplayName(name);

      // FIXED: Store user data with consistent field names
      await _firestore.collection("users").doc(cred.user!.uid).set({
        "uid": cred.user!.uid,
        "name": name,
        "email": email,
        "photoURL": null,
        "isOnline": true, // Set to true when user signs up
        "provider": "email",
        'lastSeen': FieldValue.serverTimestamp(),
        "createdAt": FieldValue.serverTimestamp(),
      });

      return "success";
    } catch (e) {
      return e.toString();
    }
  }

  // UPDATED: Login with online status update
  Future<String> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      if (email.isEmpty || password.isEmpty) {
        return "Please enter all fields";
      }

      await _auth.signInWithEmailAndPassword(email: email, password: password);

      // Update online status after login
      if (_auth.currentUser != null) {
        await _firestore.collection('users').doc(_auth.currentUser!.uid).update(
          {'isOnline': true, 'lastSeen': FieldValue.serverTimestamp()},
        );
      }

      return "success";
    } catch (e) {
      return e.toString();
    }
  }

  // UPDATED: Logout with online status update
  Future<void> signOut() async {
    if (_auth.currentUser != null) {
      // Set offline before signing out
      await _firestore.collection('users').doc(_auth.currentUser!.uid).update({
        'isOnline': false,
        'lastSeen': FieldValue.serverTimestamp(),
      });
    }
    await _auth.signOut();
  }
}

final authMethodProvider = Provider<AuthMethod>((ref) {
  return AuthMethod();
});