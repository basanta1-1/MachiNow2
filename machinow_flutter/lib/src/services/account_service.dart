import 'dart:async';

/// Why a sign-in didn't work, in words the screen can show.
enum SignInProblem { cancelled, wrongPassword, emailInUse, weakPassword, badEmail, network, other }

class SignInException implements Exception {
  const SignInException(this.problem);
  final SignInProblem problem;

  @override
  String toString() => 'SignInException($problem)';
}

/// The signed-in person, as the rest of the app sees it.
///
/// Customers start as anonymous guests (they never have to sign in). Owners
/// and the admin sign in with Google or email so only they can change a shop.
abstract interface class AccountService {
  /// Stable id of this person, guest or not. Null only before start-up.
  String? get uid;

  /// Null for guests.
  String? get email;

  /// 'Google' or 'email' for a real account, null for a guest.
  String? get provider;

  /// True when the email is on the MachiNow team list.
  bool get isAdmin;

  /// A short, plain description of the last team check, shown small in
  /// Settings so a missing admin section can be explained (e.g. "not on the
  /// team list" means the rules don't name this email).
  String get adminStatus;

  /// Fires whenever the person signs in or out.
  Stream<void> get changes;

  Future<void> signInWithGoogle();

  Future<void> signInWithEmail(String email, String password, {required bool createAccount});

  /// Back to being an anonymous guest.
  Future<void> signOut();
}
