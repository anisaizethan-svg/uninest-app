import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/roommate_post_model.dart';

class FirestoreRoommateService {
  FirestoreRoommateService({FirebaseFirestore? firestore})
    : _firestore = firestore;

  final FirebaseFirestore? _firestore;

  FirebaseFirestore? get _instance {
    if (_firestore != null) {
      return _firestore;
    }

    try {
      return FirebaseFirestore.instance;
    } on FirebaseException {
      return null;
    }
  }

  CollectionReference<Map<String, dynamic>>? get _collection =>
      _instance?.collection('roommates');

  Stream<List<RoommatePostModel>> watchRoommates() {
    final collection = _collection;
    if (collection == null) {
      return Stream.value(const <RoommatePostModel>[]);
    }

    return collection.orderBy('createdAt', descending: true).snapshots().map((
      snapshot,
    ) {
      return snapshot.docs
          .map(
            (doc) => RoommatePostModel.fromMap(
              doc.data(),
            ).copyWith(id: doc.id, isFavorite: false),
          )
          .toList();
    });
  }

  Future<void> seedRoommatesIfEmpty(List<RoommatePostModel> seedData) async {
    final collection = _collection;
    if (collection == null || seedData.isEmpty) return;

    final existing = await collection.limit(1).get();
    if (existing.docs.isNotEmpty) return;

    final batch = _instance!.batch();
    for (final post in seedData) {
      batch.set(collection.doc(post.id), {
        ...post.toFirestoreMap(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }

  Future<void> createPost(RoommatePostModel post) async {
    final collection = _collection;
    if (collection == null) return;

    await collection.doc(post.id).set({
      ...post.toFirestoreMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updatePost(RoommatePostModel post) async {
    final collection = _collection;
    if (collection == null) return;

    await collection.doc(post.id).set({
      ...post.toFirestoreMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> deletePost(String id) async {
    final collection = _collection;
    if (collection == null) return;
    await collection.doc(id).delete();
  }
}
