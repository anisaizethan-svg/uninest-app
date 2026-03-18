import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/listing_model.dart';

class FirestoreListingService {
  FirestoreListingService({FirebaseFirestore? firestore})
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
      _instance?.collection('listings');

  Stream<List<ListingModel>> watchListings() {
    final collection = _collection;
    if (collection == null) {
      return Stream.value(const <ListingModel>[]);
    }

    return collection.orderBy('createdAt', descending: true).snapshots().map((
      snapshot,
    ) {
      return snapshot.docs
          .map(
            (doc) => ListingModel.fromMap(
              doc.data(),
            ).copyWith(id: doc.id, isFavorite: false),
          )
          .toList();
    });
  }

  Future<void> seedListingsIfEmpty(List<ListingModel> seedData) async {
    final collection = _collection;
    if (collection == null || seedData.isEmpty) return;

    final existing = await collection.limit(1).get();
    if (existing.docs.isNotEmpty) return;

    final batch = _instance!.batch();
    for (final listing in seedData) {
      batch.set(collection.doc(listing.id), {
        ...listing.toFirestoreMap(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }

  Future<void> createListing(ListingModel listing) async {
    final collection = _collection;
    if (collection == null) return;

    await collection.doc(listing.id).set({
      ...listing.toFirestoreMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateListing(ListingModel listing) async {
    final collection = _collection;
    if (collection == null) return;

    await collection.doc(listing.id).set({
      ...listing.toFirestoreMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> deleteListing(String id) async {
    final collection = _collection;
    if (collection == null) return;
    await collection.doc(id).delete();
  }
}
