class Problematica {
  final int id;
  final DateTime createdAt;
  final int validazione;
  final String descrizione;
  final int cantiere;
  final String emittente;
  final String? imgCantiere;
  final int fase;
  final String? commento;

  Problematica({
    required this.id,
    required this.createdAt,
    required this.validazione,
    required this.descrizione,
    required this.cantiere,
    required this.emittente,
    this.imgCantiere,
    required this.fase,
    this.commento,
  });

  factory Problematica.fromJson(Map<String, dynamic> json) {
    return Problematica(
      id: json['id'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
      validazione: json['validazione'] as int,
      descrizione: json['descrizione'] as String,
      cantiere: json['cantiere'] as int,
      emittente: json['emittente'] as String,
      imgCantiere: json['img_cantiere'] as String?,
      fase: json['fase'] as int,
      commento: json['commento'] as String?,
    );
  }
}