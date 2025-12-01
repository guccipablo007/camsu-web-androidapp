import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:camsu_app/features/auth/models/user_model.dart';
import 'package:image_picker/image_picker.dart';
// import 'dart:io'; // Removed for Web compatibility

class AuthProvider with ChangeNotifier {
  final firebase_auth.FirebaseAuth _auth = firebase_auth.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? _currentUser;
  List<User> _users = []; // Admin view of all users
  List<User> _pendingUsers = []; // Admin view of pending users

  User? get currentUser => _currentUser;
  List<User> get users => _users;
  List<User> get pendingUsers => _pendingUsers;

  bool get isAuthenticated => _currentUser != null;

  AuthProvider() {
    _init();
  }

  void _init() {
    _auth.authStateChanges().listen((firebaseUser) async {
      if (firebaseUser != null) {
        // Fetch user details from Firestore
        final doc = await _firestore.collection('users').doc(firebaseUser.uid).get();
        if (doc.exists) {
          _currentUser = User.fromMap(doc.data()!);
          
          // Subscribe to all users for directory and selection
          _subscribeToUsers();
        } else {
          // User authenticated but no Firestore doc (shouldn't happen in normal flow)
          _currentUser = null;
        }
      } else {
        _currentUser = null;
        _users = [];
        _pendingUsers = [];
      }
      notifyListeners();
    });
  }

  void _subscribeToUsers() {
    _firestore.collection('users').snapshots().listen((snapshot) {
      _users = [];
      _pendingUsers = [];
      for (var doc in snapshot.docs) {
        final user = User.fromMap(doc.data());
        if (user.isActive) {
          _users.add(user);
        } else {
          _pendingUsers.add(user);
        }
      }
      notifyListeners();
    });
  }

  Future<void> login(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Check if active
      final doc = await _firestore.collection('users').doc(credential.user!.uid).get();
      if (!doc.exists) {
         await _auth.signOut();
         throw Exception('User record not found.');
      }

      final user = User.fromMap(doc.data()!);
      if (!user.isActive) {
        await _auth.signOut();
        throw Exception('Account is pending approval.');
      }
      
      // _currentUser will be set by the listener
    } catch (e) {
      rethrow;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Future<void> signup(String name, String email, String password, String phone, String address) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final newUser = User(
        id: credential.user!.uid,
        name: name,
        email: email,
        phone: phone,
        address: address,
        role: UserRole.member, // Default
        isActive: false, // Pending
      );

      await _firestore.collection('users').doc(newUser.id).set(newUser.toMap());
      
      // Sign out immediately as they are not active yet
      await _auth.signOut();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> approveUser(String userId) async {
    await _firestore.collection('users').doc(userId).update({'isActive': true});
  }

  Future<void> rejectUser(String userId) async {
    await _firestore.collection('users').doc(userId).delete();
  }

  Future<void> deleteUser(String userId) async {
    await _firestore.collection('users').doc(userId).delete();
  }

  Future<void> deactivateUser(String userId) async {
    await _firestore.collection('users').doc(userId).update({'isActive': false});
  }



  Future<void> updateAvatar(String userId, XFile image) async {
    try {
      final ref = FirebaseStorage.instance.ref().child('avatars/$userId.jpg');
      
      // Use putData for both Web and Mobile to avoid dart:io dependency
      final data = await image.readAsBytes();
      await ref.putData(data, SettableMetadata(contentType: 'image/jpeg'));
      
      final url = await ref.getDownloadURL();
      
      await _firestore.collection('users').doc(userId).update({'avatarUrl': url});
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateUserRole(String userId, UserRole newRole) async {
    await _firestore.collection('users').doc(userId).update({
      'role': newRole.toString().split('.').last,
    });
  }
}
