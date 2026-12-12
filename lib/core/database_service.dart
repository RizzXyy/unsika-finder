import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/lost_item.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> saveUser({
    required String uid,
    required String name,
    required String email,
    String? phone,
    String? npm,
  }) async {
    await _db.collection('users').doc(uid).set({
      'uid': uid,
      'name': name,
      'email': email,
      if (phone != null) 'phone': phone,
      if (npm != null) 'npm': npm,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<LostItem?> getItemById(String id) async {
    final doc = await _db.collection('items').doc(id).get();
    if (!doc.exists) return null;
    return LostItem.fromFirestore(doc);
  }

  Future<String> addItem(LostItem item) async {
    final docRef = await _db.collection('items').add(item.toFirestore());
    return docRef.id;
  }

  Stream<List<LostItem>> getAllItemsStream() async* {
    await for (final snap in _db
        .collection('items')
        .orderBy('createdAt', descending: true)
        .snapshots()) {
      yield snap.docs.map((doc) => LostItem.fromFirestore(doc)).toList();
    }
  }

Stream<List<LostItem>> getUserItemsStream(String userId) async* {
    await for (final snap in _db
        .collection('items')
        .where('userId', isEqualTo: userId)
        .snapshots()) {
      final items =
          snap.docs.map((doc) => LostItem.fromFirestore(doc)).toList();
      items.sort((a, b) => (b.createdAt ?? DateTime(2000))
          .compareTo(a.createdAt ?? DateTime(2000)));
      yield items;
    }
  }
  
  Future<void> markAsResolved(String itemId) async {
    await _db.collection('items').doc(itemId).update({'isResolved': true});
  }

  Future<void> deleteItem(String itemId) async {
    await _db.collection('items').doc(itemId).delete();
  }
}