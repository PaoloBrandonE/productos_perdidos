import 'package:cloud_firestore/cloud_firestore.dart';
import '../../modules/admin/announcements/models/announcement.dart';
import '../../modules/admin/errors/models/error_report.dart';
import '../../domain/models/publication.dart';

/// Administrative persistence and aggregate queries, kept outside page widgets.
class FirestoreAdminRepository {
  FirestoreAdminRepository(this.db);
  final FirebaseFirestore db;

  Future<List<Announcement>> announcements({bool publicOnly = false}) async {
    Query<Map<String, dynamic>> query = db.collection('announcements');
    if (publicOnly) query = query.where('published', isEqualTo: true);
    final result = await query
        .orderBy('publishedAt', descending: true)
        .limit(publicOnly ? 10 : 50)
        .get();
    return result.docs
        .map(
          (doc) => Announcement(
            id: doc.id,
            title: doc.data()['title'] as String,
            body: doc.data()['body'] as String,
            publishedAt: (doc.data()['publishedAt'] as Timestamp).toDate(),
          ),
        )
        .toList();
  }

  Future<void> saveAnnouncement({
    String? id,
    required String title,
    required String body,
    DateTime? publishedAt,
  }) =>
      (id == null
              ? db.collection('announcements').doc()
              : db.collection('announcements').doc(id))
          .set({
            'title': title,
            'body': body,
            'published': true,
            'publishedAt': Timestamp.fromDate(publishedAt ?? DateTime.now()),
          });
  Future<void> deleteAnnouncement(String id) =>
      db.collection('announcements').doc(id).delete();
  Future<List<int>> counts() async => Future.wait(
    PublicationStatus.values.map(
      (status) async =>
          (await db
                  .collection('publications')
                  .where('status', isEqualTo: status.name)
                  .count()
                  .get())
              .count ??
          0,
    ),
  );
  Future<List<ErrorReport>> reports() async {
    final result = await db
        .collection('error_reports')
        .orderBy('occurredAt', descending: true)
        .limit(50)
        .get();
    return result.docs
        .map(
          (doc) => ErrorReport(
            id: doc.id,
            summary: doc.data()['summary'] as String,
            occurredAt: (doc.data()['occurredAt'] as Timestamp).toDate(),
            reviewed: doc.data()['reviewed'] as bool,
          ),
        )
        .toList();
  }

  Future<void> reviewError(String id) =>
      db.collection('error_reports').doc(id).update({'reviewed': true});
}
