import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart' as fs;
// ...existing code...

class AuthService extends ChangeNotifier {
  final fb_auth.FirebaseAuth _auth = fb_auth.FirebaseAuth.instance;
  final fs.FirebaseFirestore _db = fs.FirebaseFirestore.instance;

  Stream<fb_auth.User?> get authStateChanges => _auth.authStateChanges();

  fb_auth.User? get currentUser => _auth.currentUser;

  Future<fb_auth.UserCredential> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    await _db.collection('users').doc(cred.user!.uid).set({
      'name': name,
      'email': email,
      'photoUrl': null,
      'createdAt': fs.FieldValue.serverTimestamp(),
    });
    return cred;
  }

  Future<fb_auth.UserCredential> login({required String email, required String password}) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  Future<void> logout() => _auth.signOut();

  Future<void> resetPassword(String email) => _auth.sendPasswordResetEmail(email: email);
}