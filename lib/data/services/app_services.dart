import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../config/firebase_config.dart';
import '../repositories/firestore_publication_repository.dart';
import '../repositories/firestore_admin_repository.dart';
import 'firebase_auth_service.dart';
import 'publication_photo_service.dart';

/// Composition root: initialize once; feature code consumes shared adapters.
class AppServices {
  AppServices(this.db, this.auth, this.publications)
    : admin = FirestoreAdminRepository(db);
  static AppServices? current;
  final FirebaseFirestore db;
  final FirestoreAdminRepository admin;
  final FirebaseAuthService auth;
  final FirestorePublicationRepository publications;

  Future<void> report(String summary) async {
    if (auth.uid == null) return;
    try {
      await db.collection('error_reports').add({
        'authorId': auth.uid,
        'summary': summary,
        'occurredAt': FieldValue.serverTimestamp(),
        'reviewed': false,
      });
    } catch (_) {
      // Telemetry must never break the user's operation or recurse.
    }
  }

  static Future<void> initialize() async {
    FirebaseConfig.requireConfiguration();
    await Firebase.initializeApp(options: FirebaseConfig.options);
    final db = FirebaseFirestore.instance;
    final identity = FirebaseAuth.instance;
    db.settings = const Settings(persistenceEnabled: false);
    if (FirebaseConfig.emulatorHost.isNotEmpty) {
      db.useFirestoreEmulator(FirebaseConfig.emulatorHost, 8080);
      await identity.useAuthEmulator(FirebaseConfig.emulatorHost, 9099);
    }

    final auth = FirebaseAuthService(identity, db);
    await auth.start();
    await PublicationPhotoService.instance.recoverPending();
    current = AppServices(db, auth, FirestorePublicationRepository(db));
  }
}
