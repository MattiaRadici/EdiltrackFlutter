class Fase {
  final int id;
  final String titolo;
  final String numeroFase;
  final String descrizione;
  final int cantiere;
  final bool terminata;

  Fase({
    required this.id,
    required this.titolo,
    required this.numeroFase,
    required this.descrizione,
    required this.cantiere,
    required this.terminata,
  });

  factory Fase.fromJson(Map<String, dynamic> json) {
    return Fase(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      titolo: json['titolo'] ?? '',
      numeroFase: json['numeroFase']?.toString() ?? '',
      descrizione: json['descrizione'] ?? '',
      cantiere: json['cantiere'] is int ? json['cantiere'] : int.tryParse(json['cantiere'].toString()) ?? 0,
      terminata: json['terminata'] ?? false,
    );
  }
}