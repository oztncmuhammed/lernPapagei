import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/word.dart';
import '../models/article.dart';
import '../models/word_type.dart';
import '../models/verb.dart';
import '../providers/word_provider.dart';

class AddWordScreen extends StatefulWidget {
  const AddWordScreen({super.key});

  @override
  State<AddWordScreen> createState() => _AddWordScreenState();
}

class _AddWordScreenState extends State<AddWordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _germanController = TextEditingController();
  final _turkishController = TextEditingController();
  final _exampleSentenceController = TextEditingController();
  final _exampleTranslationController = TextEditingController();
  
  // Fiil alanları
  final _infinitiveController = TextEditingController();
  final _presentController = TextEditingController();
  final _pastController = TextEditingController();
  final _pastParticipleController = TextEditingController();
  final _verbMeaningController = TextEditingController();
  final _verbExampleController = TextEditingController();
  final _verbExampleTranslationController = TextEditingController();
  
  Article? _selectedArticle;
  WordType _selectedWordType = WordType.noun;
  int _difficulty = 1;
  bool _isVerb = false;

  @override
  void dispose() {
    _germanController.dispose();
    _turkishController.dispose();
    _exampleSentenceController.dispose();
    _exampleTranslationController.dispose();
    _infinitiveController.dispose();
    _presentController.dispose();
    _pastController.dispose();
    _pastParticipleController.dispose();
    _verbMeaningController.dispose();
    _verbExampleController.dispose();
    _verbExampleTranslationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Yeni Kelime Ekle'),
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
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF667eea),
              Color(0xFF764ba2),
            ],
          ),
        ),
        child: SafeArea(
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Temel bilgiler
                  _buildSection(
                    title: 'Temel Bilgiler',
                    children: [
                      _buildTextField(
                        controller: _germanController,
                        label: 'Almanca Kelime',
                        hint: 'Örn: Haus',
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Almanca kelime gerekli';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: _turkishController,
                        label: 'Türkçe Anlam',
                        hint: 'Örn: Ev',
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Türkçe anlam gerekli';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Kelime türü ve artikel
                  _buildSection(
                    title: 'Kelime Türü ve Artikel',
                    children: [
                      _buildWordTypeSelector(),
                      const SizedBox(height: 16),
                      if (_selectedWordType == WordType.noun)
                        _buildArticleSelector(),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Örnek cümle
                  _buildSection(
                    title: 'Örnek Cümle',
                    children: [
                      _buildTextField(
                        controller: _exampleSentenceController,
                        label: 'Almanca Örnek Cümle',
                        hint: 'Örn: Das Haus ist groß.',
                        maxLines: 2,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: _exampleTranslationController,
                        label: 'Türkçe Çeviri',
                        hint: 'Örn: Ev büyük.',
                        maxLines: 2,
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Fiil bilgileri
                  if (_selectedWordType == WordType.verb) ...[
                    _buildSection(
                      title: 'Fiil Bilgileri',
                      children: [
                        Row(
                          children: [
                            Checkbox(
                              value: _isVerb,
                              onChanged: (value) {
                                setState(() {
                                  _isVerb = value ?? false;
                                });
                              },
                            ),
                            const Text(
                              'Detaylı fiil bilgileri ekle',
                              style: TextStyle(color: Colors.white),
                            ),
                          ],
                        ),
                        
                        if (_isVerb) ...[
                          const SizedBox(height: 16),
                          _buildTextField(
                            controller: _infinitiveController,
                            label: 'Mastar',
                            hint: 'Örn: gehen',
                          ),
                          const SizedBox(height: 16),
                          _buildTextField(
                            controller: _presentController,
                            label: 'Şimdiki Zaman',
                            hint: 'Örn: geht',
                          ),
                          const SizedBox(height: 16),
                          _buildTextField(
                            controller: _pastController,
                            label: 'Geçmiş Zaman',
                            hint: 'Örn: ging',
                          ),
                          const SizedBox(height: 16),
                          _buildTextField(
                            controller: _pastParticipleController,
                            label: 'Geçmiş Zaman Ortacı',
                            hint: 'Örn: gegangen',
                          ),
                          const SizedBox(height: 16),
                          _buildTextField(
                            controller: _verbMeaningController,
                            label: 'Fiil Anlamı',
                            hint: 'Örn: gitmek',
                          ),
                          const SizedBox(height: 16),
                          _buildTextField(
                            controller: _verbExampleController,
                            label: 'Fiil Örnek Cümlesi',
                            hint: 'Örn: Ich gehe nach Hause.',
                            maxLines: 2,
                          ),
                          const SizedBox(height: 16),
                          _buildTextField(
                            controller: _verbExampleTranslationController,
                            label: 'Fiil Örnek Çevirisi',
                            hint: 'Örn: Eve gidiyorum.',
                            maxLines: 2,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
                  
                  // Zorluk seviyesi
                  _buildSection(
                    title: 'Zorluk Seviyesi',
                    children: [
                      Row(
                        children: List.generate(5, (index) {
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _difficulty = index + 1;
                              });
                            },
                            child: Container(
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: _difficulty > index 
                                    ? Colors.amber 
                                    : Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.star,
                                color: _difficulty > index 
                                    ? Colors.white 
                                    : Colors.white70,
                                size: 20,
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // Kaydet butonu
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _saveWord,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF667eea),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      child: const Text(
                        'Kelimeyi Kaydet',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ).animate().scale(delay: 200.ms),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(color: Colors.white70),
        hintStyle: const TextStyle(color: Colors.white60),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.white),
        ),
        filled: true,
        fillColor: Colors.white.withOpacity(0.1),
      ),
    );
  }

  Widget _buildWordTypeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Kelime Türü',
          style: TextStyle(color: Colors.white, fontSize: 16),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: WordType.values.map((type) {
            return FilterChip(
              label: Text(type.turkish),
              selected: _selectedWordType == type,
              onSelected: (selected) {
                setState(() {
                  _selectedWordType = type;
                  if (type != WordType.noun) {
                    _selectedArticle = null;
                  }
                });
              },
              backgroundColor: Colors.white.withOpacity(0.2),
              selectedColor: Colors.white.withOpacity(0.3),
              labelStyle: TextStyle(
                color: _selectedWordType == type ? Colors.white : Colors.white70,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildArticleSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Artikel',
          style: TextStyle(color: Colors.white, fontSize: 16),
        ),
        const SizedBox(height: 8),
        Row(
          children: Article.values.map((article) {
            return Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedArticle = article;
                  });
                },
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: _selectedArticle == article 
                        ? Color(article.color)
                        : Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _selectedArticle == article 
                          ? Colors.white 
                          : Colors.white.withOpacity(0.3),
                    ),
                  ),
                  child: Text(
                    article.german,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  void _saveWord() {
    if (_formKey.currentState!.validate()) {
      final now = DateTime.now();
      
      Verb? verb;
      if (_isVerb && _selectedWordType == WordType.verb) {
        verb = Verb(
          infinitive: _infinitiveController.text,
          present: _presentController.text,
          past: _pastController.text,
          pastParticiple: _pastParticipleController.text,
          turkishMeaning: _verbMeaningController.text,
          exampleSentence: _verbExampleController.text,
          exampleTranslation: _verbExampleTranslationController.text,
        );
      }
      
      final word = Word(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        german: _germanController.text,
        turkish: _turkishController.text,
        article: _selectedArticle,
        type: _selectedWordType,
        exampleSentence: _exampleSentenceController.text,
        exampleTranslation: _exampleTranslationController.text,
        verb: verb,
        difficulty: _difficulty,
        createdAt: now,
        lastReviewed: now,
      );
      
      context.read<WordProvider>().addWord(word);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kelime başarıyla eklendi!'),
          backgroundColor: Colors.green,
        ),
      );
      
      Navigator.pop(context);
    }
  }
}
