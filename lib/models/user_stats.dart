class UserStats {
  final int totalWordsLearned;
  final int totalWordsReviewed;
  final int streakDays; // Günlük öğrenme serisi
  final int totalPoints;
  final int level;
  final Map<String, int> wordsLearnedByType; // Kelime türüne göre öğrenilen kelime sayısı
  final Map<String, int> wordsLearnedByArticle; // Artikele göre öğrenilen kelime sayısı
  final DateTime lastStudyDate;
  final int dailyGoal;
  final int wordsLearnedToday;

  const UserStats({
    this.totalWordsLearned = 0,
    this.totalWordsReviewed = 0,
    this.streakDays = 0,
    this.totalPoints = 0,
    this.level = 1,
    this.wordsLearnedByType = const {},
    this.wordsLearnedByArticle = const {},
    required this.lastStudyDate,
    this.dailyGoal = 10,
    this.wordsLearnedToday = 0,
  });

  UserStats copyWith({
    int? totalWordsLearned,
    int? totalWordsReviewed,
    int? streakDays,
    int? totalPoints,
    int? level,
    Map<String, int>? wordsLearnedByType,
    Map<String, int>? wordsLearnedByArticle,
    DateTime? lastStudyDate,
    int? dailyGoal,
    int? wordsLearnedToday,
  }) {
    return UserStats(
      totalWordsLearned: totalWordsLearned ?? this.totalWordsLearned,
      totalWordsReviewed: totalWordsReviewed ?? this.totalWordsReviewed,
      streakDays: streakDays ?? this.streakDays,
      totalPoints: totalPoints ?? this.totalPoints,
      level: level ?? this.level,
      wordsLearnedByType: wordsLearnedByType ?? this.wordsLearnedByType,
      wordsLearnedByArticle: wordsLearnedByArticle ?? this.wordsLearnedByArticle,
      lastStudyDate: lastStudyDate ?? this.lastStudyDate,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      wordsLearnedToday: wordsLearnedToday ?? this.wordsLearnedToday,
    );
  }

  factory UserStats.fromJson(Map<String, dynamic> json) {
    return UserStats(
      totalWordsLearned: json['totalWordsLearned'] ?? 0,
      totalWordsReviewed: json['totalWordsReviewed'] ?? 0,
      streakDays: json['streakDays'] ?? 0,
      totalPoints: json['totalPoints'] ?? 0,
      level: json['level'] ?? 1,
      wordsLearnedByType: Map<String, int>.from(json['wordsLearnedByType'] ?? {}),
      wordsLearnedByArticle: Map<String, int>.from(json['wordsLearnedByArticle'] ?? {}),
      lastStudyDate: DateTime.parse(json['lastStudyDate']),
      dailyGoal: json['dailyGoal'] ?? 10,
      wordsLearnedToday: json['wordsLearnedToday'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalWordsLearned': totalWordsLearned,
      'totalWordsReviewed': totalWordsReviewed,
      'streakDays': streakDays,
      'totalPoints': totalPoints,
      'level': level,
      'wordsLearnedByType': wordsLearnedByType,
      'wordsLearnedByArticle': wordsLearnedByArticle,
      'lastStudyDate': lastStudyDate.toIso8601String(),
      'dailyGoal': dailyGoal,
      'wordsLearnedToday': wordsLearnedToday,
    };
  }

  // Günlük hedefin tamamlanma yüzdesi
  double get dailyGoalProgress => wordsLearnedToday / dailyGoal;

  // Seviye için gereken puan
  int get pointsForNextLevel => level * 100;

  // Bir sonraki seviyeye kalan puan
  int get pointsToNextLevel => pointsForNextLevel - totalPoints;
}
