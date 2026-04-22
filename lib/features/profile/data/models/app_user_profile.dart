class AppUserProfile {
  const AppUserProfile({
    required this.uid,
    required this.displayName,
    required this.email,
    required this.phone,
    required this.photoUrl,
    required this.role,
  });

  final String uid;
  final String displayName;
  final String email;
  final String phone;
  final String photoUrl;
  final String role;
}
