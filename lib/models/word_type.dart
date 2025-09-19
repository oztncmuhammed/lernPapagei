enum WordType {
  noun('İsim'),
  verb('Fiil'),
  adjective('Sıfat'),
  adverb('Zarf'),
  preposition('Edat'),
  conjunction('Bağlaç'),
  pronoun('Zamir'),
  interjection('Ünlem');

  const WordType(this.turkish);
  
  final String turkish;
}
