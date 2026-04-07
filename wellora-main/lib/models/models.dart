import 'package:cloud_firestore/cloud_firestore.dart';

// ═══════════════════════════════════════════════════════════════════════════
// USER MODEL
// ═══════════════════════════════════════════════════════════════════════════
class UserModel {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String? photoUrl;
  final String? gender;
  final String? dateOfBirth;
  final double? height;
  final double? weight;
  final String? fitnessGoal;
  final String? activityLevel;
  final String? dietPreference;
  final String? intensity;
  final int targetCalories;
  final bool profileComplete;
  final bool goalSetup;
  final String? fcmToken;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    this.photoUrl,
    this.gender,
    this.dateOfBirth,
    this.height,
    this.weight,
    this.fitnessGoal,
    this.activityLevel,
    this.dietPreference,
    this.intensity,
    this.targetCalories = 1500,
    this.profileComplete = false,
    this.goalSetup = false,
    this.fcmToken,
  });

  factory UserModel.fromMap(Map<String, dynamic> m, String uid) => UserModel(
    uid: uid,
    name: m['name'] ?? '',
    email: m['email'] ?? '',
    phone: m['phone'] ?? '',
    photoUrl: m['photoUrl'],
    gender: m['gender'],
    dateOfBirth: m['dateOfBirth'],
    height: (m['height'] as num?)?.toDouble(),
    weight: (m['weight'] as num?)?.toDouble(),
    fitnessGoal: m['fitnessGoal'],
    activityLevel: m['activityLevel'],
    dietPreference: m['dietPreference'],
    intensity: m['intensity'],
    targetCalories: m['targetCalories'] ?? 1500,
    profileComplete: m['profileComplete'] ?? false,
    goalSetup: m['goalSetup'] ?? false,
    fcmToken: m['fcmToken'],
  );

  Map<String, dynamic> toMap() => {
    'uid': uid, 'name': name, 'email': email, 'phone': phone,
    if (photoUrl != null) 'photoUrl': photoUrl,
    if (gender != null) 'gender': gender,
    if (dateOfBirth != null) 'dateOfBirth': dateOfBirth,
    if (height != null) 'height': height,
    if (weight != null) 'weight': weight,
    if (fitnessGoal != null) 'fitnessGoal': fitnessGoal,
    if (activityLevel != null) 'activityLevel': activityLevel,
    if (dietPreference != null) 'dietPreference': dietPreference,
    if (intensity != null) 'intensity': intensity,
    'targetCalories': targetCalories,
    'profileComplete': profileComplete,
    'goalSetup': goalSetup,
    if (fcmToken != null) 'fcmToken': fcmToken,
  };

  UserModel copyWith({
    String? name, String? phone, String? photoUrl, String? gender,
    String? dateOfBirth, double? height, double? weight,
    String? fitnessGoal, String? activityLevel, String? dietPreference,
    String? intensity, int? targetCalories, bool? profileComplete, bool? goalSetup,
  }) => UserModel(
    uid: uid, name: name ?? this.name, email: email, phone: phone ?? this.phone,
    photoUrl: photoUrl ?? this.photoUrl, gender: gender ?? this.gender,
    dateOfBirth: dateOfBirth ?? this.dateOfBirth,
    height: height ?? this.height, weight: weight ?? this.weight,
    fitnessGoal: fitnessGoal ?? this.fitnessGoal,
    activityLevel: activityLevel ?? this.activityLevel,
    dietPreference: dietPreference ?? this.dietPreference,
    intensity: intensity ?? this.intensity,
    targetCalories: targetCalories ?? this.targetCalories,
    profileComplete: profileComplete ?? this.profileComplete,
    goalSetup: goalSetup ?? this.goalSetup,
    fcmToken: fcmToken,
  );

  String get bmi {
    if (height == null || weight == null || height! <= 0) return '—';
    final bmiVal = weight! / ((height! / 100) * (height! / 100));
    return bmiVal.toStringAsFixed(1);
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// WORKOUT MODEL
// ═══════════════════════════════════════════════════════════════════════════
class WorkoutDay {
  final int dayNumber;
  final String title;
  final String workoutType;
  final String description;
  final int durationMin;
  final String? imageUrl;
  final bool completed;
  final DateTime? completedAt;

  const WorkoutDay({
    required this.dayNumber,
    required this.title,
    required this.workoutType,
    this.description = '',
    this.durationMin = 30,
    this.imageUrl,
    this.completed = false,
    this.completedAt,
  });

  factory WorkoutDay.fromMap(Map<String, dynamic> m) => WorkoutDay(
    dayNumber: m['dayNumber'] ?? 0,
    title: m['title'] ?? '',
    workoutType: m['workoutType'] ?? '',
    description: m['description'] ?? '',
    durationMin: m['durationMin'] ?? 30,
    imageUrl: m['imageUrl'],
    completed: m['completed'] ?? false,
    completedAt: (m['completedAt'] as Timestamp?)?.toDate(),
  );

  Map<String, dynamic> toMap() => {
    'dayNumber': dayNumber, 'title': title, 'workoutType': workoutType,
    'description': description, 'durationMin': durationMin,
    if (imageUrl != null) 'imageUrl': imageUrl,
    'completed': completed,
  };

  WorkoutDay copyWith({bool? completed, DateTime? completedAt}) => WorkoutDay(
    dayNumber: dayNumber, title: title, workoutType: workoutType,
    description: description, durationMin: durationMin, imageUrl: imageUrl,
    completed: completed ?? this.completed,
    completedAt: completedAt ?? this.completedAt,
  );
}

// ═══════════════════════════════════════════════════════════════════════════
// NUTRITION MODELS
// ═══════════════════════════════════════════════════════════════════════════
class MealEntry {
  final String id;
  final String name;
  final int calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final String mealType; // breakfast|lunch|dinner|snack
  final DateTime loggedAt;

  MealEntry({
    required this.id,
    required this.name,
    required this.calories,
    this.proteinG = 0,
    this.carbsG = 0,
    this.fatG = 0,
    required this.mealType,
    required this.loggedAt,
  });

  factory MealEntry.fromMap(Map<String, dynamic> m) => MealEntry(
    id: m['id'] ?? '',
    name: m['name'] ?? '',
    calories: m['calories'] ?? 0,
    proteinG: (m['proteinG'] as num?)?.toDouble() ?? 0,
    carbsG: (m['carbsG'] as num?)?.toDouble() ?? 0,
    fatG: (m['fatG'] as num?)?.toDouble() ?? 0,
    mealType: m['mealType'] ?? 'snack',
    loggedAt: (m['loggedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
  );

  Map<String, dynamic> toMap() => {
    'id': id, 'name': name, 'calories': calories,
    'proteinG': proteinG, 'carbsG': carbsG, 'fatG': fatG,
    'mealType': mealType, 'loggedAt': Timestamp.fromDate(loggedAt),
  };
}

class DayNutrition {
  final String date; // YYYY-MM-DD
  final int caloriesTarget;
  final List<MealEntry> meals;

  DayNutrition({
    required this.date,
    required this.caloriesTarget,
    required this.meals,
  });

  int get totalCalories => meals.fold(0, (s, m) => s + m.calories);
  double get totalProtein => meals.fold(0.0, (s, m) => s + m.proteinG);
  double get totalCarbs => meals.fold(0.0, (s, m) => s + m.carbsG);
  double get totalFat => meals.fold(0.0, (s, m) => s + m.fatG);
  int get remaining => (caloriesTarget - totalCalories).clamp(0, caloriesTarget);

  factory DayNutrition.fromMap(Map<String, dynamic> m) => DayNutrition(
    date: m['date'] ?? '',
    caloriesTarget: m['caloriesTarget'] ?? 1500,
    meals: (m['meals'] as List<dynamic>?)
            ?.map((e) => MealEntry.fromMap(e as Map<String, dynamic>))
            .toList() ?? [],
  );

  Map<String, dynamic> toMap() => {
    'date': date,
    'caloriesTarget': caloriesTarget,
    'meals': meals.map((m) => m.toMap()).toList(),
  };
}

// ═══════════════════════════════════════════════════════════════════════════
// NOTIFICATION MODEL
// ═══════════════════════════════════════════════════════════════════════════
class AppNotification {
  final String id;
  final String title;
  final String body;
  final bool read;
  final DateTime createdAt;

  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    this.read = false,
    required this.createdAt,
  });

  factory AppNotification.fromMap(Map<String, dynamic> m, String id) =>
      AppNotification(
        id: id,
        title: m['title'] ?? '',
        body: m['body'] ?? '',
        read: m['read'] ?? false,
        createdAt: (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );

  String get timeLabel {
    final now = DateTime.now();
    final diff = now.difference(createdAt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) {
      return '${createdAt.hour.toString().padLeft(2,'0')}:${createdAt.minute.toString().padLeft(2,'0')}';
    }
    if (diff.inDays == 1) return 'Yesterday';
    return '${createdAt.day}/${createdAt.month}';
  }
}
