/// Coordinated identity contract shared by authentication and profile.
enum UserRole { user, admin }

class UserProfile {
  const UserProfile({
    required this.id,
    required this.displayName,
    required this.role,
  });
  final String id;
  final String displayName;
  final UserRole role;
}
