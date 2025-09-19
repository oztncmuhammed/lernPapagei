import 'article.dart';
import 'word_type.dart';
import 'verb.dart';

class Word {
  final String id;
  final String german;
  final String turkish;
  final Article? article; // Sadece isimler için
  final WordType type;
  final String exampleSentence;
  final String exampleTranslation;
  final Verb? verb; // Eğer fiil ise
  final String? imagePath; // Görsel dosya yolu
  final bool isFavorite;
  final int difficulty; // 1-5 arası zorluk seviyesi
  final DateTime createdAt;
  final DateTime lastReviewed;
  final int reviewCount;
  final double masteryLevel; // 0.0 - 1.0 arası öğrenme seviyesi

  const Word({
    required this.id,
    required this.german,
    required this.turkish,
    this.article,
    required this.type,
    required this.exampleSentence,
    required this.exampleTranslation,
    this.verb,
    this.imagePath,
    this.isFavorite = false,
    this.difficulty = 1,
    required this.createdAt,
    required this.lastReviewed,
    this.reviewCount = 0,
    this.masteryLevel = 0.0,
  });

  Word copyWith({
    String? id,
    String? german,
    String? turkish,
    Article? article,
    WordType? type,
    String? exampleSentence,
    String? exampleTranslation,
    Verb? verb,
    String? imagePath,
    bool? isFavorite,
    int? difficulty,
    DateTime? createdAt,
    DateTime? lastReviewed,
    int? reviewCount,
    double? masteryLevel,
  }) {
    return Word(
      id: id ?? this.id,
      german: german ?? this.german,
      turkish: turkish ?? this.turkish,
      article: article ?? this.article,
      type: type ?? this.type,
      exampleSentence: exampleSentence ?? this.exampleSentence,
      exampleTranslation: exampleTranslation ?? this.exampleTranslation,
      verb: verb ?? this.verb,
      imagePath: imagePath ?? this.imagePath,
      isFavorite: isFavorite ?? this.isFavorite,
      difficulty: difficulty ?? this.difficulty,
      createdAt: createdAt ?? this.createdAt,
      lastReviewed: lastReviewed ?? this.lastReviewed,
      reviewCount: reviewCount ?? this.reviewCount,
      masteryLevel: masteryLevel ?? this.masteryLevel,
    );
  }

  factory Word.fromJson(Map<String, dynamic> json) {
    return Word(
      id: json['id'] ?? '',
      german: json['german'] ?? '',
      turkish: json['turkish'] ?? '',
      article: json['article'] != null ? Article.values.firstWhere(
        (e) => e.german == json['article'],
        orElse: () => Article.der,
      ) : null,
      type: WordType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => WordType.noun,
      ),
      exampleSentence: json['exampleSentence'] ?? '',
      exampleTranslation: json['exampleTranslation'] ?? '',
      verb: json['verb'] != null ? Verb.fromJson(json['verb']) : null,
      imagePath: json['imagePath'],
      isFavorite: json['isFavorite'] ?? false,
      difficulty: json['difficulty'] ?? 1,
      createdAt: DateTime.parse(json['createdAt']),
      lastReviewed: DateTime.parse(json['lastReviewed']),
      reviewCount: json['reviewCount'] ?? 0,
      masteryLevel: (json['masteryLevel'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'german': german,
      'turkish': turkish,
      'article': article?.german,
      'type': type.name,
      'exampleSentence': exampleSentence,
      'exampleTranslation': exampleTranslation,
      'verb': verb?.toJson(),
      'imagePath': imagePath,
      'isFavorite': isFavorite,
      'difficulty': difficulty,
      'createdAt': createdAt.toIso8601String(),
      'lastReviewed': lastReviewed.toIso8601String(),
      'reviewCount': reviewCount,
      'masteryLevel': masteryLevel,
    };
  }

  // Kelime kartı için renk
  int get cardColor {
    if (type == WordType.noun && article != null) {
      return Article.colors[article!] ?? 0xFF757575;
    }
    return 0xFF4CAF50; // Yeşil - genel kelimeler için
  }

  // Öğrenme durumu
  String get masteryStatus {
    if (masteryLevel >= 0.8) return 'Uzman';
    if (masteryLevel >= 0.6) return 'İyi';
    if (masteryLevel >= 0.4) return 'Orta';
    if (masteryLevel >= 0.2) return 'Başlangıç';
    return 'Yeni';
  }
}
