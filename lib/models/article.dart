enum Article {
  der('der', 'Erkek'),
  die('die', 'Dişi'),
  das('das', 'Nötr');

  const Article(this.german, this.turkish);
  
  final String german;
  final String turkish;
  
  // Artikel renkleri
  static const Map<Article, int> colors = {
    Article.der: 0xFF2196F3, // Mavi
    Article.die: 0xFFE91E63, // Pembe
    Article.das: 0xFFFFC107, // Sarı
  };
  
  int get color => colors[this] ?? 0xFF757575;
}
