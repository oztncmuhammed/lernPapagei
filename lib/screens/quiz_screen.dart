import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/word.dart';
import '../providers/word_provider.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> with TickerProviderStateMixin {
  late AnimationController _cardController;
  late AnimationController _feedbackController;
  
  List<Word> _quizWords = [];
  int _currentQuestionIndex = 0;
  int _correctAnswers = 0;
  int _totalQuestions = 0;
  bool _showFeedback = false;
  bool _isCorrect = false;
  String? _selectedAnswer;
  List<String> _options = [];

  @override
  void initState() {
    super.initState();
    _cardController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _feedbackController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _initializeQuiz();
  }

  @override
  void dispose() {
    _cardController.dispose();
    _feedbackController.dispose();
    super.dispose();
  }

  void _initializeQuiz() {
    final wordProvider = context.read<WordProvider>();
    _quizWords = wordProvider.getRandomWords(10);
    _totalQuestions = _quizWords.length;
    _currentQuestionIndex = 0;
    _correctAnswers = 0;
    _generateOptions();
  }

  void _generateOptions() {
    if (_quizWords.isEmpty) return;
    
    final currentWord = _quizWords[_currentQuestionIndex];
    final allWords = context.read<WordProvider>().words;
    
    // Doğru cevap
    final correctAnswer = currentWord.turkish;
    
    // Yanlış cevaplar (rastgele kelimelerden)
    final wrongAnswers = allWords
        .where((word) => word.id != currentWord.id)
        .map((word) => word.turkish)
        .toList()
      ..shuffle();
    
    // 4 seçenek oluştur
    _options = [correctAnswer, ...wrongAnswers.take(3)];
    _options.shuffle();
  }

  void _selectAnswer(String answer) {
    if (_showFeedback) return;
    
    setState(() {
      _selectedAnswer = answer;
      _isCorrect = answer == _quizWords[_currentQuestionIndex].turkish;
      _showFeedback = true;
      
      if (_isCorrect) {
        _correctAnswers++;
      }
    });
    
    _feedbackController.forward();
    
    // Kelimeyi gözden geçir
    context.read<WordProvider>().reviewWord(
      _quizWords[_currentQuestionIndex].id,
      _isCorrect,
    );
    
    // 2 saniye sonra sonraki soruya geç
    Future.delayed(const Duration(seconds: 2), () {
      _nextQuestion();
    });
  }

  void _nextQuestion() {
    if (_currentQuestionIndex < _quizWords.length - 1) {
      setState(() {
        _currentQuestionIndex++;
        _showFeedback = false;
        _selectedAnswer = null;
      });
      _generateOptions();
      _cardController.forward().then((_) {
        _cardController.reset();
      });
      _feedbackController.reset();
    } else {
      _showResults();
    }
  }

  void _showResults() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Quiz Tamamlandı!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Doğru Cevaplar: $_correctAnswers / $_totalQuestions'),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: _correctAnswers / _totalQuestions,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(
                _correctAnswers / _totalQuestions >= 0.7 
                    ? Colors.green 
                    : Colors.orange,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _correctAnswers / _totalQuestions >= 0.7 
                  ? 'Harika! 🎉' 
                  : 'Daha çok çalışmalısın! 💪',
              style: const TextStyle(fontSize: 18),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Ana Sayfa'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _initializeQuiz();
            },
            child: const Text('Tekrar Dene'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_quizWords.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Quiz'),
          backgroundColor: Colors.transparent,
          elevation: 0,
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF667eea), Color(0xFF764ba2)],
              ),
            ),
          ),
        ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF667eea), Color(0xFF764ba2)],
            ),
          ),
          child: const Center(
            child: Text(
              'Quiz için yeterli kelime yok!\nÖnce kelime ekleyin.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
              ),
            ),
          ),
        ),
      );
    }

    final currentWord = _quizWords[_currentQuestionIndex];
    final progress = (_currentQuestionIndex + 1) / _totalQuestions;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF667eea), Color(0xFF764ba2)],
            ),
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF667eea), Color(0xFF764ba2)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Progress bar
              Container(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Soru ${_currentQuestionIndex + 1} / $_totalQuestions',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'Puan: ${_correctAnswers * 10}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: progress,
                      backgroundColor: Colors.white.withOpacity(0.3),
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ],
                ),
              ),
              
              // Ana kart
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: AnimatedBuilder(
                    animation: _cardController,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: 1.0 - (_cardController.value * 0.1),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            gradient: LinearGradient(
                              colors: [
                                Color(currentWord.cardColor),
                                Color(currentWord.cardColor).withOpacity(0.8),
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // Artikel
                                if (currentWord.article != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      currentWord.article!.german,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                
                                const SizedBox(height: 16),
                                
                                // Almanca kelime
                                Text(
                                  currentWord.german,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 36,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                
                                const SizedBox(height: 8),
                                
                                // Kelime türü
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    currentWord.type.turkish,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                
                                const SizedBox(height: 32),
                                
                                // Soru
                                const Text(
                                  'Bu kelimenin Türkçe anlamı nedir?',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              
              // Seçenekler
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: _options.map((option) {
                    final isSelected = _selectedAnswer == option;
                    final isCorrect = option == currentWord.turkish;
                    Color? backgroundColor;
                    Color? textColor = Colors.white;
                    
                    if (_showFeedback) {
                      if (isCorrect) {
                        backgroundColor = Colors.green;
                      } else if (isSelected && !isCorrect) {
                        backgroundColor = Colors.red;
                      } else {
                        backgroundColor = Colors.white.withOpacity(0.2);
                        textColor = Colors.white70;
                      }
                    } else {
                      backgroundColor = Colors.white.withOpacity(0.2);
                    }
                    
                    return Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ElevatedButton(
                        onPressed: _showFeedback ? null : () => _selectAnswer(option),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: backgroundColor,
                          foregroundColor: textColor,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          option,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ).animate().fadeIn().slideY();
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
