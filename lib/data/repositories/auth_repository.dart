import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../core/utils/validators.dart';

class AuthRepository {
  AuthRepository({
    FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
  }) : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
       _googleSignIn = googleSignIn ?? GoogleSignIn();

  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;

  Stream<User?> authStateChanges() => _firebaseAuth.authStateChanges();

  User? get currentUser => _firebaseAuth.currentUser;

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    if (!isInstitutionalEmail(normalized)) {
      throw Exception('Only @jihc.edu.kz emails are allowed.');
    }
    await _firebaseAuth.signInWithEmailAndPassword(
      email: normalized,
      password: password,
    );
  }

  Future<void> registerWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    if (!isInstitutionalEmail(normalized)) {
      throw Exception('Only @jihc.edu.kz emails can create accounts.');
    }
    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: normalized,
      password: password,
    );
    await credential.user?.updateDisplayName(name.trim());
    await credential.user?.sendEmailVerification();
  }

  Future<void> signInWithGoogle() async {
    final account = await _googleSignIn.signIn();
    if (account == null) {
      throw Exception('Google sign-in was cancelled.');
    }
    final auth = await account.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: auth.accessToken,
      idToken: auth.idToken,
    );
    final userCredential = await _firebaseAuth.signInWithCredential(credential);
    final email = userCredential.user?.email?.trim().toLowerCase() ?? '';
    if (!isInstitutionalEmail(email)) {
      await signOut();
      throw Exception('Only @jihc.edu.kz Google accounts are allowed.');
    }
  }

  Future<void> sendEmailVerification() async {
    await _firebaseAuth.currentUser?.sendEmailVerification();
  }

  Future<bool> reloadAndCheckVerification() async {
    await _firebaseAuth.currentUser?.reload();
    return _firebaseAuth.currentUser?.emailVerified ?? false;
  }

  bool isPasswordUser(User user) {
    return user.providerData.any(
      (UserInfo provider) => provider.providerId == 'password',
    );
  }

  Future<void> signOut() async {
    await Future.wait<void>(<Future<void>>[
      _firebaseAuth.signOut(),
      _googleSignIn.signOut(),
    ]);
  }
}
