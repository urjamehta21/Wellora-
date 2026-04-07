import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/models.dart';
import 'auth_service.dart';

enum AuthStatus { initial, authenticated, unauthenticated }

class AppState extends ChangeNotifier {
  final _svc = AuthService();
  static const String demoEmail = 'demo@wellora.app';
  static const String demoPassword = 'Demo@123456';
  bool _demoMode = false;

  // ── Auth ─────────────────────────────────────────────────────────────────
  AuthStatus _status = AuthStatus.initial;
  User?      _fbUser;
  UserModel? _user;
  bool       _loading = false;
  String?    _error;

  AuthStatus get status  => _status;
  User?      get fbUser  => _fbUser;
  UserModel? get user    => _user;
  bool       get loading => _loading;
  String?    get error   => _error;
  bool       get isLoggedIn => _status == AuthStatus.authenticated;
  bool       get isDemoMode => _demoMode;

  StreamSubscription? _authSub;
  StreamSubscription? _userSub;

  AppState() {
    _authSub = _svc.authStateChanges.listen(_onAuthChanged);
  }

  Future<void> _onAuthChanged(User? fbUser) async {
    if (_demoMode) return;
    _fbUser = fbUser;
    _userSub?.cancel();
    if (fbUser != null) {
      _status = AuthStatus.authenticated;
      _userSub = _svc.userStream(fbUser.uid).listen((u) {
        _user = u;
        notifyListeners();
      });
      await _svc.seedSampleNotifications(fbUser.uid);
    } else {
      _status = AuthStatus.unauthenticated;
      _user = null;
    }
    notifyListeners();
  }

  // ── Register ─────────────────────────────────────────────────────────────
  Future<bool> register({
    required String name, required String email,
    required String password, required String phone,
  }) async {
    _setLoading(true); _clearError();
    try {
      await _svc.register(name: name, email: email, password: password, phone: phone);
      return true;
    } on FirebaseAuthException catch (e) { _setError(_authMsg(e.code)); return false;
    } finally { _setLoading(false); }
  }

  // ── Login ─────────────────────────────────────────────────────────────────
  Future<bool> login({required String email, required String password}) async {
    _setLoading(true); _clearError();
    try {
      if (_isDemoCredentials(email, password)) {
        _startDemoSession();
        return true;
      }
      _demoMode = false;
      await _svc.login(email: email, password: password);
      return true;
    } on FirebaseAuthException catch (e) { _setError(_authMsg(e.code)); return false;
    } finally { _setLoading(false); }
  }

  bool _isDemoCredentials(String email, String password) {
    return email.trim().toLowerCase() == demoEmail && password == demoPassword;
  }

  void _startDemoSession() {
    _demoMode = true;
    _status = AuthStatus.authenticated;
    _fbUser = null;
    _user = const UserModel(
      uid: 'demo-local',
      name: 'Demo User',
      email: demoEmail,
      phone: '9999999999',
      profileComplete: true,
      goalSetup: true,
      targetCalories: 1800,
      fitnessGoal: 'Maintain weight',
      activityLevel: 'Moderately active (3-5 days/week)',
      dietPreference: 'Balanced',
      intensity: 'Medium',
    );
    _seedDemoData();
    notifyListeners();
  }

  void _seedDemoData() {
    _workouts = const [
      WorkoutDay(dayNumber: 1, title: 'Upper Body Strength', workoutType: 'Gym', durationMin: 45),
      WorkoutDay(dayNumber: 2, title: 'Core + Cardio', workoutType: 'HIIT', durationMin: 30),
      WorkoutDay(dayNumber: 3, title: 'Mobility & Stretch', workoutType: 'Recovery', durationMin: 25),
    ];
    _notifications = [
      AppNotification(
        id: 'demo-1',
        title: 'Welcome to Demo Mode',
        body: 'You are using offline demo data. Your real account data is not affected.',
        createdAt: DateTime.now().subtract(const Duration(minutes: 10)),
      ),
    ];
    final now = DateTime.now();
    final key = '${now.year}-${now.month.toString().padLeft(2,'0')}-${now.day.toString().padLeft(2,'0')}';
    _todayNutrition = DayNutrition(date: key, caloriesTarget: 1800, meals: []);
  }

  // ── Forgot password ───────────────────────────────────────────────────────
  Future<bool> sendReset(String email) async {
    _setLoading(true); _clearError();
    try {
      await _svc.sendPasswordReset(email);
      return true;
    } on FirebaseAuthException catch (e) { _setError(_authMsg(e.code)); return false;
    } finally { _setLoading(false); }
  }

  // ── Sign out ──────────────────────────────────────────────────────────────
  Future<void> signOut() async {
    if (_demoMode) {
      _demoMode = false;
      _status = AuthStatus.unauthenticated;
      _fbUser = null;
      _user = null;
      _workouts = [];
      _notifications = [];
      _todayNutrition = null;
      notifyListeners();
      return;
    }
    await _svc.signOut();
  }

  // ── Update profile ────────────────────────────────────────────────────────
  Future<bool> saveProfile(UserModel updated) async {
    if (_demoMode) {
      _user = updated;
      notifyListeners();
      return true;
    }
    _setLoading(true);
    try {
      await _svc.saveUser(updated);
      _user = updated;
      notifyListeners();
      return true;
    } catch (_) { return false;
    } finally { _setLoading(false); }
  }

  // ── Workouts ──────────────────────────────────────────────────────────────
  List<WorkoutDay> _workouts = [];
  List<WorkoutDay> get workouts => _workouts;
  StreamSubscription? _workoutSub;

  void listenWorkouts() {
    if (_demoMode) {
      notifyListeners();
      return;
    }
    final uid = _fbUser?.uid; if (uid == null) return;
    _workoutSub?.cancel();
    _workoutSub = _svc.workoutsStream(uid).listen((days) {
      _workouts = days;
      notifyListeners();
    });
  }

  Future<void> markWorkoutDone(int dayNumber) async {
    if (_demoMode) {
      _workouts = _workouts
          .map((w) => w.dayNumber == dayNumber ? w.copyWith(completed: true, completedAt: DateTime.now()) : w)
          .toList();
      notifyListeners();
      return;
    }
    final uid = _fbUser?.uid; if (uid == null) return;
    await _svc.markWorkoutDone(uid, dayNumber);
  }

  Future<void> seedWorkouts(List<WorkoutDay> plan) async {
    if (_demoMode) {
      _workouts = plan;
      notifyListeners();
      return;
    }
    final uid = _fbUser?.uid; if (uid == null) return;
    await _svc.saveWorkoutPlan(uid, plan);
  }

  // ── Nutrition ─────────────────────────────────────────────────────────────
  DayNutrition? _todayNutrition;
  DayNutrition? get todayNutrition => _todayNutrition;
  StreamSubscription? _nutritionSub;

  void listenNutrition() {
    if (_demoMode) {
      notifyListeners();
      return;
    }
    final uid = _fbUser?.uid; if (uid == null) return;
    _nutritionSub?.cancel();
    _nutritionSub = _svc.todayNutritionStream(uid).listen((d) {
      _todayNutrition = d;
      notifyListeners();
    });
  }

  Future<void> addMeal(MealEntry meal) async {
    if (_demoMode) {
      final existing = _todayNutrition;
      if (existing == null) return;
      _todayNutrition = DayNutrition(
        date: existing.date,
        caloriesTarget: existing.caloriesTarget,
        meals: [...existing.meals, meal],
      );
      notifyListeners();
      return;
    }
    final uid = _fbUser?.uid; if (uid == null) return;
    final now = DateTime.now();
    final key = '${now.year}-${now.month.toString().padLeft(2,'0')}-${now.day.toString().padLeft(2,'0')}';
    final existing = _todayNutrition;
    final updated = DayNutrition(
      date: key,
      caloriesTarget: user?.targetCalories ?? 1500,
      meals: [...(existing?.meals ?? []), meal],
    );
    await _svc.saveDayNutrition(uid, updated);
  }

  Future<void> deleteMeal(String mealId) async {
    if (_demoMode) {
      final existing = _todayNutrition; if (existing == null) return;
      _todayNutrition = DayNutrition(
        date: existing.date,
        caloriesTarget: existing.caloriesTarget,
        meals: existing.meals.where((m) => m.id != mealId).toList(),
      );
      notifyListeners();
      return;
    }
    final uid = _fbUser?.uid; if (uid == null) return;
    final existing = _todayNutrition; if (existing == null) return;
    final updated = DayNutrition(
      date: existing.date,
      caloriesTarget: existing.caloriesTarget,
      meals: existing.meals.where((m) => m.id != mealId).toList(),
    );
    await _svc.saveDayNutrition(uid, updated);
  }

  // ── Notifications ──────────────────────────────────────────────────────────
  List<AppNotification> _notifications = [];
  List<AppNotification> get notifications => _notifications;
  StreamSubscription? _notifSub;

  void listenNotifications() {
    if (_demoMode) {
      notifyListeners();
      return;
    }
    final uid = _fbUser?.uid; if (uid == null) return;
    _notifSub?.cancel();
    _notifSub = _svc.notificationsStream(uid).listen((n) {
      _notifications = n;
      notifyListeners();
    });
  }

  int get unreadCount => _notifications.where((n) => !n.read).length;

  Future<void> markRead(String nid) async {
    if (_demoMode) {
      _notifications = _notifications
          .map((n) => n.id == nid
              ? AppNotification(id: n.id, title: n.title, body: n.body, read: true, createdAt: n.createdAt)
              : n)
          .toList();
      notifyListeners();
      return;
    }
    final uid = _fbUser?.uid; if (uid == null) return;
    await _svc.markNotificationRead(uid, nid);
  }

  // ── Helpers ────────────────────────────────────────────────────────────────
  void _setLoading(bool v) { _loading = v; notifyListeners(); }
  void _setError(String m) { _error = m; notifyListeners(); }
  void _clearError()       { _error = null; }

  String _authMsg(String code) {
    switch (code) {
      case 'user-not-found':       return 'No account found with this email.';
      case 'wrong-password':       return 'Incorrect password. Please try again.';
      case 'invalid-credential':   return 'Invalid email or password.';
      case 'email-already-in-use': return 'An account already exists with this email.';
      case 'weak-password':        return 'Password must be at least 6 characters.';
      case 'invalid-email':        return 'Please enter a valid email address.';
      case 'too-many-requests':    return 'Too many attempts. Please try again later.';
      case 'network-request-failed': return 'Network error. Check your connection.';
      case 'operation-not-allowed': return 'Email/password login is disabled in Firebase project settings.';
      default: return 'Something went wrong. Please try again.';
    }
  }

  @override
  void dispose() {
    _authSub?.cancel(); _userSub?.cancel();
    _workoutSub?.cancel(); _nutritionSub?.cancel();
    _notifSub?.cancel();
    super.dispose();
  }
}
