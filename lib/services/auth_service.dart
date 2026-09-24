import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  // Register a new customer or dealer user
  Future<AppUser?> registerUser({
    required String name,
    required String email,
    required String phone,
    required String password,
    String role = 'customer',
  }) async {
    UserCredential credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );

    AppUser newUser = AppUser(
      uid: credential.user!.uid,
      name: name.trim(),
      email: email.trim(),
      phone: phone.trim(),
      role: role,
      createdAt: DateTime.now(),
    );

    await _db.collection('users').doc(newUser.uid).set(newUser.toMap());
    return newUser;
  }

  // Create an Admin user account by an existing Admin (without logging out current admin)
  Future<AppUser> createAdminByExistingAdmin({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final tempAppName =
        'TempAdminCreator_${DateTime.now().millisecondsSinceEpoch}';
    final tempApp = await Firebase.initializeApp(
      name: tempAppName,
      options: Firebase.app().options,
    );

    try {
      final credential = await FirebaseAuth.instanceFor(app: tempApp)
          .createUserWithEmailAndPassword(
            email: email.trim(),
            password: password.trim(),
          );

      final newAdmin = AppUser(
        uid: credential.user!.uid,
        name: name.trim(),
        email: email.trim(),
        phone: phone.trim(),
        role: 'admin',
        createdAt: DateTime.now(),
      );

      await _db.collection('users').doc(newAdmin.uid).set(newAdmin.toMap());
      return newAdmin;
    } finally {
      await tempApp.delete();
    }
  }

  // Login user and load profile details from Firestore
  Future<AppUser?> loginUser(String email, String password) async {
    UserCredential credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );

    final uid = credential.user!.uid;
    DocumentSnapshot snapshot = await _db.collection('users').doc(uid).get();

    if (snapshot.exists && snapshot.data() != null) {
      final user = AppUser.fromMap(
        snapshot.data() as Map<String, dynamic>,
        snapshot.id,
      );
      if (user.isBlocked) {
        await _auth.signOut();
        throw Exception('This account has been suspended by an administrator.');
      }
      return user;
    }

    // Fallback if user document doesn't exist yet
    AppUser defaultUser = AppUser(
      uid: uid,
      name: credential.user?.displayName ?? email.split('@').first,
      email: email.trim(),
      phone: '',
      role: 'customer',
      createdAt: DateTime.now(),
    );
    await _db
        .collection('users')
        .doc(uid)
        .set(defaultUser.toMap(), SetOptions(merge: true));
    return defaultUser;
  }

  Future<AppUser?> getCurrentUserDetails() async {
    if (currentUser == null) return null;

    final uid = currentUser!.uid;
    DocumentSnapshot snapshot = await _db.collection('users').doc(uid).get();
    if (snapshot.exists && snapshot.data() != null) {
      return AppUser.fromMap(
        snapshot.data() as Map<String, dynamic>,
        snapshot.id,
      );
    }

    return AppUser(
      uid: uid,
      name:
          currentUser?.displayName ??
          currentUser?.email?.split('@').first ??
          'User',
      email: currentUser?.email ?? '',
      phone: '',
      role: 'customer',
      createdAt: DateTime.now(),
    );
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
