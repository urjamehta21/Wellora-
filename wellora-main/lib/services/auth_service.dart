import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;
  final _db   = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ── Register ────────────────────────────────────────────────────────────
  Future<void> register({
    required String email, required String password,
    required String name,  required String phone,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
        email: email, password: password);
    await cred.user!.updateDisplayName(name);
    await _db.collection('users').doc(cred.user!.uid).set({
      'uid': cred.user!.uid, 'name': name, 'email': email, 'phone': phone,
      'profileComplete': false, 'goalSetup': false,
      'targetCalories': 1500,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // ── Login ───────────────────────────────────────────────────────────────
  Future<void> login({required String email, required String password}) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  // ── Forgot password ─────────────────────────────────────────────────────
  Future<void> sendPasswordReset(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  // ── Sign out ────────────────────────────────────────────────────────────
  Future<void> signOut() => _auth.signOut();

  // ── Get user ────────────────────────────────────────────────────────────
  Future<UserModel?> getUser(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromMap(doc.data()!, uid);
  }

  Stream<UserModel?> userStream(String uid) => _db
      .collection('users').doc(uid).snapshots()
      .map((s) => s.exists ? UserModel.fromMap(s.data()!, uid) : null);

  // ── Save user ───────────────────────────────────────────────────────────
  Future<void> saveUser(UserModel user) async {
    await _db.collection('users').doc(user.uid)
        .set(user.toMap(), SetOptions(merge: true));
    if (user.name.isNotEmpty) {
      await _auth.currentUser?.updateDisplayName(user.name);
    }
  }

  // ── FCM token ───────────────────────────────────────────────────────────
  Future<void> saveFcmToken(String token) async {
    final uid = currentUser?.uid;
    if (uid == null) return;
    await _db.collection('users').doc(uid).update({'fcmToken': token});
  }

  // ── Firestore: Workouts ─────────────────────────────────────────────────
  Future<void> saveWorkoutPlan(String uid, List<WorkoutDay> days) async {
    final batch = _db.batch();
    for (final d in days) {
      batch.set(
        _db.collection('users').doc(uid).collection('workouts').doc('day_${d.dayNumber}'),
        d.toMap(),
      );
    }
    await batch.commit();
  }

  Stream<List<WorkoutDay>> workoutsStream(String uid) => _db
      .collection('users').doc(uid).collection('workouts')
      .orderBy('dayNumber')
      .snapshots()
      .map((s) => s.docs.map((d) => WorkoutDay.fromMap(d.data())).toList());

  Future<void> markWorkoutDone(String uid, int dayNumber) async {
    await _db.collection('users').doc(uid)
        .collection('workouts').doc('day_$dayNumber')
        .update({'completed': true, 'completedAt': FieldValue.serverTimestamp()});
  }

  // ── Firestore: Nutrition ─────────────────────────────────────────────────
  Future<void> saveDayNutrition(String uid, DayNutrition day) async {
    await _db.collection('users').doc(uid)
        .collection('nutrition').doc(day.date)
        .set(day.toMap());
  }

  Stream<DayNutrition?> todayNutritionStream(String uid) {
    final key = _todayKey();
    return _db.collection('users').doc(uid)
        .collection('nutrition').doc(key)
        .snapshots()
        .map((s) => s.exists ? DayNutrition.fromMap(s.data()!) : null);
  }

  // ── Firestore: Notifications ─────────────────────────────────────────────
  Stream<List<AppNotification>> notificationsStream(String uid) => _db
      .collection('users').doc(uid).collection('notifications')
      .orderBy('createdAt', descending: true).limit(50)
      .snapshots()
      .map((s) => s.docs.map((d) => AppNotification.fromMap(d.data(), d.id)).toList());

  Future<void> markNotificationRead(String uid, String nid) async {
    await _db.collection('users').doc(uid)
        .collection('notifications').doc(nid).update({'read': true});
  }

  Future<void> seedSampleNotifications(String uid) async {
    final col = _db.collection('users').doc(uid).collection('notifications');
    final existing = await col.limit(1).get();
    if (existing.docs.isNotEmpty) return;
    final items = [
      {'title': 'Balance Update', 'body': 'Your intake is higher than your burn today. A short workout can help balance it.', 'read': false},
      {'title': 'Calories intake reminder', 'body': "Don't forget to log your meal calories for breakfast.", 'read': false},
      {'title': 'Daily Progress Update', 'body': "You've burned 340 calories so far today. Great start — keep going!", 'read': false},
      {'title': 'Meal Log Pending', 'body': "You haven't added your lunch calories yet. Tap to update.", 'read': false},
      {'title': 'Workout Completed', 'body': "Nice work! You finished today's session and burned 410 calories.", 'read': true},
      {'title': 'Missed Workout Alert', 'body': "You missed yesterday's routine. Would you like to reschedule it?", 'read': true},
    ];
    final batch = _db.batch();
    for (int i = 0; i < items.length; i++) {
      final ref = col.doc();
      batch.set(ref, {
        ...items[i],
        'createdAt': Timestamp.fromDate(DateTime.now().subtract(Duration(hours: i * 2))),
      });
    }
    await batch.commit();
  }

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2,'0')}-${now.day.toString().padLeft(2,'0')}';
  }
}
