import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_user.dart';

/// Auth abstraction. The app depends only on this interface, so swapping the
/// local impl for a Firebase Auth + Google Sign-In impl (PRD Phase 1) is a
/// one-line provider change — no UI or controller changes.
abstract class AuthRepository {
  Future<AppUser?> currentUser();
  Future<AppUser> signIn({String displayName});
  Future<void> signOut();
}

/// Default V1 implementation: persists a single profile locally so the app is
/// runnable today without Firebase configuration. Mirrors the
/// "login sonrası progress geri gəlir" acceptance criterion at the device level.
class LocalAuthRepository implements AuthRepository {
  static const _key = 'auth_user';

  @override
  Future<AppUser?> currentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return null;
    return AppUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  @override
  Future<AppUser> signIn({String displayName = 'Learner'}) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = await currentUser();
    final user = existing ??
        AppUser(
          uid: 'local-${DateTime.now().millisecondsSinceEpoch}',
          displayName: displayName,
        );
    await prefs.setString(_key, jsonEncode(user.toJson()));
    return user;
  }

  @override
  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}

// ---------------------------------------------------------------------------
// FUTURE: FirebaseAuthRepository (PRD Phase 1)
//
// class FirebaseAuthRepository implements AuthRepository {
//   // Wire firebase_auth + google_sign_in here. Map User -> AppUser.
//   // Requires: `flutterfire configure` to generate firebase_options.dart,
//   //           then Firebase.initializeApp(...) in main().
// }
// ---------------------------------------------------------------------------
