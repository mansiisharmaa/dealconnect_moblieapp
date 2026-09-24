import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String role; // 'customer', 'dealer', or 'admin'
  final bool isBlocked;
  final DateTime? createdAt;

  AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.isBlocked = false,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'isBlocked': isBlocked,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map, String docId) {
    DateTime? createdDate;
    final createdVal = map['createdAt'];
    if (createdVal is Timestamp) {
      createdDate = createdVal.toDate();
    } else if (createdVal is String) {
      createdDate = DateTime.tryParse(createdVal);
    }

    return AppUser(
      uid: docId,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      role: map['role'] ?? 'customer',
      isBlocked: map['isBlocked'] ?? false,
      createdAt: createdDate,
    );
  }
}
