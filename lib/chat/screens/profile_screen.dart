import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(FirebaseAuth.instance.currentUser!.displayName ?? "No Name"),
              Text(FirebaseAuth.instance.currentUser!.email ?? "No email"),
              Image.network(
                FirebaseAuth.instance.currentUser!.photoURL ??
                    "https://www.shutterstock.com/image-photo/head-shot-portrait-close-smiling-600nw-1714666150.jpg",
              ),
            ],
          ),
        ),
      ),
    );
  }
}
