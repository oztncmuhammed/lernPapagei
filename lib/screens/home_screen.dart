import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/word_provider.dart';
import '../widgets/word_card.dart';
import '../widgets/search_bar.dart' as custom;
import '../widgets/filter_chips.dart';
import '../widgets/stats_summary.dart';
import 'quiz_screen.dart';
import 'word_detail_screen.dart';
import 'add_word_screen.dart';
import 'stats_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _fabController;
  late AnimationController _cardController;
  int _currentCardIndex = 0;

  @override
  void initState() {
    super.initState();
    _fabController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _cardController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    // Verileri yükle
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WordProvider>().loadWords();
      context.read<WordProvider>().loadUserStats();
    });
  }

  @override
  void dispose() {
    _fabController.dispose();
    _cardController.dispose();
    super.dispose();
  }

  void _nextCard() {
    if (_currentCardIndex < context.read<WordProvider>().filteredWords.length - 1) {
      setState(() {
        _currentCardIndex++;
      });
      _cardController.forward().then((_) {
        _cardController.reset();
      });
    }
  }

  void _previousCard() {
    if (_currentCardIndex > 0) {
      setState(() {
        _currentCardIndex--;
      });
      _cardController.forward().then((_) {
        _cardController.reset();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF667eea),
              Color(0xFF764ba2),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Üst kısım - Başlık ve istatistikler
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'LernPapagei',
                              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ).animate().fadeIn().slideX(),
                            Text(
                              'Almanca öğrenmeye hazır mısın?',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.white70,
                              ),
                            ).animate(delay: 200.ms).fadeIn().slideX(),
                          ],
                        ),
                        IconButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const StatsScreen(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.analytics_outlined, color: Colors.white),
                        ).animate().scale(),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const StatsSummary(),
                  ],
                ),
              ),
              
              // Arama ve filtreleme
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    const custom.SearchBar(),
                    const SizedBox(height: 12),
                    const FilterChips(),
                  ],
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Kelime kartları
              Expanded(
                child: Consumer<WordProvider>(
                  builder: (context, wordProvider, child) {
                    if (wordProvider.filteredWords.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.search_off,
                              size: 64,
                              color: Colors.white.withOpacity(0.7),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              wordProvider.words.isEmpty 
                                  ? 'Henüz kelime eklenmemiş'
                                  : 'Arama kriterlerine uygun kelime bulunamadı',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const AddWordScreen(),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.add),
                              label: const Text('Kelime Ekle'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: const Color(0xFF667eea),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return Stack(
                      children: [
                        // Ana kart
                        if (_currentCardIndex < wordProvider.filteredWords.length)
                          Positioned.fill(
                            child: WordCard(
                              word: wordProvider.filteredWords[_currentCardIndex],
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => WordDetailScreen(
                                      word: wordProvider.filteredWords[_currentCardIndex],
                                    ),
                                  ),
                                );
                              },
                              onSwipeLeft: _nextCard,
                              onSwipeRight: _previousCard,
                            ).animate(controller: _cardController)
                              .scale()
                              .fadeIn(),
                          ),
                        
                        // Navigasyon butonları
                        Positioned(
                          bottom: 20,
                          left: 20,
                          right: 20,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              FloatingActionButton(
                                mini: true,
                                onPressed: _currentCardIndex > 0 ? _previousCard : null,
                                backgroundColor: Colors.white.withOpacity(0.9),
                                child: const Icon(Icons.arrow_back, color: Color(0xFF667eea)),
                              ),
                              Text(
                                '${_currentCardIndex + 1} / ${wordProvider.filteredWords.length}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              FloatingActionButton(
                                mini: true,
                                onPressed: _currentCardIndex < wordProvider.filteredWords.length - 1 
                                    ? _nextCard 
                                    : null,
                                backgroundColor: Colors.white.withOpacity(0.9),
                                child: const Icon(Icons.arrow_forward, color: Color(0xFF667eea)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: "quiz",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const QuizScreen(),
                ),
              );
            },
            backgroundColor: Colors.orange,
            child: const Icon(Icons.quiz, color: Colors.white),
          ).animate().scale(delay: 300.ms),
          const SizedBox(height: 16),
          FloatingActionButton(
            heroTag: "add",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddWordScreen(),
                ),
              );
            },
            backgroundColor: Colors.white,
            child: const Icon(Icons.add, color: Color(0xFF667eea)),
          ).animate().scale(),
        ],
      ),
    );
  }
}
