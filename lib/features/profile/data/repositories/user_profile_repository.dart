import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../auth/data/services/firebase_auth_service.dart';
import '../models/app_user_profile.dart';

class UserProfileRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<AppUserProfile?> watchProfile(AppAuthUser? user) {
    if (user == null) {
      return Stream.value(null);
    }

    return _firestore.collection('users').doc(user.uid).snapshots().map((doc) {
      final data = doc.data();

      return AppUserProfile(
        uid: user.uid,
        displayName:
            (data?['fullName'] as String?)?.trim().isNotEmpty == true
                ? (data!['fullName'] as String).trim()
                : user.fullName,
        email: (data?['email'] as String?)?.trim().isNotEmpty == true
            ? (data!['email'] as String).trim()
            : user.email,
        phone: (data?['phone'] as String?)?.trim().isNotEmpty == true
            ? (data!['phone'] as String).trim()
            : (user.phone.trim().isNotEmpty ? user.phone : 'No phone added yet'),
        photoUrl: (data?['photoUrl'] as String?)?.trim() ?? user.photoUrl,
        role: (data?['role'] as String?)?.trim().isNotEmpty == true
            ? (data!['role'] as String).trim()
            : 'user',
      );
    });
  }
}