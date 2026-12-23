import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/publication.dart';
import '../../domain/repositories/publication_repository.dart';

/// Firestore mapping and queries. Security is also enforced by firestore.rules.
class FirestorePublicationRepository implements PublicationRepository {
  FirestorePublicationRepository(this.db);
  final FirebaseFirestore db;
  CollectionReference<Map<String, dynamic>> get collection =>
      db.collection('publications');

  static Publication decode(String id, Map<String, dynamic> data) =>
      Publication(
        id: id,
        authorId: data['authorId'] as String,
        title: data['title'] as String,
        description: data['description'] as String,
        kind: PublicationKind.values.byName(data['kind'] as String),
        status: PublicationStatus.values.byName(data['status'] as String),
        createdAt: (data['createdAt'] as Timestamp).toDate(),
        place: data['place'] as String,
        category: data['category'] as String,
        contact: data['contact'] as String,
        imageBase64: data['imageBase64'] as String? ?? '',
      );

  static Map<String, dynamic> encode(Publication item) => {
    'authorId': item.authorId,
    'title': item.title,
    'description': item.description,
    'kind': item.kind.name,
    'status': item.status.name,
    'createdAt': Timestamp.fromDate(item.createdAt),
    'place': item.place,
    'category': item.category,
    'contact': item.contact,
    'imageBase64': item.imageBase64,
  };

  @override
  Future<List<Publication>> search({
    String? query,
    PublicationKind? kind,
  }) async {
    final snapshot = await collection
        .where('status', whereIn: ['approved', 'resolved'])
        .orderBy('createdAt', descending: true)
        .limit(60)
        .get();
    final text = query?.trim().toLowerCase() ?? '';
    return snapshot.docs
        .map((doc) => decode(doc.id, doc.data()))
        .where(
          (item) =>
              (kind == null || kind == item.kind) &&
              (text.isEmpty ||
                  '${item.title} ${item.description} ${item.place}'
                      .toLowerCase()
                      .contains(text)),
        )
        .toList();
  }

  @override
  Future<List<Publication>> history(String authorId) async {
    final snapshot = await collection
        .where('authorId', isEqualTo: authorId)
        .orderBy('createdAt', descending: true)
        .limit(100)
        .get();
    return snapshot.docs.map((doc) => decode(doc.id, doc.data())).toList();
  }

  Future<List<Publication>> reviewQueue() async {
    final snapshot = await collection
        .orderBy('createdAt', descending: true)
        .limit(100)
        .get();
    return snapshot.docs.map((doc) => decode(doc.id, doc.data())).toList();
  }

  @override
  Future<Publication?> findById(String id) async {
    final snapshot = await collection.doc(id).get();
    return snapshot.exists ? decode(snapshot.id, snapshot.data()!) : null;
  }

  @override
  Future<void> save(Publication item) =>
      collection.doc(item.id).set(encode(item));
  String newId() => collection.doc().id;

  @override
  Future<void> moderate(String id, PublicationStatus status) =>
      collection.doc(id).update({'status': status.name});

  Future<void> delete(String id) => collection.doc(id).delete();
}
