// ============================================================
//  CampusFlow – Complete Flutter App (single-file edition)
//  All screens, models, services, and widgets in main.dart
// ============================================================

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

// ─── Firebase options (replace with your own from google-services.json) ────
// Run: flutterfire configure  →  generates firebase_options.dart
// Then import it here instead.
// For this single-file demo we use a placeholder – the app will work once
// you replace these values with your real Firebase project config.
// Firebase options are kept here so the app stays self-contained in main.dart.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'CampusFlow is configured for Android in this repository.',
      );
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        throw UnsupportedError(
          'CampusFlow Firebase options are currently available for Android only.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDqzWpLY2UU2rq94r2KCwrnwSUS7fo4MoY',
    appId: '1:1074994249802:android:38d7b49614ac57e3fb26b3',
    messagingSenderId: '1074994249802',
    projectId: 'flutter-campusos',
    storageBucket: 'flutter-campusos.firebasestorage.app',
  );
}

// ════════════════════════════════════════════════════════════
//  ENTRY POINT
// ════════════════════════════════════════════════════════════

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const CampusFlowApp());
}

extension _DurationMs on int {
  Duration get ms => Duration(milliseconds: this);
}

extension _AnimateCompat on Widget {
  _AnimatedEntry animate({Duration? delay}) {
    return _AnimatedEntry(child: this, delay: delay ?? Duration.zero);
  }
}

class _AnimatedEntry extends StatelessWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;
  final Curve curve;
  final bool fade;
  final double slideXBegin;
  final double slideXEnd;
  final double slideYBegin;
  final double slideYEnd;
  final Offset scaleBegin;

  const _AnimatedEntry({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 300),
    this.curve = Curves.easeOut,
    this.fade = false,
    this.slideXBegin = 0,
    this.slideXEnd = 0,
    this.slideYBegin = 0,
    this.slideYEnd = 0,
    this.scaleBegin = const Offset(1, 1),
  });

  _AnimatedEntry fadeIn({
    Duration? delay,
    Duration? duration,
    Curve curve = Curves.easeOut,
  }) {
    return _copyWith(
      fade: true,
      delay: delay ?? this.delay,
      duration: duration ?? this.duration,
      curve: curve,
    );
  }

  _AnimatedEntry slideX({
    double begin = 0,
    double end = 0,
    Duration? delay,
    Duration? duration,
    Curve curve = Curves.easeOut,
  }) {
    return _copyWith(
      slideXBegin: begin,
      slideXEnd: end,
      delay: delay ?? this.delay,
      duration: duration ?? this.duration,
      curve: curve,
    );
  }

  _AnimatedEntry slideY({
    double begin = 0,
    double end = 0,
    Duration? delay,
    Duration? duration,
    Curve curve = Curves.easeOut,
  }) {
    return _copyWith(
      slideYBegin: begin,
      slideYEnd: end,
      delay: delay ?? this.delay,
      duration: duration ?? this.duration,
      curve: curve,
    );
  }

  _AnimatedEntry scale({
    Offset begin = const Offset(1, 1),
    Duration? delay,
    Duration? duration,
    Curve curve = Curves.easeOut,
  }) {
    return _copyWith(
      scaleBegin: begin,
      delay: delay ?? this.delay,
      duration: duration ?? this.duration,
      curve: curve,
    );
  }

  _AnimatedEntry _copyWith({
    Widget? child,
    Duration? delay,
    Duration? duration,
    Curve? curve,
    bool? fade,
    double? slideXBegin,
    double? slideXEnd,
    double? slideYBegin,
    double? slideYEnd,
    Offset? scaleBegin,
  }) {
    return _AnimatedEntry(
      child: child ?? this.child,
      delay: delay ?? this.delay,
      duration: duration ?? this.duration,
      curve: curve ?? this.curve,
      fade: fade ?? this.fade,
      slideXBegin: slideXBegin ?? this.slideXBegin,
      slideXEnd: slideXEnd ?? this.slideXEnd,
      slideYBegin: slideYBegin ?? this.slideYBegin,
      slideYEnd: slideYEnd ?? this.slideYEnd,
      scaleBegin: scaleBegin ?? this.scaleBegin,
    );
  }

  @override
  Widget build(BuildContext context) {
    return _AnimatedEntryPlayer(
      child: child,
      delay: delay,
      duration: duration,
      curve: curve,
      fade: fade,
      slideXBegin: slideXBegin,
      slideXEnd: slideXEnd,
      slideYBegin: slideYBegin,
      slideYEnd: slideYEnd,
      scaleBegin: scaleBegin,
    );
  }
}

class _AnimatedEntryPlayer extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;
  final Curve curve;
  final bool fade;
  final double slideXBegin;
  final double slideXEnd;
  final double slideYBegin;
  final double slideYEnd;
  final Offset scaleBegin;

  const _AnimatedEntryPlayer({
    required this.child,
    required this.delay,
    required this.duration,
    required this.curve,
    required this.fade,
    required this.slideXBegin,
    required this.slideXEnd,
    required this.slideYBegin,
    required this.slideYEnd,
    required this.scaleBegin,
  });

  @override
  State<_AnimatedEntryPlayer> createState() => _AnimatedEntryPlayerState();
}

class _AnimatedEntryPlayerState extends State<_AnimatedEntryPlayer> {
  Timer? _timer;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    if (widget.delay == Duration.zero) {
      _visible = true;
    } else {
      _timer = Timer(widget.delay, () {
        if (mounted) {
          setState(() => _visible = true);
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: widget.duration,
      curve: widget.curve,
      tween: Tween<double>(begin: 0, end: _visible ? 1 : 0),
      child: widget.child,
      builder: (context, value, child) {
        final opacity = widget.fade ? value : 1.0;
        final dx = _lerp(widget.slideXBegin, widget.slideXEnd, value) * 24;
        final dy = _lerp(widget.slideYBegin, widget.slideYEnd, value) * 24;
        final sx = _lerp(widget.scaleBegin.dx, 1, value);
        final sy = _lerp(widget.scaleBegin.dy, 1, value);

        return Opacity(
          opacity: opacity,
          child: Transform.translate(
            offset: Offset(dx, dy),
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.diagonal3Values(sx, sy, 1),
              child: child,
            ),
          ),
        );
      },
    );
  }

  double _lerp(double begin, double end, double t) {
    return begin + (end - begin) * t;
  }
}

// ════════════════════════════════════════════════════════════
//  CONSTANTS
// ════════════════════════════════════════════════════════════

class K {
  K._();
  static const brandAsset = 'assets/icons/app_icon.png';
  static const allowedDomain = '@jihc.edu.kz';
  static const institution = 'Jambyl Innovation High College';
  static const colUsers = 'users';
  static const colRequests = 'requests';
  static const colNotifications = 'notifications';

  static const roleParent = 'Parent';
  static const roleStudent = 'Student';
  static const roleAccountant = 'Accountant';
  static const roleLibrarian = 'Librarian';
  static const roleVP = 'Vice Principal';

  static const statusRequested = 'Requested';
  static const statusAccepted = 'Accepted';
  static const statusDeclined = 'Declined';

  static const lessonExcuseType = 'Lesson Excuse Request';
  static const studentSupportType = 'Student Support Request';

  static const notifRequestReceived = 'request_received';
  static const notifAccepted = 'accepted';
  static const notifDeclined = 'declined';
  static const notifAnnouncement = 'announcement';

  static const staffRoles = <String>[roleAccountant, roleLibrarian, roleVP];
}

String normalizedRoleKey(String? role) {
  switch (role) {
    case K.roleParent:
    case 'parent':
      return 'parent';
    case K.roleStudent:
    case 'student':
      return 'student';
    case K.roleAccountant:
    case 'accountant':
      return 'accountant';
    case K.roleLibrarian:
    case 'librarian':
      return 'librarian';
    case K.roleVP:
    case 'vice_principal':
      return 'vice_principal';
    default:
      return (role ?? '').trim().toLowerCase();
  }
}

List<String> roleAliases(String role) {
  switch (normalizedRoleKey(role)) {
    case 'parent':
      return const [K.roleParent, 'parent'];
    case 'student':
      return const [K.roleStudent, 'student'];
    case 'accountant':
      return const [K.roleAccountant, 'accountant'];
    case 'librarian':
      return const [K.roleLibrarian, 'librarian'];
    case 'vice_principal':
      return const [K.roleVP, 'vice_principal'];
    default:
      return [role];
  }
}

bool rolesMatch(String? a, String? b) {
  return normalizedRoleKey(a) == normalizedRoleKey(b);
}

// ════════════════════════════════════════════════════════════
//  COLORS
// ════════════════════════════════════════════════════════════

class AC {
  AC._();
  static const primary = Color(0xFF0F172A);
  static const secondary = Color(0xFF2563EB);
  static const background = Color(0xFFF8FAFC);
  static const surface = Color(0xFFFFFFFF);
  static const success = Color(0xFF22C55E);
  static const error = Color(0xFFEF4444);
  static const warning = Color(0xFFF59E0B);
  static const g100 = Color(0xFFF1F5F9);
  static const g200 = Color(0xFFE2E8F0);
  static const g300 = Color(0xFFCBD5E1);
  static const g400 = Color(0xFF94A3B8);
  static const g500 = Color(0xFF64748B);
  static const g600 = Color(0xFF475569);
  static const g700 = Color(0xFF334155);
  static const g800 = Color(0xFF1E293B);
  static const darkSurf = Color(0xFF1E293B);
  static const darkCard = Color(0xFF334155);
}

// ════════════════════════════════════════════════════════════
//  THEME
// ════════════════════════════════════════════════════════════

ThemeData _buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final fg = dark ? Colors.white : AC.primary;

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    scaffoldBackgroundColor: dark ? AC.primary : AC.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AC.secondary,
      brightness: brightness,
      primary: AC.secondary,
      surface: dark ? AC.darkSurf : AC.surface,
      background: dark ? AC.primary : AC.background,
      error: AC.error,
    ),
    textTheme: GoogleFonts.plusJakartaSansTextTheme().apply(
      bodyColor: fg,
      displayColor: fg,
    ),
    appBarTheme: AppBarTheme(
      elevation: 0,
      backgroundColor: dark ? AC.darkSurf : AC.surface,
      foregroundColor: fg,
      titleTextStyle: GoogleFonts.plusJakartaSans(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: fg,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: dark ? AC.darkSurf : AC.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? AC.darkCard : AC.g100,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: dark ? AC.g700 : AC.g200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AC.secondary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AC.error),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AC.secondary,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: GoogleFonts.plusJakartaSans(
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: BorderSide(color: dark ? AC.g600 : AC.g300),
        textStyle: GoogleFonts.plusJakartaSans(
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: dark ? AC.darkSurf : AC.surface,
      selectedItemColor: AC.secondary,
      unselectedItemColor: dark ? AC.g500 : AC.g400,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),
    dividerTheme: DividerThemeData(
      color: dark ? AC.g700 : AC.g200,
      thickness: 1,
    ),
  );
}

// ════════════════════════════════════════════════════════════
//  MODELS
// ════════════════════════════════════════════════════════════

class UserModel {
  final String uid, name, email, role, institution;
  final String? avatar;
  final DateTime createdAt;
  final bool needsRole;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    required this.institution,
    this.avatar,
    required this.createdAt,
    this.needsRole = false,
  });

  factory UserModel.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      name: d['name'] ?? '',
      email: d['email'] ?? '',
      role: d['role'] ?? '',
      institution: d['institution'] ?? '',
      avatar: d['avatar'],
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      needsRole: d['needsRoleSelection'] ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
    'uid': uid,
    'name': name,
    'email': email,
    'role': role,
    'institution': institution,
    'avatar': avatar,
    'createdAt': Timestamp.fromDate(createdAt),
    'needsRoleSelection': needsRole,
  };

  bool get isParent => normalizedRoleKey(role) == 'parent';
  bool get isStudent => normalizedRoleKey(role) == 'student';
  bool get isStaff =>
      K.staffRoles.any((staffRole) => rolesMatch(role, staffRole));
  bool get usesLearnerDashboard => isParent || isStudent;
  bool get canCreateRequests => isParent || isStudent;
  bool get canCreateLessonRequests => isParent;
  bool get canCreateStudentRequests => isStudent;
}

class RequestModel {
  final String id, studentId, studentName, studentEmail, type, status;
  final String requesterRole;
  final String? targetRole;
  final String? childName;
  final DateTime? absenceDate;
  final String? notes, adminNote, handledByRole;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const RequestModel({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.studentEmail,
    required this.type,
    required this.status,
    required this.requesterRole,
    this.targetRole,
    this.childName,
    this.absenceDate,
    this.notes,
    this.adminNote,
    this.handledByRole,
    required this.createdAt,
    this.updatedAt,
  });

  factory RequestModel.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    final childName = d['childName'] as String?;
    final type = d['type'] ?? '';
    return RequestModel(
      id: doc.id,
      studentId: d['studentId'] ?? '',
      studentName: d['studentName'] ?? '',
      studentEmail: d['studentEmail'] ?? '',
      type: type,
      status: d['status'] ?? K.statusRequested,
      requesterRole:
          d['requesterRole'] ??
          ((childName != null && childName.trim().isNotEmpty)
              ? K.roleParent
              : K.roleStudent),
      targetRole:
          d['targetRole'] ?? (type == K.lessonExcuseType ? K.roleVP : null),
      childName: childName,
      absenceDate: (d['absenceDate'] as Timestamp?)?.toDate(),
      notes: d['notes'],
      adminNote: d['adminNote'],
      handledByRole: d['handledByRole'],
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (d['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
    'studentId': studentId,
    'studentName': studentName,
    'studentEmail': studentEmail,
    'type': type,
    'status': status,
    'requesterRole': requesterRole,
    'targetRole': targetRole,
    'childName': childName,
    'absenceDate': absenceDate != null
        ? Timestamp.fromDate(absenceDate!)
        : null,
    'notes': notes,
    'adminNote': adminNote,
    'handledByRole': handledByRole,
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
  };

  bool get isPending => status == K.statusRequested;
  bool get isAccepted => status == K.statusAccepted;
  bool get isDeclined => status == K.statusDeclined;
  bool get isParentLessonRequest =>
      rolesMatch(requesterRole, K.roleParent) || type == K.lessonExcuseType;
  bool get isStudentStaffRequest =>
      rolesMatch(requesterRole, K.roleStudent) && targetRole != null;
}

class NotifModel {
  final String id, userId, title, message, type;
  final bool isRead;
  final DateTime createdAt;

  const NotifModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    required this.createdAt,
  });

  factory NotifModel.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return NotifModel(
      id: doc.id,
      userId: d['userId'] ?? '',
      title: d['title'] ?? '',
      message: d['message'] ?? '',
      type: d['type'] ?? 'general',
      isRead: d['isRead'] ?? false,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

class College {
  final String id, name;
  final bool available;
  final String city;
  const College(this.id, this.name, this.city, {this.available = false});
}

// ════════════════════════════════════════════════════════════
//  SERVICES
// ════════════════════════════════════════════════════════════

class AuthService {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;
  final _google = GoogleSignIn();

  Stream<User?> get state => _auth.authStateChanges();
  User? get current => _auth.currentUser;

  bool validEmail(String e) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(e.trim());

  bool isInstitutionalEmail(String e) =>
      e.toLowerCase().trim().endsWith(K.allowedDomain);

  bool requiresInstitutionalEmail(String role) => role != K.roleParent;

  Future<void> signInEmail(String email, String password) async {
    if (!validEmail(email)) throw 'Enter a valid email address.';
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _map(e.code);
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    if (!validEmail(email)) throw 'Enter a valid email address.';
    if (requiresInstitutionalEmail(role) && !isInstitutionalEmail(email)) {
      throw 'Students and staff must use a @jihc.edu.kz email.';
    }
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await cred.user?.updateDisplayName(name);
      await cred.user?.sendEmailVerification();
      await _db.collection(K.colUsers).doc(cred.user!.uid).set({
        'uid': cred.user!.uid,
        'name': name,
        'email': email.trim(),
        'role': role,
        'institution': K.institution,
        'avatar': null,
        'createdAt': FieldValue.serverTimestamp(),
        'needsRoleSelection': false,
      });
    } on FirebaseAuthException catch (e) {
      throw _map(e.code);
    }
  }

  Future<void> signInGoogle() async {
    try {
      final gUser = await _google.signIn();
      if (gUser == null) return;
      final gAuth = await gUser.authentication;
      final cred = GoogleAuthProvider.credential(
        accessToken: gAuth.accessToken,
        idToken: gAuth.idToken,
      );
      final uc = await _auth.signInWithCredential(cred);
      final doc = await _db.collection(K.colUsers).doc(uc.user!.uid).get();
      if (!doc.exists) {
        await _db.collection(K.colUsers).doc(uc.user!.uid).set({
          'uid': uc.user!.uid,
          'name': gUser.displayName ?? gUser.email,
          'email': gUser.email,
          'role': '',
          'institution': K.institution,
          'avatar': gUser.photoUrl,
          'createdAt': FieldValue.serverTimestamp(),
          'needsRoleSelection': true,
        });
      }
    } on PlatformException catch (e) {
      final message = e.message ?? '';
      if (e.code == 'sign_in_failed' && message.contains('10')) {
        throw 'Google sign-in is not configured for Android yet. Add this app\'s SHA-1 and SHA-256 in Firebase Authentication, then download a new android/app/google-services.json.';
      }
      throw 'Google sign-in failed. Please try again.';
    } on FirebaseAuthException catch (e) {
      throw _map(e.code);
    }
  }

  Future<void> updateRole(String uid, String role) => _db
      .collection(K.colUsers)
      .doc(uid)
      .update({'role': role, 'needsRoleSelection': false});

  Stream<UserModel?> streamUser(String uid) => _db
      .collection(K.colUsers)
      .doc(uid)
      .snapshots()
      .map((d) => d.exists ? UserModel.fromDoc(d) : null);

  Future<void> resetPassword(String email) async {
    if (!validEmail(email)) throw 'Enter a valid email address.';
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw _map(e.code);
    }
  }

  Future<void> signOut() async {
    await Future.wait([_auth.signOut(), _google.signOut()]);
  }

  String _map(String code) => switch (code) {
    'user-not-found' => 'No account found with this email.',
    'wrong-password' => 'Incorrect password.',
    'email-already-in-use' => 'An account already exists with this email.',
    'weak-password' => 'Password must be at least 6 characters.',
    'too-many-requests' => 'Too many attempts. Try again later.',
    'invalid-credential' => 'Invalid credentials. Please try again.',
    _ => 'Authentication failed. Please try again.',
  };
}

class RequestService {
  final _db = FirebaseFirestore.instance;
  final _notif = NotifService();

  Future<void> createParentLessonRequest({
    required UserModel requester,
    required String childName,
    required DateTime absenceDate,
    String? notes,
  }) async {
    if (!requester.isParent) {
      throw 'Only parent accounts can submit lesson excuse requests.';
    }
    final doc = _db.collection(K.colRequests).doc();
    final createdAt = Timestamp.now();
    await doc.set({
      'studentId': requester.uid,
      'studentName': requester.name,
      'studentEmail': requester.email,
      'requesterRole': requester.role,
      'targetRole': K.roleVP,
      'type': K.lessonExcuseType,
      'status': K.statusRequested,
      'childName': childName.trim(),
      'absenceDate': Timestamp.fromDate(absenceDate),
      'notes': notes,
      'adminNote': null,
      'handledByRole': null,
      'createdAt': createdAt,
      'updatedAt': null,
    });
    await _notif.createForRole(
      role: K.roleVP,
      title: 'New parent lesson request',
      message:
          '${requester.name} submitted a lesson excuse request for ${childName.trim()}.',
      type: K.notifRequestReceived,
    );
  }

  Future<void> createStudentRequest({
    required UserModel requester,
    required String targetRole,
    required String subject,
    required String notes,
  }) async {
    if (!requester.isStudent) {
      throw 'Only student accounts can send requests to staff.';
    }
    if (!K.staffRoles.contains(targetRole)) {
      throw 'Choose a valid staff recipient.';
    }
    final cleanSubject = subject.trim();
    final cleanNotes = notes.trim();
    if (cleanSubject.length < 3) {
      throw 'Enter a short request title.';
    }
    if (cleanNotes.length < 5) {
      throw 'Add a few details so staff know how to help.';
    }

    final doc = _db.collection(K.colRequests).doc();
    await doc.set({
      'studentId': requester.uid,
      'studentName': requester.name,
      'studentEmail': requester.email,
      'requesterRole': requester.role,
      'targetRole': targetRole,
      'type': cleanSubject,
      'status': K.statusRequested,
      'childName': null,
      'absenceDate': null,
      'notes': cleanNotes,
      'adminNote': null,
      'handledByRole': null,
      'createdAt': Timestamp.now(),
      'updatedAt': null,
    });
    await _notif.createForRole(
      role: targetRole,
      title: 'New student request',
      message:
          '${requester.name} sent a request to $targetRole: $cleanSubject.',
      type: K.notifRequestReceived,
    );
  }

  Stream<List<RequestModel>> streamMine(String uid) => _db
      .collection(K.colRequests)
      .where('studentId', isEqualTo: uid)
      .snapshots()
      .map(_sortRequests);

  Stream<List<RequestModel>> streamAll() =>
      _db.collection(K.colRequests).snapshots().map(_sortRequests);

  Stream<List<RequestModel>> streamForStaff(UserModel user) =>
      _db.collection(K.colRequests).snapshots().map((snap) {
        final all = _sortRequests(snap);
        return all
            .where((req) => rolesMatch(req.targetRole, user.role))
            .toList();
      });

  Future<void> updateStatus({
    required RequestModel req,
    required String newStatus,
    required String handledByRole,
    String? adminNote,
  }) async {
    await _db.collection(K.colRequests).doc(req.id).update({
      'status': newStatus,
      'adminNote': adminNote,
      'handledByRole': handledByRole,
      'updatedAt': Timestamp.now(),
    });
    final accepted = newStatus == K.statusAccepted;
    final targetName = req.isParentLessonRequest
        ? 'lesson excuse request'
        : 'request "${req.type}"';
    await _notif.create(
      userId: req.studentId,
      title: accepted ? 'Request accepted' : 'Request declined',
      message: accepted
          ? '${req.targetRole ?? handledByRole} accepted your $targetName.'
          : '${req.targetRole ?? handledByRole} declined your $targetName.${adminNote != null && adminNote.isNotEmpty ? ' Reason: $adminNote' : ''}',
      type: accepted ? K.notifAccepted : K.notifDeclined,
    );
  }

  Future<void> delete(String id) =>
      _db.collection(K.colRequests).doc(id).delete();

  List<RequestModel> _sortRequests(QuerySnapshot snap) {
    final requests = snap.docs.map(RequestModel.fromDoc).toList();
    requests.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return requests;
  }
}

class NotifService {
  final _db = FirebaseFirestore.instance;

  Future<void> create({
    required String userId,
    required String title,
    required String message,
    required String type,
  }) async {
    final doc = _db.collection(K.colNotifications).doc();
    await doc.set({
      'userId': userId,
      'title': title,
      'message': message,
      'type': type,
      'isRead': false,
      'createdAt': Timestamp.now(),
    });
  }

  Future<void> createForRole({
    required String role,
    required String title,
    required String message,
    required String type,
  }) async {
    final recipients = await _db
        .collection(K.colUsers)
        .where('role', whereIn: roleAliases(role))
        .get();
    if (recipients.docs.isEmpty) {
      return;
    }

    final batch = _db.batch();
    final createdAt = Timestamp.now();
    for (final userDoc in recipients.docs) {
      final doc = _db.collection(K.colNotifications).doc();
      batch.set(doc, {
        'userId': userDoc.id,
        'title': title,
        'message': message,
        'type': type,
        'isRead': false,
        'createdAt': createdAt,
      });
    }
    await batch.commit();
  }

  Stream<List<NotifModel>> stream(String uid) => _db
      .collection(K.colNotifications)
      .where('userId', isEqualTo: uid)
      .snapshots()
      .map((s) {
        final items = s.docs.map(NotifModel.fromDoc).toList();
        items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return items;
      });

  Stream<int> unreadCount(String uid) => _db
      .collection(K.colNotifications)
      .where('userId', isEqualTo: uid)
      .snapshots()
      .map(
        (s) => s.docs
            .where((d) => (d.data() as Map<String, dynamic>)['isRead'] == false)
            .length,
      );

  Future<void> markRead(String id) =>
      _db.collection(K.colNotifications).doc(id).update({'isRead': true});

  Future<void> markAllRead(String uid) async {
    final batch = _db.batch();
    final snap = await _db
        .collection(K.colNotifications)
        .where('userId', isEqualTo: uid)
        .get();
    for (final d in snap.docs) {
      final data = d.data() as Map<String, dynamic>;
      if (data['isRead'] == false) {
        batch.update(d.reference, {'isRead': true});
      }
    }
    await batch.commit();
  }
}

// ════════════════════════════════════════════════════════════
//  APP STATE  (simple InheritedWidget – no external packages)
// ════════════════════════════════════════════════════════════

class AppState extends ChangeNotifier {
  final _auth = AuthService();
  final _reqSvc = RequestService();
  final _notSvc = NotifService();

  User? _fbUser;
  UserModel? _user;
  bool _dark = false;
  String? _selectedCollege;

  StreamSubscription<User?>? _authSub;
  StreamSubscription? _userSub;

  AuthService get authSvc => _auth;
  RequestService get reqSvc => _reqSvc;
  NotifService get notSvc => _notSvc;
  User? get fbUser => _fbUser;
  UserModel? get user => _user;
  bool get dark => _dark;
  String? get college => _selectedCollege;

  AppState() {
    _authSub = _auth.state.listen((u) {
      _fbUser = u;
      _userSub?.cancel();
      if (u != null) {
        _userSub = _auth.streamUser(u.uid).listen((m) {
          _user = m;
          notifyListeners();
        });
      } else {
        _user = null;
        notifyListeners();
      }
    });
  }

  void toggleDark() {
    _dark = !_dark;
    notifyListeners();
  }

  void setCollege(String? id) {
    _selectedCollege = id;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _userSub?.cancel();
    super.dispose();
  }
}

// ════════════════════════════════════════════════════════════
//  ROOT APP
// ════════════════════════════════════════════════════════════

class CampusFlowApp extends StatefulWidget {
  const CampusFlowApp({super.key});
  @override
  State<CampusFlowApp> createState() => _CampusFlowAppState();
}

class _CampusFlowAppState extends State<CampusFlowApp> {
  final _state = AppState();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (_, __) => MaterialApp(
        title: 'CampusFlow',
        debugShowCheckedModeBanner: false,
        theme: _buildTheme(Brightness.light),
        darkTheme: _buildTheme(Brightness.dark),
        themeMode: _state.dark ? ThemeMode.dark : ThemeMode.light,
        home: _RootNavigator(state: _state),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════
//  ROOT NAVIGATOR  (replaces GoRouter for single-file)
// ════════════════════════════════════════════════════════════

class _RootNavigator extends StatefulWidget {
  final AppState state;
  const _RootNavigator({required this.state});
  @override
  State<_RootNavigator> createState() => _RootNavigatorState();
}

class _RootNavigatorState extends State<_RootNavigator> {
  bool _splashDone = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2400), () {
      if (mounted) setState(() => _splashDone = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    if (!_splashDone) return SplashScreen(dark: s.dark);

    final fb = s.fbUser;
    final u = s.user;

    // Not logged in
    if (fb == null) {
      if (s.college == null) return CollegeSelectionScreen(state: s);
      return LoginScreen(state: s);
    }

    // Logged in but no role yet
    if (u == null || u.role.isEmpty) return RoleSelectionScreen(state: s);

    // Role assigned
    if (u.usesLearnerDashboard) return StudentDashboard(state: s);
    return AdminDashboard(state: s);
  }
}

// ════════════════════════════════════════════════════════════
//  REUSABLE WIDGETS
// ════════════════════════════════════════════════════════════

class StatusBadge extends StatelessWidget {
  final String status;
  const StatusBadge(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    final c = status == K.statusAccepted
        ? AC.success
        : status == K.statusDeclined
        ? AC.error
        : AC.warning;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.withOpacity(.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: c, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            status,
            style: TextStyle(
              color: c,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class UserAvatar extends StatelessWidget {
  final String name;
  final String? photo;
  final double size;
  const UserAvatar({super.key, required this.name, this.photo, this.size = 40});

  @override
  Widget build(BuildContext context) {
    if (photo != null && photo!.isNotEmpty) {
      return CircleAvatar(
        radius: size / 2,
        backgroundImage: NetworkImage(photo!),
      );
    }
    final init = name
        .split(' ')
        .map((e) => e.isEmpty ? '' : e[0])
        .take(2)
        .join()
        .toUpperCase();
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: AC.secondary,
      child: Text(
        init,
        style: TextStyle(
          color: Colors.white,
          fontSize: size * .34,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class AppLoading extends StatelessWidget {
  final String? msg;
  const AppLoading({super.key, this.msg});
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CircularProgressIndicator(color: AC.secondary, strokeWidth: 2.5),
        if (msg != null) ...[
          const SizedBox(height: 14),
          Text(msg!, style: const TextStyle(color: AC.g500, fontSize: 13)),
        ],
      ],
    ),
  );
}

class BrandMark extends StatelessWidget {
  final double size;
  final double radius;
  final bool elevated;
  const BrandMark({
    super.key,
    this.size = 44,
    this.radius = 14,
    this.elevated = false,
  });

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      boxShadow: elevated
          ? [
              BoxShadow(
                color: AC.secondary.withOpacity(.22),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ]
          : null,
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.asset(K.brandAsset, fit: BoxFit.cover),
    ),
  );
}

class EmptyMsg extends StatelessWidget {
  final IconData icon;
  final String title, sub;
  final String? btnLabel;
  final VoidCallback? onBtn;
  const EmptyMsg({
    super.key,
    required this.icon,
    required this.title,
    required this.sub,
    this.btnLabel,
    this.onBtn,
  });

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AC.secondary.withOpacity(.09),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 44, color: AC.secondary),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            sub,
            style: const TextStyle(color: AC.g500, fontSize: 13),
            textAlign: TextAlign.center,
          ),
          if (btnLabel != null && onBtn != null) ...[
            const SizedBox(height: 22),
            SizedBox(
              width: 200,
              child: ElevatedButton(onPressed: onBtn, child: Text(btnLabel!)),
            ),
          ],
        ],
      ),
    ),
  ).animate().fadeIn(duration: 350.ms);
}

class AsyncStateError extends StatelessWidget {
  final String title;
  final Object error;
  const AsyncStateError({super.key, required this.title, required this.error});

  @override
  Widget build(BuildContext context) => EmptyMsg(
    icon: Icons.sync_problem_rounded,
    title: title,
    sub: 'Something went wrong while loading data. ${error.toString()}',
  );
}

String? validateEmailInput(String? value, {bool institutionalOnly = false}) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Email is required';
  final isValid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  if (!isValid) return 'Enter a valid email address';
  if (institutionalOnly && !email.toLowerCase().endsWith(K.allowedDomain)) {
    return 'Use your @jihc.edu.kz email for this role';
  }
  return null;
}

void showSnack(BuildContext ctx, String msg, {bool error = false}) {
  ScaffoldMessenger.of(ctx).showSnackBar(
    SnackBar(
      content: Text(msg),
      backgroundColor: error ? AC.error : AC.success,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.all(14),
    ),
  );
}

// ════════════════════════════════════════════════════════════
//  SPLASH SCREEN
// ════════════════════════════════════════════════════════════

class SplashScreen extends StatelessWidget {
  final bool dark;
  const SplashScreen({super.key, required this.dark});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AC.primary,
    body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const BrandMark(size: 104, radius: 30, elevated: true)
              .animate()
              .fadeIn(duration: 500.ms)
              .scale(
                begin: const Offset(.5, .5),
                duration: 600.ms,
                curve: Curves.elasticOut,
              ),

          const SizedBox(height: 28),

          const Text(
                'CampusFlow',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                ),
              )
              .animate()
              .fadeIn(delay: 300.ms, duration: 450.ms)
              .slideY(begin: .3, end: 0, delay: 300.ms),

          const SizedBox(height: 6),
          Text(
            'Digital Campus for Kazakhstan',
            style: TextStyle(
              color: Colors.white.withOpacity(.55),
              fontSize: 13,
            ),
          ).animate().fadeIn(delay: 500.ms),

          const SizedBox(height: 70),
          SizedBox(
            width: 48,
            child: LinearProgressIndicator(
              backgroundColor: Colors.white.withOpacity(.1),
              color: AC.secondary,
              borderRadius: BorderRadius.circular(4),
            ),
          ).animate().fadeIn(delay: 800.ms),
        ],
      ),
    ),
  );
}

// ════════════════════════════════════════════════════════════
//  COLLEGE SELECTION
// ════════════════════════════════════════════════════════════

final _colleges = [
  College('jihc', 'Jambyl Innovation High College', 'Taraz', available: true),
  College('parasat', 'Parasat College', 'Almaty'),
  College('bolashaq', 'Bolashaq College', 'Karaganda'),
  College('apc', 'Almaty Polytechnic College', 'Almaty'),
  College('kilc', 'Kazakhstan International Linguistic College', 'Almaty'),
  College('urban', 'Urban College', 'Astana'),
  College('innovative', 'Innovative College', 'Shymkent'),
  College('zhans', 'Zhansugurov College', 'Taldykorgan'),
];

class CollegeSelectionScreen extends StatefulWidget {
  final AppState state;
  const CollegeSelectionScreen({super.key, required this.state});
  @override
  State<CollegeSelectionScreen> createState() => _CollegeSelectionState();
}

class _CollegeSelectionState extends State<CollegeSelectionScreen> {
  final _ctrl = TextEditingController();
  List<College> _list = _colleges;

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(
      () => setState(() {
        final q = _ctrl.text.toLowerCase();
        _list = _colleges
            .where(
              (c) =>
                  c.name.toLowerCase().contains(q) ||
                  c.city.toLowerCase().contains(q),
            )
            .toList();
      }),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _pick(College c) {
    if (!c.available) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AC.secondary.withOpacity(.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.rocket_launch_rounded,
                  color: AC.secondary,
                  size: 38,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Coming Soon!',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              Text(
                'CampusFlow support for ${c.name} is coming soon.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AC.g500,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 22),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Got it'),
              ),
              const SizedBox(height: 4),
            ],
          ),
        ),
      );
      return;
    }
    widget.state.setCollege(c.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              padding: EdgeInsets.fromLTRB(
                24,
                MediaQuery.of(context).padding.top + 32,
                24,
                32,
              ),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AC.primary, Color(0xFF1E3A6E)],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const BrandMark(size: 42, radius: 12),
                      const SizedBox(width: 10),
                      const Text(
                        'CampusFlow',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ).animate().fadeIn(duration: 350.ms),
                  const SizedBox(height: 30),
                  const Text(
                    'Select your\ncollege',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                      letterSpacing: -.5,
                    ),
                  ).animate().fadeIn(delay: 100.ms).slideX(begin: -.15, end: 0),
                  const SizedBox(height: 6),
                  Text(
                    'Choose your institution to get started',
                    style: TextStyle(
                      color: Colors.white.withOpacity(.6),
                      fontSize: 14,
                    ),
                  ).animate().fadeIn(delay: 200.ms),
                  const SizedBox(height: 24),
                  // Search bar
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(.1),
                          blurRadius: 20,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _ctrl,
                      style: const TextStyle(color: AC.primary, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Search your college',
                        hintStyle: const TextStyle(color: AC.g400),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: AC.g400,
                        ),
                        suffixIcon: _ctrl.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(
                                  Icons.close_rounded,
                                  color: AC.g400,
                                ),
                                onPressed: _ctrl.clear,
                              )
                            : null,
                        filled: false,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                    ),
                  ).animate().fadeIn(delay: 300.ms).slideY(begin: .15, end: 0),
                ],
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.all(18),
            sliver: _list.isEmpty
                ? const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.only(top: 40),
                      child: Center(
                        child: Text(
                          'No colleges found',
                          style: TextStyle(color: AC.g400, fontSize: 15),
                        ),
                      ),
                    ),
                  )
                : SliverList(
                    delegate: SliverChildBuilderDelegate((ctx, i) {
                      final c = _list[i];
                      return GestureDetector(
                            onTap: () => _pick(c),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.only(bottom: 11),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: c.available
                                      ? AC.secondary.withOpacity(.3)
                                      : AC.g200,
                                  width: c.available ? 1.5 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 50,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      color: c.available
                                          ? AC.secondary.withOpacity(.1)
                                          : AC.g100,
                                      borderRadius: BorderRadius.circular(13),
                                    ),
                                    child: Icon(
                                      Icons.account_balance_rounded,
                                      color: c.available
                                          ? AC.secondary
                                          : AC.g400,
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          c.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.location_on_rounded,
                                              size: 11,
                                              color: AC.g400,
                                            ),
                                            const SizedBox(width: 2),
                                            Text(
                                              c.city,
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: AC.g400,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  c.available
                                      ? Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AC.success.withOpacity(.1),
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                          ),
                                          child: const Text(
                                            'Available',
                                            style: TextStyle(
                                              color: AC.success,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        )
                                      : const Icon(
                                          Icons.chevron_right_rounded,
                                          color: AC.g300,
                                        ),
                                ],
                              ),
                            ),
                          )
                          .animate()
                          .fadeIn(
                            delay: Duration(milliseconds: 40 * i),
                            duration: 280.ms,
                          )
                          .slideX(
                            begin: .05,
                            end: 0,
                            delay: Duration(milliseconds: 40 * i),
                          );
                    }, childCount: _list.length),
                  ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════
//  LOGIN SCREEN
// ════════════════════════════════════════════════════════════

class LoginScreen extends StatefulWidget {
  final AppState state;
  const LoginScreen({super.key, required this.state});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _hide = true, _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await widget.state.authSvc.signInEmail(_email.text, _pass.text);
    } catch (e) {
      if (mounted) showSnack(context, e.toString(), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _google() async {
    setState(() => _busy = true);
    try {
      await widget.state.authSvc.signInGoogle();
    } catch (e) {
      if (mounted) showSnack(context, e.toString(), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header gradient
            Container(
              height: 260,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AC.primary, Color(0xFF1E3A6E)],
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconButton(
                        onPressed: () => widget.state.setCollege(null),
                        icon: const Icon(
                          Icons.arrow_back_ios_rounded,
                          color: Colors.white,
                        ),
                        padding: EdgeInsets.zero,
                      ),
                      const Row(
                        children: [
                          BrandMark(size: 40, radius: 12),
                          SizedBox(width: 10),
                          Text(
                            'CampusFlow',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      const Text(
                        'Welcome back',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -.5,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Sign in to continue with your parent, student, or staff account',
                        style: TextStyle(
                          color: Colors.white.withOpacity(.6),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ).animate().fadeIn(duration: 350.ms),

            Padding(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    _lbl('Email Address'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      decoration: const InputDecoration(
                        hintText: 'name@example.com',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: validateEmailInput,
                    ),
                    const SizedBox(height: 18),
                    _lbl('Password'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _pass,
                      obscureText: _hide,
                      decoration: InputDecoration(
                        hintText: 'Enter your password',
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _hide
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () => setState(() => _hide = !_hide),
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty)
                          return 'Password is required';
                        if (v.length < 6) return 'At least 6 characters';
                        return null;
                      },
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ForgotPasswordScreen(state: widget.state),
                          ),
                        ),
                        child: const Text(
                          'Forgot password?',
                          style: TextStyle(color: AC.secondary),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _busy ? null : _signIn,
                        child: _busy
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Sign In'),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(child: Divider(color: AC.g200)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Text(
                            'or continue with',
                            style: TextStyle(color: AC.g400, fontSize: 12),
                          ),
                        ),
                        Expanded(child: Divider(color: AC.g200)),
                      ],
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _busy ? null : _google,
                        icon: const Icon(
                          Icons.g_mobiledata,
                          color: Colors.red,
                          size: 22,
                        ),
                        label: const Text('Continue with Google'),
                      ),
                    ),
                    const SizedBox(height: 28),
                    Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            "Don't have an account? ",
                            style: TextStyle(color: AC.g500, fontSize: 13),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    RegisterScreen(state: widget.state),
                              ),
                            ),
                            child: const Text(
                              'Register',
                              style: TextStyle(
                                color: AC.secondary,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ).animate().fadeIn(delay: 200.ms).slideY(begin: .06, end: 0),
          ],
        ),
      ),
    );
  }

  Widget _lbl(String t) => Text(
    t,
    style: const TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: AC.g700,
    ),
  );
}

// ════════════════════════════════════════════════════════════
//  REGISTER SCREEN
// ════════════════════════════════════════════════════════════

class RegisterScreen extends StatefulWidget {
  final AppState state;
  const RegisterScreen({super.key, required this.state});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _conf = TextEditingController();
  String _role = '';
  bool _hide1 = true, _hide2 = true, _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    _conf.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_form.currentState!.validate()) return;
    if (_role.isEmpty) {
      showSnack(context, 'Please select your role.', error: true);
      return;
    }
    setState(() => _busy = true);
    try {
      await widget.state.authSvc.register(
        name: _name.text.trim(),
        email: _email.text.trim(),
        password: _pass.text,
        role: _role,
      );
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text('Verify Your Email'),
            content: Text(
              'A verification link was sent to ${_email.text}. '
              'Please verify before signing in.',
            ),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                child: const Text('Go to Login'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) showSnack(context, e.toString(), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const roles = [
      (
        K.roleParent,
        Icons.family_restroom_rounded,
        'Request lesson leave for your child',
      ),
      (K.roleStudent, Icons.school_rounded, 'View status & obhodnoi updates'),
      (
        K.roleAccountant,
        Icons.account_balance_wallet_rounded,
        'Manage financial clearances',
      ),
      (
        K.roleLibrarian,
        Icons.library_books_rounded,
        'Manage library clearances',
      ),
      (K.roleVP, Icons.admin_panel_settings_rounded, 'Full admin access'),
    ];

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(
                24,
                MediaQuery.of(context).padding.top + 16,
                24,
                28,
              ),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AC.primary, Color(0xFF1E3A6E)],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_ios_rounded,
                      color: Colors.white,
                    ),
                    padding: EdgeInsets.zero,
                  ),
                  const Row(
                    children: [
                      BrandMark(size: 40, radius: 12),
                      SizedBox(width: 10),
                      Text(
                        'CampusFlow',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Create account',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Create an account for your parent, student, or staff role',
                    style: TextStyle(
                      color: Colors.white.withOpacity(.6),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(),

            Padding(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _lbl('Full Name'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _name,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        hintText: 'Enter your full name',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                      validator: (v) => (v == null || v.trim().length < 2)
                          ? 'Enter your full name'
                          : null,
                    ),
                    const SizedBox(height: 18),
                    _lbl('Email Address'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      decoration: const InputDecoration(
                        hintText: 'name@example.com',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: (v) => validateEmailInput(
                        v,
                        institutionalOnly:
                            _role.isNotEmpty && _role != K.roleParent,
                      ),
                    ),
                    const SizedBox(height: 18),
                    _lbl('Select Your Role'),
                    const SizedBox(height: 10),
                    ...roles.map(
                      (r) => GestureDetector(
                        onTap: () => setState(() => _role = r.$1),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          margin: const EdgeInsets.only(bottom: 9),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _role == r.$1
                                ? AC.secondary.withOpacity(.07)
                                : AC.g100,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _role == r.$1 ? AC.secondary : AC.g200,
                              width: _role == r.$1 ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                r.$2,
                                color: _role == r.$1 ? AC.secondary : AC.g400,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      r.$1,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                        color: _role == r.$1
                                            ? AC.secondary
                                            : AC.primary,
                                      ),
                                    ),
                                    Text(
                                      r.$3,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AC.g500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (_role == r.$1)
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: AC.secondary,
                                  size: 18,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _lbl('Password'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _pass,
                      obscureText: _hide1,
                      decoration: InputDecoration(
                        hintText: 'Create a password',
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _hide1
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () => setState(() => _hide1 = !_hide1),
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Password required';
                        if (v.length < 6) return 'At least 6 characters';
                        return null;
                      },
                    ),
                    const SizedBox(height: 18),
                    _lbl('Confirm Password'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _conf,
                      obscureText: _hide2,
                      decoration: InputDecoration(
                        hintText: 'Re-enter your password',
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _hide2
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () => setState(() => _hide2 = !_hide2),
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty)
                          return 'Please confirm password';
                        if (v != _pass.text) return 'Passwords do not match';
                        return null;
                      },
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _busy ? null : _register,
                        child: _busy
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Create Account'),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Already have an account? ',
                            style: TextStyle(color: AC.g500, fontSize: 13),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: const Text(
                              'Sign In',
                              style: TextStyle(
                                color: AC.secondary,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ).animate().fadeIn(delay: 180.ms).slideY(begin: .05, end: 0),
          ],
        ),
      ),
    );
  }

  Widget _lbl(String t) => Text(
    t,
    style: const TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: AC.g700,
    ),
  );
}

// ════════════════════════════════════════════════════════════
//  FORGOT PASSWORD
// ════════════════════════════════════════════════════════════

class ForgotPasswordScreen extends StatefulWidget {
  final AppState state;
  const ForgotPasswordScreen({super.key, required this.state});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordState();
}

class _ForgotPasswordState extends State<ForgotPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _busy = false, _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await widget.state.authSvc.resetPassword(_email.text);
      if (mounted) setState(() => _sent = true);
    } catch (e) {
      if (mounted) showSnack(context, e.toString(), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Reset Password'),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_rounded),
        onPressed: () => Navigator.pop(context),
      ),
    ),
    body: Padding(
      padding: const EdgeInsets.all(24),
      child: _sent
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: AC.success.withOpacity(.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.mark_email_read_rounded,
                    color: AC.success,
                    size: 52,
                  ),
                ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
                const SizedBox(height: 24),
                const Text(
                  'Email Sent!',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                Text(
                  'We sent a reset link to ${_email.text}.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AC.g500,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Back to Login'),
                  ),
                ),
              ],
            )
          : Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AC.secondary.withOpacity(.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.lock_reset_rounded,
                      color: AC.secondary,
                      size: 38,
                    ),
                  ).animate().fadeIn(),
                  const SizedBox(height: 22),
                  const Text(
                    'Forgot your password?',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Enter the email you used for this account to receive a reset link.',
                    style: TextStyle(color: AC.g500, fontSize: 13, height: 1.5),
                  ),
                  const SizedBox(height: 28),
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      hintText: 'name@example.com',
                      prefixIcon: Icon(Icons.email_outlined),
                      labelText: 'Email Address',
                    ),
                    validator: validateEmailInput,
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _busy ? null : _send,
                      child: _busy
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text('Send Reset Link'),
                    ),
                  ),
                ],
              ),
            ),
    ),
  );
}

// ════════════════════════════════════════════════════════════
//  ROLE SELECTION
// ════════════════════════════════════════════════════════════

class RoleSelectionScreen extends StatefulWidget {
  final AppState state;
  const RoleSelectionScreen({super.key, required this.state});
  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionState();
}

class _RoleSelectionState extends State<RoleSelectionScreen> {
  String _role = '';
  bool _busy = false;

  final _roles = [
    (
      K.roleParent,
      Icons.family_restroom_rounded,
      'Submit lesson excuse requests for your child',
      const Color(0xFF0EA5A4),
    ),
    (
      K.roleStudent,
      Icons.school_rounded,
      'Send requests to staff and track replies',
      const Color(0xFF2563EB),
    ),
    (
      K.roleAccountant,
      Icons.account_balance_wallet_rounded,
      'Receive accounting requests from students',
      const Color(0xFF059669),
    ),
    (
      K.roleLibrarian,
      Icons.library_books_rounded,
      'Receive library requests from students',
      const Color(0xFFD97706),
    ),
    (
      K.roleVP,
      Icons.admin_panel_settings_rounded,
      'Review lesson excuses and vice principal requests',
      const Color(0xFF7C3AED),
    ),
  ];

  Future<void> _confirm() async {
    if (_role.isEmpty) {
      showSnack(context, 'Please select your role.', error: true);
      return;
    }
    setState(() => _busy = true);
    try {
      final uid = widget.state.fbUser!.uid;
      await widget.state.authSvc.updateRole(uid, _role);
    } catch (e) {
      if (mounted) showSnack(context, e.toString(), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Row(
              children: [
                const BrandMark(size: 44, radius: 13),
                const SizedBox(width: 10),
                const Text(
                  'CampusFlow',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
              ],
            ).animate().fadeIn(),
            const SizedBox(height: 36),
            const Text(
              'Who are you?',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                letterSpacing: -.5,
              ),
            ).animate().fadeIn(delay: 80.ms),
            const SizedBox(height: 6),
            const Text(
              'Select your role to personalise your experience and permissions.',
              style: TextStyle(color: AC.g500, fontSize: 14),
            ).animate().fadeIn(delay: 130.ms),
            const SizedBox(height: 28),
            Expanded(
              child: ListView.builder(
                itemCount: _roles.length,
                itemBuilder: (_, i) {
                  final r = _roles[i];
                  final sel = _role == r.$1;
                  return GestureDetector(
                        onTap: () => setState(() => _role = r.$1),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          margin: const EdgeInsets.only(bottom: 13),
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: sel ? r.$4.withOpacity(.07) : Colors.white,
                            borderRadius: BorderRadius.circular(17),
                            border: Border.all(
                              color: sel ? r.$4 : AC.g200,
                              width: sel ? 2 : 1,
                            ),
                            boxShadow: sel
                                ? [
                                    BoxShadow(
                                      color: r.$4.withOpacity(.14),
                                      blurRadius: 18,
                                      offset: const Offset(0, 4),
                                    ),
                                  ]
                                : [],
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: r.$4.withOpacity(sel ? .14 : .08),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(r.$2, color: r.$4, size: 26),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      r.$1,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                        color: sel ? r.$4 : AC.primary,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      r.$3,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AC.g500,
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: sel ? r.$4 : Colors.transparent,
                                  border: Border.all(
                                    color: sel ? r.$4 : AC.g300,
                                    width: 2,
                                  ),
                                ),
                                child: sel
                                    ? const Icon(
                                        Icons.check,
                                        color: Colors.white,
                                        size: 13,
                                      )
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      )
                      .animate()
                      .fadeIn(
                        delay: Duration(milliseconds: 180 + i * 70),
                        duration: 320.ms,
                      )
                      .slideY(
                        begin: .08,
                        end: 0,
                        delay: Duration(milliseconds: 180 + i * 70),
                      );
                },
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _busy ? null : _confirm,
                child: _busy
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text('Continue'),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: () => widget.state.authSvc.signOut(),
                child: const Text(
                  'Use a different account',
                  style: TextStyle(color: AC.g500, fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

// ════════════════════════════════════════════════════════════
//  STUDENT DASHBOARD
// ════════════════════════════════════════════════════════════

class StudentDashboard extends StatefulWidget {
  final AppState state;
  const StudentDashboard({super.key, required this.state});
  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final u = s.user!;
    final pages = [
      _StudentHome(state: s, user: u),
      _StudentRequests(state: s, user: u),
      _ObhodnoiScreen(user: u),
      _ProfilePage(state: s, user: u),
    ];

    return Scaffold(
      body: IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        onTap: (i) => setState(() => _tab = i),
        items: [
          _ni(Icons.home_rounded, Icons.home_outlined, 'Home'),
          _ni(
            Icons.description_rounded,
            Icons.description_outlined,
            'Requests',
          ),
          _ni(Icons.route_rounded, Icons.route_outlined, 'Obhodnoi'),
          _ni(Icons.person_rounded, Icons.person_outlined, 'Profile'),
        ],
      ),
    );
  }

  BottomNavigationBarItem _ni(IconData a, IconData ia, String l) =>
      BottomNavigationBarItem(icon: Icon(ia), activeIcon: Icon(a), label: l);
}

class _StudentHome extends StatelessWidget {
  final AppState state;
  final UserModel user;
  const _StudentHome({required this.state, required this.user});

  String _greet() {
    final h = DateTime.now().hour;
    if (h < 12) return 'morning';
    if (h < 17) return 'afternoon';
    return 'evening';
  }

  @override
  Widget build(BuildContext context) {
    final canCreate = user.canCreateRequests;
    final quickActionLabel = user.isParent ? 'Lesson Request' : 'New Request';
    final emptyRequestCopy = user.isParent
        ? 'Submit your first lesson excuse request'
        : 'Send your first request to the accountant, librarian, or vice principal.';
    return Scaffold(
      body: StreamBuilder<List<RequestModel>>(
        stream: state.reqSvc.streamMine(user.uid),
        builder: (_, snap) {
          if (snap.hasError) {
            return AsyncStateError(
              title: 'Unable to load requests',
              error: snap.error!,
            );
          }
          final reqs = snap.data ?? [];
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 200,
                pinned: true,
                backgroundColor: AC.primary,
                title: const Text(
                  'Home',
                  style: TextStyle(color: Colors.white),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AC.primary, Color(0xFF1E3A6E)],
                      ),
                    ),
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const BrandMark(size: 34, radius: 9),
                                    const SizedBox(width: 8),
                                    const Text(
                                      'CampusFlow',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ],
                                ),
                                StreamBuilder<int>(
                                  stream: state.notSvc.unreadCount(user.uid),
                                  builder: (_, s) => Stack(
                                    children: [
                                      IconButton(
                                        icon: const Icon(
                                          Icons.notifications_outlined,
                                          color: Colors.white,
                                        ),
                                        onPressed: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => NotificationsScreen(
                                              state: state,
                                              user: user,
                                            ),
                                          ),
                                        ),
                                      ),
                                      if ((s.data ?? 0) > 0)
                                        Positioned(
                                          right: 8,
                                          top: 8,
                                          child: Container(
                                            width: 15,
                                            height: 15,
                                            decoration: const BoxDecoration(
                                              color: AC.error,
                                              shape: BoxShape.circle,
                                            ),
                                            child: Text(
                                              '${s.data}',
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 9,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Text(
                              'Good ${_greet()}, 👋',
                              style: TextStyle(
                                color: Colors.white.withOpacity(.65),
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              user.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Stats
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
                  child: Row(
                    children: [
                      _Stat(
                        'Total',
                        '${reqs.length}',
                        Icons.inbox_rounded,
                        AC.secondary,
                      ),
                      const SizedBox(width: 10),
                      _Stat(
                        'Pending',
                        '${reqs.where((r) => r.isPending).length}',
                        Icons.hourglass_empty_rounded,
                        AC.warning,
                      ),
                      const SizedBox(width: 10),
                      _Stat(
                        'Done',
                        '${reqs.where((r) => r.isAccepted).length}',
                        Icons.check_circle_rounded,
                        AC.success,
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 350.ms),
              ),

              // Quick actions
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 22, 18, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Quick Actions',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _Action(
                              canCreate
                                  ? Icons.add_circle_rounded
                                  : Icons.lock_outline_rounded,
                              canCreate ? quickActionLabel : 'Unavailable',
                              AC.secondary,
                              canCreate
                                  ? () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => CreateRequestScreen(
                                          state: state,
                                          user: user,
                                        ),
                                      ),
                                    )
                                  : () => showSnack(
                                      context,
                                      'This account cannot create requests.',
                                      error: true,
                                    ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _Action(
                              Icons.route_rounded,
                              'Obhodnoi',
                              const Color(0xFF7C3AED),
                              () {},
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _Action(
                              Icons.notifications_rounded,
                              'Alerts',
                              AC.warning,
                              () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => NotificationsScreen(
                                    state: state,
                                    user: user,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 100.ms),
              ),

              // Recent requests
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 22, 18, 10),
                  child: const Text(
                    'Recent Requests',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ),
              ),

              reqs.isEmpty
                  ? SliverToBoxAdapter(
                      child: EmptyMsg(
                        icon: Icons.description_outlined,
                        title: 'No requests yet',
                        sub: canCreate
                            ? emptyRequestCopy
                            : 'Requests you can access will appear here.',
                        btnLabel: canCreate ? 'Create Request' : null,
                        onBtn: canCreate
                            ? () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => CreateRequestScreen(
                                    state: state,
                                    user: user,
                                  ),
                                ),
                              )
                            : null,
                      ),
                    )
                  : SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (ctx, i) => Padding(
                          padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
                          child: _ReqCard(
                            req: reqs[i],
                            state: state,
                            user: user,
                          ),
                        ),
                        childCount: reqs.take(5).length,
                      ),
                    ),

              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          );
        },
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _Stat(this.label, this.value, this.icon, this.color);

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      decoration: BoxDecoration(
        color: color.withOpacity(.08),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: color.withOpacity(.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 5),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(label, style: const TextStyle(fontSize: 10, color: AC.g500)),
        ],
      ),
    ),
  );
}

class _Action extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _Action(this.icon, this.label, this.color, this.onTap);

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: color.withOpacity(.08),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: color.withOpacity(.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}

// ─── Student Requests Tab ──────────────────────────────────────────────────

class _StudentRequests extends StatefulWidget {
  final AppState state;
  final UserModel user;
  const _StudentRequests({required this.state, required this.user});
  @override
  State<_StudentRequests> createState() => _StudentRequestsState();
}

class _StudentRequestsState extends State<_StudentRequests>
    with SingleTickerProviderStateMixin {
  late TabController _tc;
  @override
  void initState() {
    super.initState();
    _tc = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.user.isParent ? 'Lesson Requests' : 'My Requests'),
      bottom: TabBar(
        controller: _tc,
        tabs: const [
          Tab(text: 'All'),
          Tab(text: 'Pending'),
          Tab(text: 'Completed'),
        ],
      ),
      actions: widget.user.canCreateRequests
          ? [
              IconButton(
                icon: const Icon(Icons.add_rounded),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CreateRequestScreen(
                      state: widget.state,
                      user: widget.user,
                    ),
                  ),
                ),
              ),
            ]
          : null,
    ),
    body: StreamBuilder<List<RequestModel>>(
      stream: widget.state.reqSvc.streamMine(widget.user.uid),
      builder: (_, snap) {
        if (snap.hasError) {
          return AsyncStateError(
            title: 'Unable to load requests',
            error: snap.error!,
          );
        }
        final all = snap.data ?? [];
        final pend = all.where((r) => r.isPending).toList();
        final done = all.where((r) => !r.isPending).toList();
        return TabBarView(
          controller: _tc,
          children: [
            _ReqList(reqs: all, state: widget.state, user: widget.user),
            _ReqList(reqs: pend, state: widget.state, user: widget.user),
            _ReqList(reqs: done, state: widget.state, user: widget.user),
          ],
        );
      },
    ),
    floatingActionButton: widget.user.canCreateRequests
        ? FloatingActionButton.extended(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    CreateRequestScreen(state: widget.state, user: widget.user),
              ),
            ),
            backgroundColor: AC.secondary,
            icon: const Icon(Icons.add_rounded, color: Colors.white),
            label: const Text(
              'Create Request',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          )
        : null,
  );
}

class _ReqList extends StatelessWidget {
  final List<RequestModel> reqs;
  final AppState state;
  final UserModel user;
  const _ReqList({required this.reqs, required this.state, required this.user});

  @override
  Widget build(BuildContext context) {
    if (reqs.isEmpty)
      return EmptyMsg(
        icon: Icons.description_outlined,
        title: 'Nothing here',
        sub: user.isParent
            ? 'Your lesson excuse requests will appear here.'
            : 'Requests you send to staff will appear here with live status updates.',
      );
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: reqs.length,
      itemBuilder: (_, i) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: _ReqCard(req: reqs[i], state: state, user: user),
      ),
    );
  }
}

class _ReqCard extends StatelessWidget {
  final RequestModel req;
  final AppState state;
  final UserModel user;
  const _ReqCard({required this.req, required this.state, required this.user});

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(14),
    child: InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              RequestDetailScreen(req: req, state: state, user: user),
        ),
      ),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AC.g200),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AC.secondary.withOpacity(.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.fact_check_rounded,
                color: AC.secondary,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    req.type,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    req.childName != null && req.absenceDate != null
                        ? '${req.childName} • ${DateFormat('MMM d, yyyy').format(req.absenceDate!)}'
                        : DateFormat('MMM d, yyyy').format(req.createdAt),
                    style: const TextStyle(fontSize: 11, color: AC.g400),
                  ),
                ],
              ),
            ),
            StatusBadge(req.status),
          ],
        ),
      ),
    ),
  );
}

// ─── Obhodnoi Screen ─────────────────────────────────────────────────────

class _ObhodnoiScreen extends StatelessWidget {
  final UserModel user;
  const _ObhodnoiScreen({required this.user});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Digital Obhodnoi')),
    body: ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 18),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AC.secondary.withOpacity(.07),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: AC.secondary.withOpacity(.2)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                color: AC.secondary,
                size: 18,
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Complete all department clearances to get your obhodnoi approved.',
                  style: TextStyle(
                    color: AC.secondary,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
        _OCard(
          'Library',
          Icons.library_books_rounded,
          const Color(0xFFD97706),
          'Pending',
        ),
        _OCard(
          'Accounting',
          Icons.account_balance_wallet_rounded,
          const Color(0xFF059669),
          'Pending',
        ),
        _OCard(
          'Administration',
          Icons.admin_panel_settings_rounded,
          AC.secondary,
          'Pending',
        ),
      ],
    ),
  );
}

class _OCard extends StatelessWidget {
  final String dept, status;
  final IconData icon;
  final Color color;
  const _OCard(this.dept, this.icon, this.color, this.status);

  @override
  Widget build(BuildContext context) {
    final approved = status == 'Approved';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AC.g200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(.1),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dept,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                Text(
                  approved ? 'Clearance granted' : 'Awaiting approval',
                  style: TextStyle(
                    fontSize: 11,
                    color: approved ? AC.success : AC.g500,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
            decoration: BoxDecoration(
              color: (approved ? AC.success : AC.warning).withOpacity(.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              status,
              style: TextStyle(
                color: approved ? AC.success : AC.warning,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 280.ms);
  }
}

// ─── Profile Page ─────────────────────────────────────────────────────────

class _ProfilePage extends StatelessWidget {
  final AppState state;
  final UserModel user;
  const _ProfilePage({required this.state, required this.user});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Profile'),
      actions: [
        IconButton(
          icon: Icon(
            state.dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          ),
          onPressed: state.toggleDark,
        ),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Center(
          child: Column(
            children: [
              UserAvatar(name: user.name, photo: user.avatar, size: 76),
              const SizedBox(height: 12),
              Text(
                user.name,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                user.email,
                style: const TextStyle(color: AC.g500, fontSize: 12),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AC.secondary.withOpacity(.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  user.role,
                  style: const TextStyle(
                    color: AC.secondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _InfoRow(
          Icons.account_balance_rounded,
          'Institution',
          user.institution,
        ),
        _InfoRow(Icons.badge_rounded, 'Role', user.role),
        _InfoRow(
          Icons.calendar_today_rounded,
          'Joined',
          DateFormat('MMMM d, yyyy').format(user.createdAt),
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () => _confirmSignOut(context, state),
          icon: const Icon(Icons.logout_rounded, color: AC.error),
          label: const Text(
            'Sign Out',
            style: TextStyle(color: AC.error, fontWeight: FontWeight.w600),
          ),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AC.error),
          ),
        ),
      ],
    ),
  );

  Future<void> _confirmSignOut(BuildContext ctx, AppState s) async {
    final ok = await showDialog<bool>(
      context: ctx,
      builder: (_) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AC.error),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
    if (ok == true) await s.authSvc.signOut();
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _InfoRow(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AC.g200),
    ),
    child: Row(
      children: [
        Icon(icon, color: AC.secondary, size: 18),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 10, color: AC.g400)),
            const SizedBox(height: 1),
            Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ],
    ),
  );
}

// ════════════════════════════════════════════════════════════
//  CREATE REQUEST SCREEN
// ════════════════════════════════════════════════════════════

class CreateRequestScreen extends StatefulWidget {
  final AppState state;
  final UserModel user;
  const CreateRequestScreen({
    super.key,
    required this.state,
    required this.user,
  });
  @override
  State<CreateRequestScreen> createState() => _CreateRequestState();
}

class _CreateRequestState extends State<CreateRequestScreen> {
  final _childName = TextEditingController();
  final _subject = TextEditingController();
  final _notes = TextEditingController();
  DateTime? _absenceDate;
  String _targetRole = K.roleAccountant;
  bool _busy = false;

  @override
  void dispose() {
    _childName.dispose();
    _subject.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickAbsenceDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _absenceDate ?? now,
      firstDate: now.subtract(const Duration(days: 30)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _absenceDate = picked);
    }
  }

  Future<void> _submit() async {
    if (!widget.user.canCreateRequests) {
      showSnack(context, 'This account cannot submit requests.', error: true);
      return;
    }
    setState(() => _busy = true);
    try {
      if (widget.user.isParent) {
        if (_childName.text.trim().length < 2) {
          showSnack(context, 'Enter your child\'s name.', error: true);
          return;
        }
        if (_absenceDate == null) {
          showSnack(context, 'Please choose the absence date.', error: true);
          return;
        }
        await widget.state.reqSvc.createParentLessonRequest(
          requester: widget.user,
          childName: _childName.text.trim(),
          absenceDate: _absenceDate!,
          notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
        );
      } else {
        if (_subject.text.trim().length < 3) {
          showSnack(context, 'Enter a short request title.', error: true);
          return;
        }
        if (_notes.text.trim().length < 5) {
          showSnack(
            context,
            'Add a short message explaining what you need.',
            error: true,
          );
          return;
        }
        await widget.state.reqSvc.createStudentRequest(
          requester: widget.user,
          targetRole: _targetRole,
          subject: _subject.text.trim(),
          notes: _notes.text.trim(),
        );
      }
      if (mounted) {
        showSnack(
          context,
          widget.user.isParent
              ? 'Lesson excuse request submitted successfully.'
              : 'Your request was sent successfully.',
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) showSnack(context, e.toString(), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.user.isParent ? 'New Lesson Excuse' : 'New Student Request',
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_rounded),
        onPressed: () => Navigator.pop(context),
      ),
    ),
    body: !widget.user.canCreateRequests
        ? const EmptyMsg(
            icon: Icons.lock_outline_rounded,
            title: 'Request access required',
            sub: 'Only parent and student accounts can submit requests.',
          )
        : SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AC.secondary.withOpacity(.07),
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(color: AC.secondary.withOpacity(.2)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        color: AC.secondary,
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          widget.user.isParent
                              ? 'Parents can submit a lesson excuse request for one child at a time. The vice principal will review it as soon as possible.'
                              : 'Students can send a request directly to the accountant, librarian, or vice principal and track the reply here.',
                          style: TextStyle(
                            color: AC.secondary,
                            fontSize: 12,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                if (widget.user.isParent) ...[
                  const Text(
                    'Request Type',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AC.g700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AC.g200),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.fact_check_rounded, color: AC.secondary),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            K.lessonExcuseType,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Child Name',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AC.g700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _childName,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      hintText: 'Enter your child\'s full name',
                      prefixIcon: Icon(Icons.child_care_rounded),
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Date of Absence',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AC.g700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: _pickAbsenceDate,
                    borderRadius: BorderRadius.circular(12),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.event_rounded),
                      ),
                      child: Text(
                        _absenceDate == null
                            ? 'Choose the lesson date'
                            : DateFormat(
                                'EEEE, MMM d, yyyy',
                              ).format(_absenceDate!),
                        style: TextStyle(
                          color: _absenceDate == null ? AC.g500 : AC.primary,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ] else ...[
                  const Text(
                    'Send To',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AC.g700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...K.staffRoles.map(
                    (role) => GestureDetector(
                      onTap: () => setState(() => _targetRole = role),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        margin: const EdgeInsets.only(bottom: 9),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _targetRole == role
                              ? AC.secondary.withOpacity(.07)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _targetRole == role ? AC.secondary : AC.g200,
                            width: _targetRole == role ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              role == K.roleAccountant
                                  ? Icons.account_balance_wallet_rounded
                                  : role == K.roleLibrarian
                                  ? Icons.library_books_rounded
                                  : Icons.admin_panel_settings_rounded,
                              color: AC.secondary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                role,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Request Title',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AC.g700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _subject,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      hintText: 'Example: Need payment confirmation',
                      prefixIcon: Icon(Icons.title_rounded),
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                Text(
                  widget.user.isParent ? 'Reason for Absence' : 'Message',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AC.g700,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _notes,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: widget.user.isParent
                        ? 'Explain why your child needs to be excused from lessons.'
                        : 'Describe what help you need from this department.',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _busy ? null : _submit,
                    child: _busy
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            widget.user.isParent
                                ? 'Send Lesson Request'
                                : 'Send Request',
                          ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
  );
}

// ════════════════════════════════════════════════════════════
//  REQUEST DETAIL SCREEN
// ════════════════════════════════════════════════════════════

class RequestDetailScreen extends StatelessWidget {
  final RequestModel req;
  final AppState state;
  final UserModel user;
  const RequestDetailScreen({
    super.key,
    required this.req,
    required this.state,
    required this.user,
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Request Detail'),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_rounded),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        if (req.isPending)
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: AC.error),
            onPressed: () => _confirmDelete(context),
          ),
      ],
    ),
    body: StreamBuilder<List<RequestModel>>(
      stream: state.reqSvc.streamMine(user.uid),
      builder: (_, snap) {
        if (snap.hasError) {
          return AsyncStateError(
            title: 'Unable to load request details',
            error: snap.error!,
          );
        }
        final live =
            snap.data?.firstWhere((r) => r.id == req.id, orElse: () => req) ??
            req;
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Status card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AC.g200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          live.type,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      StatusBadge(live.status),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Divider(color: AC.g100),
                  const SizedBox(height: 12),
                  _DetailRow('Requested by', live.studentName),
                  _DetailRow('Requester role', live.requesterRole),
                  _DetailRow('Email', live.studentEmail),
                  if (live.targetRole != null && live.targetRole!.isNotEmpty)
                    _DetailRow('Sent to', live.targetRole!),
                  if (live.childName != null && live.childName!.isNotEmpty)
                    _DetailRow('Child', live.childName!),
                  if (live.absenceDate != null)
                    _DetailRow(
                      'Absence date',
                      DateFormat('EEEE, MMM d, yyyy').format(live.absenceDate!),
                    ),
                  _DetailRow(
                    'Submitted',
                    DateFormat('MMM d, yyyy · HH:mm').format(live.createdAt),
                  ),
                  if (live.updatedAt != null)
                    _DetailRow(
                      'Updated',
                      DateFormat('MMM d, yyyy · HH:mm').format(live.updatedAt!),
                    ),
                  if (live.notes != null && live.notes!.isNotEmpty)
                    _DetailRow(
                      live.isParentLessonRequest ? 'Reason' : 'Message',
                      live.notes!,
                    ),
                  if (live.adminNote != null && live.adminNote!.isNotEmpty)
                    _DetailRow('Admin note', live.adminNote!),
                  if (live.handledByRole != null &&
                      live.handledByRole!.isNotEmpty)
                    _DetailRow('Handled by', live.handledByRole!),
                ],
              ),
            ),
            const SizedBox(height: 18),
            // Timeline
            _TimelineCard(live),
          ],
        );
      },
    ),
  );

  void _confirmDelete(BuildContext ctx) async {
    final ok = await showDialog<bool>(
      context: ctx,
      builder: (_) => AlertDialog(
        title: const Text('Delete Request'),
        content: const Text('Are you sure you want to delete this request?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AC.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true && ctx.mounted) {
      await state.reqSvc.delete(req.id);
      if (ctx.mounted) Navigator.pop(ctx);
    }
  }
}

class _DetailRow extends StatelessWidget {
  final String label, value;
  const _DetailRow(this.label, this.value);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 90,
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, color: AC.g400),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}

class _TimelineCard extends StatelessWidget {
  final RequestModel req;
  const _TimelineCard(this.req, {super.key});
  @override
  Widget build(BuildContext context) {
    final steps = [
      ('Submitted', true, AC.secondary),
      (
        'Under Review',
        !req.isPending || req.isAccepted || req.isDeclined,
        AC.warning,
      ),
      if (req.isAccepted)
        ('Accepted ✅', true, AC.success)
      else if (req.isDeclined)
        ('Declined ❌', true, AC.error)
      else
        ('Awaiting Decision', false, AC.g300),
    ];
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AC.g200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Request Timeline',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          ...steps.map(
            (s) => Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: s.$2 ? s.$3 : AC.g200,
                        shape: BoxShape.circle,
                      ),
                      child: s.$2
                          ? const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 11,
                            )
                          : null,
                    ),
                    if (steps.indexOf(s) < steps.length - 1)
                      Container(
                        width: 2,
                        height: 28,
                        color: s.$2 ? s.$3.withOpacity(.3) : AC.g200,
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Text(
                    s.$1,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: s.$2 ? s.$3 : AC.g400,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════
//  NOTIFICATIONS SCREEN
// ════════════════════════════════════════════════════════════

class NotificationsScreen extends StatelessWidget {
  final AppState state;
  final UserModel user;
  final bool showBackButton;
  const NotificationsScreen({
    super.key,
    required this.state,
    required this.user,
    this.showBackButton = true,
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      automaticallyImplyLeading: showBackButton,
      title: const Text('Notifications'),
      leading: showBackButton
          ? IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded),
              onPressed: () => Navigator.pop(context),
            )
          : null,
      actions: [
        TextButton(
          onPressed: () => state.notSvc.markAllRead(user.uid),
          child: const Text(
            'Mark all read',
            style: TextStyle(color: AC.secondary, fontSize: 12),
          ),
        ),
      ],
    ),
    body: StreamBuilder<List<NotifModel>>(
      stream: state.notSvc.stream(user.uid),
      builder: (_, snap) {
        if (snap.hasError) {
          return AsyncStateError(
            title: 'Unable to load notifications',
            error: snap.error!,
          );
        }
        final notifs = snap.data ?? [];
        if (notifs.isEmpty)
          return const EmptyMsg(
            icon: Icons.notifications_outlined,
            title: 'No notifications',
            sub: 'You\'re all caught up!',
          );
        return ListView.builder(
          padding: const EdgeInsets.all(14),
          itemCount: notifs.length,
          itemBuilder: (_, i) {
            final n = notifs[i];
            return GestureDetector(
              onTap: () => state.notSvc.markRead(n.id),
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: n.isRead
                      ? Colors.white
                      : AC.secondary.withOpacity(.05),
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(
                    color: n.isRead ? AC.g200 : AC.secondary.withOpacity(.2),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _notifColor(n.type).withOpacity(.1),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Icon(
                        _notifIcon(n.type),
                        color: _notifColor(n.type),
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            n.title,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            n.message,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AC.g500,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            DateFormat('MMM d · HH:mm').format(n.createdAt),
                            style: const TextStyle(
                              fontSize: 10,
                              color: AC.g400,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!n.isRead)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AC.secondary,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ),
  );

  Color _notifColor(String type) => switch (type) {
    K.notifAccepted => AC.success,
    K.notifDeclined => AC.error,
    K.notifAnnouncement => AC.warning,
    K.notifRequestReceived => AC.secondary,
    _ => AC.secondary,
  };

  IconData _notifIcon(String type) => switch (type) {
    K.notifAccepted => Icons.check_circle_rounded,
    K.notifDeclined => Icons.cancel_rounded,
    K.notifAnnouncement => Icons.campaign_rounded,
    K.notifRequestReceived => Icons.forward_to_inbox_rounded,
    _ => Icons.notifications_rounded,
  };
}

// ════════════════════════════════════════════════════════════
//  ADMIN DASHBOARD
// ════════════════════════════════════════════════════════════

class AdminDashboard extends StatefulWidget {
  final AppState state;
  const AdminDashboard({super.key, required this.state});
  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _tab = 0;
  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final u = s.user!;
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          _AdminHome(state: s, user: u),
          _AdminAllRequests(state: s, user: u),
          NotificationsScreen(state: s, user: u, showBackButton: false),
          _ProfilePage(state: s, user: u),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        onTap: (i) => setState(() => _tab = i),
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.dashboard_outlined),
            activeIcon: const Icon(Icons.dashboard_rounded),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.inbox_outlined),
            activeIcon: const Icon(Icons.inbox_rounded),
            label: 'Requests',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.notifications_outlined),
            activeIcon: const Icon(Icons.notifications_rounded),
            label: 'Notifications',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_outlined),
            activeIcon: const Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _AdminHome extends StatelessWidget {
  final AppState state;
  final UserModel user;
  const _AdminHome({required this.state, required this.user});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: StreamBuilder<List<RequestModel>>(
      stream: state.reqSvc.streamForStaff(user),
      builder: (_, snap) {
        if (snap.hasError) {
          return AsyncStateError(
            title: 'Unable to load requests',
            error: snap.error!,
          );
        }
        final all = snap.data ?? [];
        final pending = all.where((r) => r.isPending).toList();
        final acc = all.where((r) => r.isAccepted).length;
        final dec = all.where((r) => r.isDeclined).length;

        return CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 180,
              pinned: true,
              backgroundColor: AC.primary,
              title: const Text(
                'Dashboard',
                style: TextStyle(color: Colors.white),
              ),
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
                    ),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(7),
                                decoration: BoxDecoration(
                                  color: AC.secondary,
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: const Icon(
                                  Icons.admin_panel_settings_rounded,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                user.role,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Hello, ${user.name.split(' ').first}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            DateFormat('EEEE, MMMM d').format(DateTime.now()),
                            style: TextStyle(
                              color: Colors.white.withOpacity(.55),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Stats
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    Row(
                      children: [
                        _AdminStat(
                          Icons.inbox_rounded,
                          'Total',
                          '${all.length}',
                          AC.secondary,
                        ),
                        const SizedBox(width: 10),
                        _AdminStat(
                          Icons.hourglass_empty_rounded,
                          'Pending',
                          '${pending.length}',
                          AC.warning,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _AdminStat(
                          Icons.check_circle_rounded,
                          'Accepted',
                          '$acc',
                          AC.success,
                        ),
                        const SizedBox(width: 10),
                        _AdminStat(
                          Icons.cancel_rounded,
                          'Declined',
                          '$dec',
                          AC.error,
                        ),
                      ],
                    ),
                  ],
                ),
              ).animate().fadeIn(),
            ),

            // Pending
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Pending Requests',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (pending.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AC.warning.withOpacity(.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${pending.length} pending',
                          style: const TextStyle(
                            color: AC.warning,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            pending.isEmpty
                ? SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Center(
                        child: Column(
                          children: const [
                            Icon(
                              Icons.done_all_rounded,
                              size: 38,
                              color: AC.success,
                            ),
                            SizedBox(height: 8),
                            Text(
                              'All caught up!',
                              style: TextStyle(color: AC.g500, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (_, i) => Padding(
                        padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
                        child: _AdminReqCard(
                          req: pending[i],
                          state: state,
                          user: user,
                        ),
                      ),
                      childCount: pending.length,
                    ),
                  ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        );
      },
    ),
  );
}

class _AdminAllRequests extends StatelessWidget {
  final AppState state;
  final UserModel user;
  const _AdminAllRequests({required this.state, required this.user});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('${user.role} Requests')),
    body: StreamBuilder<List<RequestModel>>(
      stream: state.reqSvc.streamForStaff(user),
      builder: (_, snap) {
        if (snap.hasError) {
          return AsyncStateError(
            title: 'Unable to load requests',
            error: snap.error!,
          );
        }
        final reqs = snap.data ?? [];
        if (reqs.isEmpty)
          return EmptyMsg(
            icon: Icons.inbox_outlined,
            title: 'No requests yet',
            sub:
                'New requests assigned to ${user.role.toLowerCase()} will appear here.',
          );
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: reqs.length,
          itemBuilder: (_, i) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _AdminReqCard(req: reqs[i], state: state, user: user),
          ),
        );
      },
    ),
  );
}

class _AdminStat extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final Color color;
  const _AdminStat(this.icon, this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(.08),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: color.withOpacity(.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
              Text(label, style: const TextStyle(fontSize: 11, color: AC.g500)),
            ],
          ),
        ],
      ),
    ),
  );
}

class _AdminReqCard extends StatefulWidget {
  final RequestModel req;
  final AppState state;
  final UserModel user;
  const _AdminReqCard({
    required this.req,
    required this.state,
    required this.user,
  });
  @override
  State<_AdminReqCard> createState() => _AdminReqCardState();
}

class _AdminReqCardState extends State<_AdminReqCard> {
  bool _busy = false;

  Future<void> _act(String newStatus) async {
    String? adminNote;
    if (newStatus == K.statusDeclined) {
      final ctrl = TextEditingController();
      adminNote = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Decline Request'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Provide a reason (optional):',
                style: TextStyle(fontSize: 13, color: AC.g500),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: ctrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Enter reason...',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, ctrl.text),
              style: ElevatedButton.styleFrom(backgroundColor: AC.error),
              child: const Text('Decline'),
            ),
          ],
        ),
      );
      if (adminNote == null) return;
    }

    setState(() => _busy = true);
    try {
      await widget.state.reqSvc.updateStatus(
        req: widget.req,
        newStatus: newStatus,
        handledByRole: widget.user.role,
        adminNote: adminNote?.isNotEmpty == true ? adminNote : null,
      );
      if (mounted)
        showSnack(
          context,
          newStatus == K.statusAccepted
              ? 'Request accepted!'
              : 'Request declined.',
          error: newStatus == K.statusDeclined,
        );
    } catch (e) {
      if (mounted) showSnack(context, e.toString(), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.req;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AC.g200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r.type,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        r.childName != null && r.childName!.isNotEmpty
                            ? 'Parent: ${r.studentName} • Child: ${r.childName}'
                            : 'Requested by ${r.studentName}',
                        style: const TextStyle(color: AC.g500, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                StatusBadge(r.status),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.schedule_rounded, size: 11, color: AC.g400),
                const SizedBox(width: 4),
                Text(
                  r.absenceDate != null
                      ? 'Absence: ${DateFormat('MMM d, yyyy').format(r.absenceDate!)}'
                      : DateFormat('MMM d, yyyy · HH:mm').format(r.createdAt),
                  style: const TextStyle(fontSize: 10, color: AC.g400),
                ),
              ],
            ),
            if (r.isPending) ...[
              const SizedBox(height: 12),
              const Divider(color: AC.g100, height: 1),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _busy ? null : () => _act(K.statusDeclined),
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 15,
                        color: AC.error,
                      ),
                      label: const Text(
                        'Decline',
                        style: TextStyle(color: AC.error, fontSize: 12),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AC.error),
                        minimumSize: const Size(0, 36),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _busy ? null : () => _act(K.statusAccepted),
                      icon: const Icon(Icons.check_rounded, size: 15),
                      label: const Text(
                        'Accept',
                        style: TextStyle(fontSize: 12),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AC.success,
                        minimumSize: const Size(0, 36),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    ).animate().fadeIn(duration: 260.ms);
  }
}
