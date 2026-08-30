import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final _notes = FirebaseFirestore.instance.collection('notes');

  Stream<QuerySnapshot<Map<String, dynamic>>> getNotes() =>
      _notes.orderBy('createdAt', descending: true).snapshots();

  Future<void> addNote({
    required String title,
    required String content,
  }) async {
    await _notes.add({
      'title': title.trim(),
      'content': content.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteNote(String id) => _notes.doc(id).delete();
}
