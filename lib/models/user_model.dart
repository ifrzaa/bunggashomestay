import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String firstName;
  final String lastName;
  final String phoneNumber;
  final DateTime dateOfBirth;
  final DateTime createdAt;
  // Avatar
  final String photoUrl;
  final String avatarStyle;
  final String avatarSeed;

  UserModel({
    required this.uid,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
    required this.dateOfBirth,
    required this.createdAt,
    // Avatar
    required this.photoUrl,
    required this.avatarStyle,
    required this.avatarSeed,
  });

  // Convert UserModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'phoneNumber': phoneNumber,
      // store as Firestore Timestamp
      'dateOfBirth': Timestamp.fromDate(dateOfBirth),
      'createdAt': Timestamp.fromDate(createdAt),
      // Avatar
      'photoUrl': photoUrl,
      'avatarStyle': avatarStyle,
      'avatarSeed': avatarSeed,
    };
  }

  // Create UserModel from Firestore Map
  factory UserModel.fromMap(Map<String, dynamic> map) {
    DateTime convertToDate(dynamic value) {
      if (value == null) {
        return DateTime.now();
      }
      if (value is Timestamp) {
        return value.toDate();
      }
      if (value is String) {
        return DateTime.tryParse(value) ?? DateTime.now();
      }
      return DateTime.now();
    }

    return UserModel(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      firstName: map['firstName'] ?? '',
      lastName: map['lastName'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      dateOfBirth: convertToDate(map['dateOfBirth']),
      createdAt: convertToDate(map['createdAt']),
      //Avatar
      photoUrl: map['photoUrl'] ?? '',
      avatarStyle: map['avatarStyle'] ?? 'personas',
      avatarSeed: map['avatarSeed'] ?? (map['uid'] ?? ''),
    );
  }

  UserModel copyWith({
    String? uid,
    String? email,
    String? firstName,
    String? lastName,
    String? phoneNumber,
    DateTime? dateOfBirth,
    DateTime? createdAt,
    // Avatar
    String? photoUrl,
    String? avatarStyle,
    String? avatarSeed,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      createdAt: createdAt ?? this.createdAt,
      // Avatar
      photoUrl: photoUrl ?? this.photoUrl,
      avatarStyle: avatarStyle ?? this.avatarStyle,
      avatarSeed: avatarSeed ?? this.avatarSeed,
    );
  }
}
