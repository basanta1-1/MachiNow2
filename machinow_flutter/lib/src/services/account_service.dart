import 'dart:async';

/// Why a sign-in didn't work, in words the screen can show.
enum SignInProblem {
  cancelled,
  differentAccount,
  wrongPassword,
  emailInUse,
  weakPassword,
  badEmail,
  network,
  other,
}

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

  /// 'Google', 'Apple' or 'email' for a real account, null for a guest.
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

  /// True where Sign in with Apple is offered: the iPhone and Mac apps. The
  /// App Store asks for it next to Google (guideline 4.8).
  bool get offersApple;

  Future<void> signInWithApple();

  Future<void> signInWithEmail(String email, String password, {required bool createAccount});

  /// Back to being an anonymous guest.
  Future<void> signOut();

  /// Deletes the signed-in account for good: its shop, shop photos, post
  /// photos, posts, check photos and insights, then the sign-in itself, and
  /// goes back to being a guest. Asks the person to confirm who they are first
  /// ([password] for email accounts, a Google window otherwise).
  /// Throws [SignInException] when that check fails.
  Future<void> deleteAccount({String? password});
}
