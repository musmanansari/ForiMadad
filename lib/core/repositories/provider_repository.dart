import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/service_provider.dart';

/// All Firestore reads/writes for the `providers` collection.
///
/// Providers are added manually (console / admin SDK) — this repository is
/// read-only from the app's perspective.
class ProviderRepository {
  final FirebaseFirestore _db;

  ProviderRepository(this._db);

  static const String collectionName = 'providers';

  /// Live list of providers whose `skills` array contains [categoryId]
  /// (Firestore `array-contains` query, ordered by rating).
  Stream<ServiceProvider?> watchById(String id) {
    return _db.collection(collectionName).doc(id).snapshots().map((doc) {
      final data = doc.data();
      if (data == null) return null;
      return ServiceProvider.fromDoc(doc.id, data);
    });
  }

  Stream<List<ServiceProvider>> watchByCategory(String categoryId) {
    return _db
        .collection(collectionName)
        .where('skills', arrayContains: categoryId)
        .orderBy('rating', descending: true)
        .snapshots()
        .map((snapshot) {
      final List<ServiceProvider> list = _mapQuerySnapshot(snapshot);
      list.sort(
            (a, b) => b.recommendationScore.compareTo(a.recommendationScore),
      );
      return list;
    });
  }
  /// Live list of all providers, best rated first.
  Stream<List<ServiceProvider>> watchAll({int limit = 100}) {
    return _db
        .collection(collectionName)
        .orderBy('rating', descending: true)
        .limit(limit)
        .snapshots()
        .map(_mapQuerySnapshot);
  }

  /// One-shot fetch of all providers (used by Search).
  Future<List<ServiceProvider>> fetchAll() async {
    final QuerySnapshot<Map<String, dynamic>> snapshot =
    await _db.collection(collectionName).get();

    final List<ServiceProvider> result = <ServiceProvider>[];
    for (final doc in snapshot.docs) {
      try {
        result.add(_mapDocument(doc));
      } catch (e) {
        debugPrint('BAD PROVIDER DOC ${doc.id} (${doc.data()['name']}): $e');
      }
    }
    return result;
  }

  /// Fetches specific providers by document id (used by Favorites).
  /// Chunked because Firestore `whereIn` is limited to 10 values.
  Future<List<ServiceProvider>> fetchByIds(List<String> ids) async {
    if (ids.isEmpty) return const <ServiceProvider>[];

    final List<ServiceProvider> results = <ServiceProvider>[];
    for (int i = 0; i < ids.length; i += 10) {
      final int end = (i + 10 > ids.length) ? ids.length : i + 10;
      final List<String> chunk = ids.sublist(i, end);
      final QuerySnapshot<Map<String, dynamic>> snapshot = await _db
          .collection(collectionName)
          .where(FieldPath.documentId, whereIn: chunk)
          .get();
      results.addAll(snapshot.docs.map(_mapDocument));
    }
    return results;
  }

  static List<ServiceProvider> _mapQuerySnapshot(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) {
    return snapshot.docs.map(_mapDocument).toList();
  }

  static ServiceProvider _mapDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return ServiceProvider.fromDoc(doc.id, doc.data());
  }
}
