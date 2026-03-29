import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthController extends GetxController {
  final _auth = FirebaseAuth.instance;
  final _google = GoogleSignIn();

  // ── State ──────────────────────────────────────────────
  final RxBool isLoading = false.obs;
  final RxBool obscurePassword = true.obs;
  final RxString errorMessage = ''.obs;

  // ── Current user stream ────────────────────────────────
  User? get currentUser => _auth.currentUser;
  bool get isLoggedIn => currentUser != null;

  @override
  void onInit() {
    super.onInit();
    // Listen to auth state changes
    _auth.authStateChanges().listen((user) {
      if (user != null) {
        Get.offAllNamed('/home');
      }
    });
  }

  // ── Google Sign-In ─────────────────────────────────────
  Future<void> signInWithGoogle() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final googleUser = await _google.signIn();
      if (googleUser == null) {
        // User cancelled
        isLoading.value = false;
        return;
      }
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      await _auth.signInWithCredential(credential);
      // Navigation handled by authStateChanges listener
    } on FirebaseAuthException catch (e) {
      errorMessage.value = _friendlyError(e.code);
    } catch (e) {
      errorMessage.value = 'Something went wrong. Try again.';
    } finally {
      isLoading.value = false;
    }
  }

  // ── Email Sign-In ──────────────────────────────────────
  Future<void> signInWithEmail(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      errorMessage.value = 'Please fill in all fields.';
      return;
    }
    isLoading.value = true;
    errorMessage.value = '';
    try {
      await _auth.signInWithEmailAndPassword(
          email: email.trim(), password: password);
    } on FirebaseAuthException catch (e) {
      errorMessage.value = _friendlyError(e.code);
    } finally {
      isLoading.value = false;
    }
  }

  // ── Email Register ─────────────────────────────────────
  Future<void> registerWithEmail(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      errorMessage.value = 'Please fill in all fields.';
      return;
    }
    if (password.length < 6) {
      errorMessage.value = 'Password must be at least 6 characters.';
      return;
    }
    isLoading.value = true;
    errorMessage.value = '';
    try {
      await _auth.createUserWithEmailAndPassword(
          email: email.trim(), password: password);
    } on FirebaseAuthException catch (e) {
      errorMessage.value = _friendlyError(e.code);
    } finally {
      isLoading.value = false;
    }
  }

  // ── Sign Out ───────────────────────────────────────────
  Future<void> signOut() async {
    await _google.signOut();
    await _auth.signOut();
    Get.offAllNamed('/login');
  }

  // ── Toggle password visibility ─────────────────────────
  void togglePassword() => obscurePassword.value = !obscurePassword.value;

  // ── Human-readable errors ──────────────────────────────
  String _friendlyError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Wrong password. Try again.';
      case 'email-already-in-use':
        return 'Email already registered. Try logging in.';
      case 'invalid-email':
        return 'Invalid email address.';
      case 'weak-password':
        return 'Password is too weak.';
      case 'network-request-failed':
        return 'No internet connection.';
      case 'too-many-requests':
        return 'Too many attempts. Try again later.';
      default:
        return 'Authentication failed. Try again.';
    }
  }
}