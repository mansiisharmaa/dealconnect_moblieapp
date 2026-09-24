import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/property_model.dart';
import '../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ============================================================
  // PROPERTY METHODS
  // ============================================================

  // Get only approved properties for customers
  Stream<List<Property>> getApprovedProperties() {
    return _db
        .collection('properties')
        .where('status', isEqualTo: 'approved')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Property.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  // Get all properties
  Stream<List<Property>> getAllProperties() {
    return _db
        .collection('properties')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Property.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  // Get properties created by a specific user / dealer
  Stream<List<Property>> getPropertiesByDealer(String uid) {
    return _db
        .collection('properties')
        .where('createdBy', isEqualTo: uid)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Property.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  // Get only pending properties for admin approval
  Stream<List<Property>> getPendingProperties() {
    return _db
        .collection('properties')
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Property.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  // Add new property
  Future<void> addProperty(Property property) async {
    await _db.collection('properties').add(property.toMap());
  }

  // Update any property information
  Future<void> updateProperty(
    String propertyId,
    Map<String, dynamic> data,
  ) async {
    await _db.collection('properties').doc(propertyId).update(data);
  }

  // Approve / reject / change property status
  Future<void> updatePropertyStatus(String propertyId, String status) async {
    await _db.collection('properties').doc(propertyId).update({
      'status': status,
    });
  }

  // Delete property
  Future<void> deleteProperty(String propertyId) async {
    await _db.collection('properties').doc(propertyId).delete();
  }

  // ============================================================
  // FAVORITES METHODS
  // ============================================================

  // Add or remove property from user's favorites
  Future<void> toggleFavorite(
    String uid,
    String propertyId,
    bool isFavorite,
  ) async {
    final favoriteRef = _db
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .doc(propertyId);

    if (isFavorite) {
      await favoriteRef.delete();
    } else {
      await favoriteRef.set({
        'propertyId': propertyId,
        'savedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  // Get all favorite property IDs of a user
  Stream<List<String>> getFavoriteIds(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.id).toList());
  }

  // ============================================================
  // USER METHODS & FIRESTORE STORAGE
  // ============================================================

  // Get all registered users stream
  Stream<List<AppUser>> getAllUsers() {
    return _db
        .collection('users')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => AppUser.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  // Store or update complete user details in Firestore
  Future<void> saveUserDetails(AppUser user) async {
    await _db
        .collection('users')
        .doc(user.uid)
        .set(user.toMap(), SetOptions(merge: true));
  }

  // Block or unblock user
  Future<void> toggleBlockUser(String uid, bool isBlocked) async {
    await _db.collection('users').doc(uid).update({'isBlocked': !isBlocked});
  }

  // Update user role (e.g. 'customer', 'dealer', 'admin')
  Future<void> updateUserRole(String uid, String newRole) async {
    await _db.collection('users').doc(uid).update({'role': newRole});
  }

  // Count current number of Admins in Firestore (to enforce max 2 admins)
  Future<int> getAdminCount() async {
    final snapshot = await _db
        .collection('users')
        .where('role', isEqualTo: 'admin')
        .get();
    return snapshot.docs.length;
  }
}
