import '../models/user_profile.dart';

/// Shared profile persistence boundary.
abstract interface class ProfileRepository {
  Future<UserProfile?> findById(String id);
  Future<void> save(UserProfile profile);
}
