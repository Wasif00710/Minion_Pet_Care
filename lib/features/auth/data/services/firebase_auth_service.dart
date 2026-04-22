import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AppAuthUser {
  const AppAuthUser({
    required this.uid,
    required this.email,
    required this.fullName,
    required this.phone,
    required this.photoUrl,
    required this.emailVerified,
  });

  final String uid;
  final String email;
  final String fullName;
  final String phone;
  final String photoUrl;
  final bool emailVerified;

  factory AppAuthUser.fromFirebaseUser(User user) {
    return AppAuthUser(
      uid: user.uid,
      email: user.email ?? '',
      fullName: (user.displayName ?? '').trim().isNotEmpty
          ? user.displayName!.trim()
          : _displayNameFromEmail(user.email ?? ''),
      phone: user.phoneNumber ?? '',
      photoUrl: user.photoURL ?? '',
      emailVerified: user.emailVerified,
    );
  }

  static String _displayNameFromEmail(String email) {
    final localPart = email.contains('@') ? email.split('@').first : email;
    final cleaned = localPart.replaceAll(RegExp(r'[._-]+'), ' ').trim();
    if (cleaned.isEmpty) return 'Pet Parent';

    return cleaned
        .split(' ')
        .where((part) => part.trim().isNotEmpty)
        .map(
          (part) =>
              '${part[0].toUpperCase()}${part.substring(1).toLowerCase()}',
        )
        .join(' ');
  }
}

class FirebaseAuthService {
  FirebaseAuthService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AppAuthUser? get currentUser {
    final user = _auth.currentUser;
    return user == null ? null : AppAuthUser.fromFirebaseUser(user);
  }

  Stream<AppAuthUser?> authStateChanges() {
    return _auth.authStateChanges().map(
          (user) => user == null ? null : AppAuthUser.fromFirebaseUser(user),
        );
  }

  Future<UserCredential> signIn({
    required String identifier,
    required String password,
  }) async {
    final resolvedEmail = await _resolveEmailFromIdentifier(identifier);
    return _auth.signInWithEmailAndPassword(
      email: resolvedEmail,
      password: password,
    );
  }

  Future<UserCredential> signUp({
    required String fullName,
    required String username,
    required String phone,
    required String email,
    required String password,
  }) async {
    final cleanedUsername = username.trim();
    final usernameLower = cleanedUsername.toLowerCase();

    final existingUsername = await _firestore
        .collection('users')
        .where('usernameLower', isEqualTo: usernameLower)
        .limit(1)
        .get();

    if (existingUsername.docs.isNotEmpty) {
      throw FirebaseAuthException(
        code: 'username-already-in-use',
        message: 'This username is already taken.',
      );
    }

    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'Unable to create the user account.',
      );
    }

    await user.updateDisplayName(fullName.trim());

    await _createOrUpdateUserDocument(
      uid: user.uid,
      fullName: fullName.trim(),
      username: cleanedUsername,
      email: email.trim(),
      phone: phone.trim(),
      photoUrl: '',
      role: 'user',
      preserveCreatedAt: false,
    );

    return credential;
  }

  Future<UserCredential> signInWithGoogle() async {
    if (!kIsWeb) {
      throw UnsupportedError(
        'Google sign-in is enabled for web in this phase.',
      );
    }

    final provider = GoogleAuthProvider();
    provider.setCustomParameters({'prompt': 'select_account'});

    final credential = await _auth.signInWithPopup(provider);
    final user = credential.user;

    if (user == null || (user.email ?? '').trim().isEmpty) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'Google sign-in did not return a valid user.',
      );
    }

    final email = user.email!.trim();
    final docRef = _firestore.collection('users').doc(user.uid);
    final doc = await docRef.get();

    String username = '';
    if (doc.exists) {
      final data = doc.data() ?? <String, dynamic>{};
      username = (data['username'] as String? ?? '').trim();
    }

    if (username.isEmpty) {
      username = await _generateUniqueUsernameFromEmail(email);
    }

    await _createOrUpdateUserDocument(
      uid: user.uid,
      fullName: (user.displayName ?? '').trim().isNotEmpty
          ? user.displayName!.trim()
          : AppAuthUser._displayNameFromEmail(email),
      username: username,
      email: email,
      phone: user.phoneNumber ?? '',
      photoUrl: user.photoURL ?? '',
      role: 'user',
      preserveCreatedAt: doc.exists,
    );

    return credential;
  }

  Future<void> sendPasswordReset(String identifier) async {
    final resolvedEmail = await _resolveEmailFromIdentifier(identifier);
    await _auth.sendPasswordResetEmail(email: resolvedEmail);
  }

  Future<void> signOut() => _auth.signOut();

  Future<String> _resolveEmailFromIdentifier(String identifier) async {
    final cleaned = identifier.trim();
    if (cleaned.isEmpty) {
      throw FirebaseAuthException(
        code: 'invalid-email',
        message: 'Email or username is required.',
      );
    }

    if (cleaned.contains('@')) {
      return cleaned;
    }

    final usernameSnapshot = await _firestore
        .collection('users')
        .where('usernameLower', isEqualTo: cleaned.toLowerCase())
        .limit(1)
        .get();

    if (usernameSnapshot.docs.isEmpty) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'No account found with this email or username.',
      );
    }

    final email = usernameSnapshot.docs.first.data()['email'] as String?;
    if (email == null || email.trim().isEmpty) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'No account found with this email or username.',
      );
    }

    return email.trim();
  }

  Future<void> _createOrUpdateUserDocument({
    required String uid,
    required String fullName,
    required String username,
    required String email,
    required String phone,
    required String photoUrl,
    required String role,
    required bool preserveCreatedAt,
  }) async {
    final docRef = _firestore.collection('users').doc(uid);

    final baseData = <String, dynamic>{
      'uid': uid,
      'fullName': fullName,
      'username': username,
      'usernameLower': username.toLowerCase(),
      'email': email,
      'phone': phone,
      'photoUrl': photoUrl,
      'role': role,
    };

    if (preserveCreatedAt) {
      await docRef.set(baseData, SetOptions(merge: true));
    } else {
      await docRef.set({
        ...baseData,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
  }

  Future<String> _generateUniqueUsernameFromEmail(String email) async {
    final rawBase = email.contains('@') ? email.split('@').first : email;
    final normalizedBase =
        rawBase.toLowerCase().replaceAll(RegExp(r'[^a-z0-9_]'), '').trim();

    final safeBase = normalizedBase.isEmpty
        ? 'petparent'
        : normalizedBase.substring(
            0,
            normalizedBase.length > 18 ? 18 : normalizedBase.length,
          );

    String candidate = safeBase;
    int counter = 1;

    while (true) {
      final snapshot = await _firestore
          .collection('users')
          .where('usernameLower', isEqualTo: candidate.toLowerCase())
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) {
        return candidate;
      }

      counter += 1;
      candidate = '$safeBase$counter';
    }
  }
}