import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/word_provider.dart';
import '../models/article.dart';
import '../models/word_type.dart';

class FilterChips extends StatelessWidget {
  const FilterChips({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<WordProvider>(
      builder: (context, wordProvider, child) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              // Favoriler filtresi
              FilterChip(
                label: const Text('⭐ Favoriler'),
                selected: wordProvider.showFavoritesOnly,
                onSelected: (selected) {
                  wordProvider.toggleFavoritesOnly();
                },
                backgroundColor: Colors.white.withOpacity(0.8),
                selectedColor: Colors.amber.withOpacity(0.3),
                checkmarkColor: Colors.amber[800],
              ),
              
              const SizedBox(width: 8),
              
              // Artikel filtreleri
              ...Article.values.map((article) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(
                      article.german,
                      style: TextStyle(
                        color: wordProvider.selectedArticle == article.german
                            ? Colors.white
                            : Color(article.color),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    selected: wordProvider.selectedArticle == article.german,
                    onSelected: (selected) {
                      wordProvider.updateArticleFilter(
                        selected ? article.german : null,
                      );
                    },
                    backgroundColor: Colors.white.withOpacity(0.8),
                    selectedColor: Color(article.color),
                    checkmarkColor: Colors.white,
                  ),
                );
              }).toList(),
              
              const SizedBox(width: 8),
              
              // Kelime türü filtreleri
              ...WordType.values.take(4).map((type) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(type.turkish),
                    selected: wordProvider.selectedWordType == type.name,
                    onSelected: (selected) {
                      wordProvider.updateWordTypeFilter(
                        selected ? type.name : null,
                      );
                    },
                    backgroundColor: Colors.white.withOpacity(0.8),
                    selectedColor: Colors.green.withOpacity(0.3),
                    checkmarkColor: Colors.green[800],
                  ),
                );
              }).toList(),
              
              const SizedBox(width: 8),
              
              // Filtreleri temizle
              if (wordProvider.selectedArticle != null ||
                  wordProvider.selectedWordType != null ||
                  wordProvider.showFavoritesOnly)
                FilterChip(
                  label: const Text('Temizle'),
                  selected: false,
                  onSelected: (selected) {
                    wordProvider.clearFilters();
                  },
                  backgroundColor: Colors.white.withOpacity(0.8),
                  deleteIcon: const Icon(Icons.clear, size: 18),
                ),
            ],
          ),
        );
      },
    );
  }
}
