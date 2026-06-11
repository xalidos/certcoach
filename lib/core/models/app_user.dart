/// Authenticated user. In V1 this is backed by a local profile; the same shape
/// maps directly onto a Firebase Auth user for the future Firebase repository.
class AppUser {
  final String uid;
  final String displayName;
  final String? email;

  const AppUser({
    required this.uid,
    required this.displayName,
    this.email,
  });

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'displayName': displayName,
        'email': email,
      };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        uid: json['uid'] as String,
        displayName: json['displayName'] as String? ?? 'Learner',
        email: json['email'] as String?,
      );
}
