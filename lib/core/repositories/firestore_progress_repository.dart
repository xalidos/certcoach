import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/cert_catalog.dart';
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

  /// AZ-900 uses the original `progress` field; other certifications get
  /// their own field (e.g. `progress_cpsa_f`) on the same user document.
  String _field(String certificationId) =>
      'progress${progressSuffix(certificationId)}';

  @override
  Future<UserProgress> load(String uid,
      {String certificationId = defaultCertificationId}) async {
    final snap = await _doc(uid).get();
    final data = snap.data();
    if (data == null) return const UserProgress();
    final progress = data[_field(certificationId)];
    if (progress is Map<String, dynamic>) {
      return UserProgress.fromJson(progress);
    }
    return const UserProgress();
  }

  @override
  Future<void> save(String uid, UserProgress progress,
      {String certificationId = defaultCertificationId}) async {
    await _doc(uid).set({
      _field(certificationId): progress.toJson(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
