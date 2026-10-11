import '../../../domain/models/user_profile.dart';

/// Authentication boundary; provide a remote implementation in a later stage.
abstract interface class AuthService {
  Stream<UserProfile?> get sessionChanges;
  Future<UserProfile?> signIn(String email, String password);
  Future<void> signOut();
}
