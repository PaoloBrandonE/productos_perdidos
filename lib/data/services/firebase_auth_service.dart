import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'publication_photo_service.dart';
import '../../domain/models/user_profile.dart';
import '../../modules/auth/services/auth_service.dart';

/// Firebase identity adapter; roles are read from protected Firestore profiles.
class FirebaseAuthService extends ChangeNotifier implements AuthService {
  FirebaseAuthService(this.client, this.db);
  final FirebaseAuth client;
  final FirebaseFirestore db;
  UserProfile? profile;
  String? get uid => client.currentUser?.uid;
  String get email => client.currentUser?.email ?? '';
  bool get isAdmin => profile?.role == UserRole.admin;
  final _changes = StreamController<UserProfile?>.broadcast();
  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>?
  _profileSubscription;
  int _generation = 0;

  @override
  Stream<UserProfile?> get sessionChanges => _changes.stream;

  Future<void> start() async {
    await _sync(await client.authStateChanges().first);
    _authSubscription = client.authStateChanges().listen(_sync);
  }

  Future<void> _sync(User? user) async {
    final generation = ++_generation;
    await _profileSubscription?.cancel();
    profile = null;
    if (user == null) {
      _changes.add(null);
      notifyListeners();
      return;
    }
    final ref = db.collection('users').doc(user.uid);
    try {
      await db.runTransaction((transaction) async {
        final snapshot = await transaction.get(ref);
        if (!snapshot.exists) {
          transaction.set(ref, {
            'displayName': user.displayName ?? 'Usuario',
            'email': user.email ?? '',
            'role': 'user',
          });
        }
      });
    } catch (_) {
      // A missing or unavailable profile never grants administrator privileges.
    }
    if (generation != _generation) return;
    try {
      final initial = await ref.get();
      if (generation != _generation) return;
      final data = initial.data();
      profile = UserProfile(
        id: user.uid,
        displayName: data?['displayName'] as String? ?? 'Usuario',
        role: data?['role'] == 'admin' ? UserRole.admin : UserRole.user,
      );
    } catch (_) {
      profile = UserProfile(
        id: user.uid,
        displayName: 'Usuario',
        role: UserRole.user,
      );
    }
    _profileSubscription = ref.snapshots().listen(
      (snapshot) {
        if (generation != _generation) return;
        final data = snapshot.data();
        profile = UserProfile(
          id: user.uid,
          displayName: data?['displayName'] as String? ?? 'Usuario',
          role: data?['role'] == 'admin' ? UserRole.admin : UserRole.user,
        );
        _changes.add(profile);
        notifyListeners();
      },
      onError: (Object error) {
        profile = UserProfile(
          id: user.uid,
          displayName: 'Usuario',
          role: UserRole.user,
        );
        _changes.add(profile);
        notifyListeners();
      },
    );
    notifyListeners();
  }

  @override
  Future<UserProfile?> signIn(String email, String password) async {
    await client.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await _sync(client.currentUser);
    return profile;
  }

  Future<void> register(String name, String email, String password) async {
    final credential = await client.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await credential.user!.updateDisplayName(name.trim());
    await db.collection('users').doc(credential.user!.uid).set({
      'displayName': name.trim(),
      'email': email.trim(),
      'role': 'user',
    });
  }

  Future<void> updateName(String name) async {
    if (uid == null) throw StateError('Inicia sesión para editar tu perfil.');
    await db.collection('users').doc(uid).update({'displayName': name.trim()});
    await client.currentUser!.updateDisplayName(name.trim());
  }

  Future<void> resetPassword(String email) =>
      client.sendPasswordResetEmail(email: email.trim());

  @override
  Future<void> signOut() {
    PublicationPhotoService.instance.clearRecovery();
    return client.signOut();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _profileSubscription?.cancel();
    _changes.close();
    super.dispose();
  }
}
