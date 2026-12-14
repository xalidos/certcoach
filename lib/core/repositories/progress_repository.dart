import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/cert_catalog.dart';
import '../models/progress.dart';

/// Progress Engine storage abstraction (PRD §34). Local impl keeps the app
/// fully functional offline; the Firestore impl (commented stub below) maps
/// onto users/{uid}/... sub-collections without touching callers.
///
/// Progress is kept separately per certification. AZ-900 keeps its original
/// storage location so existing progress is not lost.
abstract class ProgressRepository {
  Future<UserProgress> load(String uid,
      {String certificationId = defaultCertificationId});
  Future<void> save(String uid, UserProgress progress,
      {String certificationId = defaultCertificationId});
}

/// Suffix appended to storage keys/fields for a certification; empty for the
/// default certification.
String progressSuffix(String certificationId) =>
    certificationId == defaultCertificationId
        ? ''
        : '_${certificationId.replaceAll('-', '_')}';

class LocalProgressRepository implements ProgressRepository {
  String _key(String uid, String certificationId) =>
      'progress_$uid${progressSuffix(certificationId)}';

  @override
  Future<UserProgress> load(String uid,
      {String certificationId = defaultCertificationId}) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(uid, certificationId));
    if (raw == null) return const UserProgress();
    return UserProgress.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  @override
  Future<void> save(String uid, UserProgress progress,
      {String certificationId = defaultCertificationId}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key(uid, certificationId), jsonEncode(progress.toJson()));
  }
}

// ---------------------------------------------------------------------------
// FUTURE: FirestoreProgressRepository (PRD Phase 1 acceptance criteria)
//
// class FirestoreProgressRepository implements ProgressRepository {
//   // users/{uid}/lessonProgress/{lessonId}
//   // users/{uid}/quizResults/{resultId}
//   // users/{uid} -> profile, streak, xp, lastStudyDate
//   // Guarantees progress survives app reinstall once Firebase is configured.
// }
// ---------------------------------------------------------------------------
