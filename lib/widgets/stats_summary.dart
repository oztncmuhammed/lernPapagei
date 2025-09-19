import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/word_provider.dart';

class StatsSummary extends StatelessWidget {
  const StatsSummary({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<WordProvider>(
      builder: (context, wordProvider, child) {
        final stats = wordProvider.userStats;
        
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              // Günlük hedef
              Expanded(
                child: _buildStatItem(
                  icon: Icons.today,
                  title: 'Günlük Hedef',
                  value: '${stats.wordsLearnedToday}/${stats.dailyGoal}',
                  progress: stats.dailyGoalProgress,
                  color: Colors.blue,
                ),
              ),
              
              const SizedBox(width: 16),
              
              // Seri
              Expanded(
                child: _buildStatItem(
                  icon: Icons.local_fire_department,
                  title: 'Seri',
                  value: '${stats.streakDays} gün',
                  progress: stats.streakDays / 30.0, // 30 günlük maksimum
                  color: Colors.orange,
                ),
              ),
              
              const SizedBox(width: 16),
              
              // Toplam puan
              Expanded(
                child: _buildStatItem(
                  icon: Icons.stars,
                  title: 'Puan',
                  value: '${stats.totalPoints}',
                  progress: (stats.totalPoints % 100) / 100.0,
                  color: Colors.purple,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String title,
    required String value,
    required double progress,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(
          icon,
          color: Colors.white,
          size: 24,
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 4,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(2),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: progress.clamp(0.0, 1.0),
            child: Container(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
