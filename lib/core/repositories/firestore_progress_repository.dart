import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/progress.dart';
import 'progress_repository.dart';

/// Cloud progress storage (PRD §32). Persists the full [UserProgress] under
/// `users/{uid}`, so progress survives reinstall and syncs across devices once
/// the user signs in with the same account.
///
/// V1 stores progress as a single document for simplicity. Splitting into the
/// `lessonProgress` / `quizResults` sub-collections from PRD §32 is a drop-in
/// refinement that does not change this interface.
class FirestoreProgressRepository implements ProgressRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection('users').doc(uid);

  @override
  Future<UserProgress> load(String uid) async {
    final snap = await _doc(uid).get();
    final data = snap.data();
    if (data == null) return const UserProgress();
    final progress = data['progress'];
    if (progress is Map<String, dynamic>) {
      return UserProgress.fromJson(progress);
    }
    return const UserProgress();
  }

  @override
  Future<void> save(String uid, UserProgress progress) async {
    await _doc(uid).set({
      'progress': progress.toJson(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
