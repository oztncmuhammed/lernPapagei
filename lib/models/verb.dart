class Verb {
  final String infinitive; // Mastar hali (gehen)
  final String present; // Şimdiki zaman (geht)
  final String past; // Geçmiş zaman (ging)
  final String pastParticiple; // Geçmiş zaman ortacı (gegangen)
  final String turkishMeaning;
  final String exampleSentence;
  final String exampleTranslation;

  const Verb({
    required this.infinitive,
    required this.present,
    required this.past,
    required this.pastParticiple,
    required this.turkishMeaning,
    required this.exampleSentence,
    required this.exampleTranslation,
  });

  factory Verb.fromJson(Map<String, dynamic> json) {
    return Verb(
      infinitive: json['infinitive'] ?? '',
      present: json['present'] ?? '',
      past: json['past'] ?? '',
      pastParticiple: json['pastParticiple'] ?? '',
      turkishMeaning: json['turkishMeaning'] ?? '',
      exampleSentence: json['exampleSentence'] ?? '',
      exampleTranslation: json['exampleTranslation'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'infinitive': infinitive,
      'present': present,
      'past': past,
      'pastParticiple': pastParticiple,
      'turkishMeaning': turkishMeaning,
      'exampleSentence': exampleSentence,
      'exampleTranslation': exampleTranslation,
    };
  }
}
