import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/word.dart';
import '../models/user_stats.dart';

class WordProvider extends ChangeNotifier {
  List<Word> _words = [];
  List<Word> _filteredWords = [];
  String _searchQuery = '';
  String? _selectedArticle;
  String? _selectedWordType;
  bool _showFavoritesOnly = false;
  UserStats _userStats = UserStats(lastStudyDate: DateTime.now());

  List<Word> get words => _words;
  List<Word> get filteredWords => _filteredWords;
  String get searchQuery => _searchQuery;
  String? get selectedArticle => _selectedArticle;
  String? get selectedWordType => _selectedWordType;
  bool get showFavoritesOnly => _showFavoritesOnly;
  UserStats get userStats => _userStats;

  // Kelimeleri yükle
  Future<void> loadWords() async {
    final prefs = await SharedPreferences.getInstance();
    final wordsJson = prefs.getStringList('words') ?? [];
    
    _words = wordsJson.map((json) => Word.fromJson(jsonDecode(json))).toList();
    _filterWords();
    notifyListeners();
  }

  // Kelimeleri kaydet
  Future<void> saveWords() async {
    final prefs = await SharedPreferences.getInstance();
    final wordsJson = _words.map((word) => jsonEncode(word.toJson())).toList();
    await prefs.setStringList('words', wordsJson);
  }

  // Kullanıcı istatistiklerini yükle
  Future<void> loadUserStats() async {
    final prefs = await SharedPreferences.getInstance();
    final statsJson = prefs.getString('userStats');
    
    if (statsJson != null) {
      _userStats = UserStats.fromJson(jsonDecode(statsJson));
    }
    notifyListeners();
  }

  // Kullanıcı istatistiklerini kaydet
  Future<void> saveUserStats() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userStats', jsonEncode(_userStats.toJson()));
  }

  // Yeni kelime ekle
  Future<void> addWord(Word word) async {
    _words.add(word);
    await saveWords();
    _filterWords();
    notifyListeners();
  }

  // Kelimeyi güncelle
  Future<void> updateWord(Word word) async {
    final index = _words.indexWhere((w) => w.id == word.id);
    if (index != -1) {
      _words[index] = word;
      await saveWords();
      _filterWords();
      notifyListeners();
    }
  }

  // Kelimeyi sil
  Future<void> deleteWord(String wordId) async {
    _words.removeWhere((word) => word.id == wordId);
    await saveWords();
    _filterWords();
    notifyListeners();
  }

  // Favorilere ekle/çıkar
  Future<void> toggleFavorite(String wordId) async {
    final index = _words.indexWhere((w) => w.id == wordId);
    if (index != -1) {
      _words[index] = _words[index].copyWith(isFavorite: !_words[index].isFavorite);
      await saveWords();
      _filterWords();
      notifyListeners();
    }
  }

  // Arama sorgusu güncelle
  void updateSearchQuery(String query) {
    _searchQuery = query;
    _filterWords();
    notifyListeners();
  }

  // Artikel filtresi güncelle
  void updateArticleFilter(String? article) {
    _selectedArticle = article;
    _filterWords();
    notifyListeners();
  }

  // Kelime türü filtresi güncelle
  void updateWordTypeFilter(String? wordType) {
    _selectedWordType = wordType;
    _filterWords();
    notifyListeners();
  }

  // Sadece favorileri göster
  void toggleFavoritesOnly() {
    _showFavoritesOnly = !_showFavoritesOnly;
    _filterWords();
    notifyListeners();
  }

  // Filtreleri temizle
  void clearFilters() {
    _searchQuery = '';
    _selectedArticle = null;
    _selectedWordType = null;
    _showFavoritesOnly = false;
    _filterWords();
    notifyListeners();
  }

  // Kelimeleri filtrele
  void _filterWords() {
    _filteredWords = _words.where((word) {
      // Arama sorgusu kontrolü
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        if (!word.german.toLowerCase().contains(query) &&
            !word.turkish.toLowerCase().contains(query)) {
          return false;
        }
      }

      // Artikel filtresi kontrolü
      if (_selectedArticle != null) {
        if (word.article?.german != _selectedArticle) {
          return false;
        }
      }

      // Kelime türü filtresi kontrolü
      if (_selectedWordType != null) {
        if (word.type.name != _selectedWordType) {
          return false;
        }
      }

      // Favoriler filtresi kontrolü
      if (_showFavoritesOnly && !word.isFavorite) {
        return false;
      }

      return true;
    }).toList();
  }

  // Kelimeyi gözden geçir (quiz sonrası)
  Future<void> reviewWord(String wordId, bool isCorrect) async {
    final index = _words.indexWhere((w) => w.id == wordId);
    if (index != -1) {
      final word = _words[index];
      final newMasteryLevel = isCorrect 
          ? (word.masteryLevel + 0.1).clamp(0.0, 1.0)
          : (word.masteryLevel - 0.05).clamp(0.0, 1.0);
      
      _words[index] = word.copyWith(
        lastReviewed: DateTime.now(),
        reviewCount: word.reviewCount + 1,
        masteryLevel: newMasteryLevel,
      );

      // Kullanıcı istatistiklerini güncelle
      _userStats = _userStats.copyWith(
        totalWordsReviewed: _userStats.totalWordsReviewed + 1,
        totalPoints: _userStats.totalPoints + (isCorrect ? 10 : 5),
      );

      await saveWords();
      await saveUserStats();
      _filterWords();
      notifyListeners();
    }
  }

  // Günlük hedefi güncelle
  Future<void> updateDailyGoal(int goal) async {
    _userStats = _userStats.copyWith(dailyGoal: goal);
    await saveUserStats();
    notifyListeners();
  }

  // Rastgele kelimeler al (quiz için)
  List<Word> getRandomWords(int count) {
    final shuffled = List<Word>.from(_words)..shuffle();
    return shuffled.take(count).toList();
  }

  // Tekrar gerektiren kelimeler
  List<Word> getWordsNeedingReview() {
    return _words.where((word) {
      final daysSinceReview = DateTime.now().difference(word.lastReviewed).inDays;
      return word.masteryLevel < 0.8 || daysSinceReview > 7;
    }).toList();
  }
}
