import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/word_provider.dart';
import '../models/article.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('İstatistikler'),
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
          child: Consumer<WordProvider>(
            builder: (context, wordProvider, child) {
              final stats = wordProvider.userStats;
              final words = wordProvider.words;
              
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Genel istatistikler
                    _buildStatsCard(
                      title: 'Genel İstatistikler',
                      children: [
                        _buildStatRow('Toplam Kelime', '${words.length}'),
                        _buildStatRow('Öğrenilen Kelime', '${stats.totalWordsLearned}'),
                        _buildStatRow('Gözden Geçirilen', '${stats.totalWordsReviewed}'),
                        _buildStatRow('Toplam Puan', '${stats.totalPoints}'),
                        _buildStatRow('Seviye', '${stats.level}'),
                        _buildStatRow('Günlük Seri', '${stats.streakDays} gün'),
                      ],
                    ).animate().fadeIn(),
                    
                    const SizedBox(height: 20),
                    
                    // Günlük hedef
                    _buildStatsCard(
                      title: 'Günlük Hedef',
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${stats.wordsLearnedToday} / ${stats.dailyGoal}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  LinearProgressIndicator(
                                    value: stats.dailyGoalProgress.clamp(0.0, 1.0),
                                    backgroundColor: Colors.white.withOpacity(0.3),
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      stats.dailyGoalProgress >= 1.0 
                                          ? Colors.green 
                                          : Colors.orange,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => _showDailyGoalDialog(context, stats.dailyGoal),
                              icon: const Icon(Icons.edit, color: Colors.white),
                            ),
                          ],
                        ),
                      ],
                    ).animate().fadeIn(delay: 200.ms),
                    
                    const SizedBox(height: 20),
                    
                    // Kelime türü dağılımı
                    _buildStatsCard(
                      title: 'Kelime Türü Dağılımı',
                      children: [
                        SizedBox(
                          height: 200,
                          child: PieChart(
                            PieChartData(
                              sections: _buildWordTypeChart(words),
                              centerSpaceRadius: 40,
                              sectionsSpace: 2,
                            ),
                          ),
                        ),
                      ],
                    ).animate().fadeIn(delay: 400.ms),
                    
                    const SizedBox(height: 20),
                    
                    // Artikel dağılımı
                    _buildStatsCard(
                      title: 'Artikel Dağılımı',
                      children: [
                        SizedBox(
                          height: 200,
                          child: PieChart(
                            PieChartData(
                              sections: _buildArticleChart(words),
                              centerSpaceRadius: 40,
                              sectionsSpace: 2,
                            ),
                          ),
                        ),
                      ],
                    ).animate().fadeIn(delay: 600.ms),
                    
                    const SizedBox(height: 20),
                    
                    // Öğrenme durumu
                    _buildStatsCard(
                      title: 'Öğrenme Durumu',
                      children: [
                        ...words.take(10).map((word) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    word.german,
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ),
                                SizedBox(
                                  width: 100,
                                  child: LinearProgressIndicator(
                                    value: word.masteryLevel,
                                    backgroundColor: Colors.white.withOpacity(0.3),
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      word.masteryLevel >= 0.8 
                                          ? Colors.green 
                                          : word.masteryLevel >= 0.6 
                                              ? Colors.orange 
                                              : Colors.red,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${(word.masteryLevel * 100).toInt()}%',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ],
                    ).animate().fadeIn(delay: 800.ms),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildStatsCard({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 16,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  List<PieChartSectionData> _buildWordTypeChart(List words) {
    final typeCounts = <String, int>{};
    for (final word in words) {
      typeCounts[word.type.turkish] = (typeCounts[word.type.turkish] ?? 0) + 1;
    }
    
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.red,
      Colors.teal,
      Colors.pink,
      Colors.indigo,
    ];
    
    int colorIndex = 0;
    return typeCounts.entries.map((entry) {
      return PieChartSectionData(
        color: colors[colorIndex % colors.length],
        value: entry.value.toDouble(),
        title: '${entry.key}\n${entry.value}',
        radius: 50,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();
  }

  List<PieChartSectionData> _buildArticleChart(List words) {
    final articleCounts = <String, int>{};
    for (final word in words) {
      if (word.article != null) {
        articleCounts[word.article!.german] = (articleCounts[word.article!.german] ?? 0) + 1;
      }
    }
    
    return articleCounts.entries.map((entry) {
      final article = Article.values.firstWhere((a) => a.german == entry.key);
      return PieChartSectionData(
        color: Color(article.color),
        value: entry.value.toDouble(),
        title: '${entry.key}\n${entry.value}',
        radius: 50,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();
  }

  void _showDailyGoalDialog(BuildContext context, int currentGoal) {
    final controller = TextEditingController(text: currentGoal.toString());
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Günlük Hedef'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Günlük kelime hedefi',
            hintText: 'Örn: 10',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () {
              final newGoal = int.tryParse(controller.text) ?? currentGoal;
              context.read<WordProvider>().updateDailyGoal(newGoal);
              Navigator.pop(context);
            },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
  }
}
