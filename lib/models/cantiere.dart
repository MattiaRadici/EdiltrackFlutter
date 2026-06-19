class Cantiere {
  final int id;
  final String nome;
  final String luogo;
  final String? imgCantiere;
  final bool dismesso;
  final String nomeCapocantiere;
  final int numeroDipendenti;

  Cantiere({
    required this.id,
    required this.nome,
    required this.luogo,
    this.imgCantiere,
    required this.dismesso,
    required this.nomeCapocantiere,
    required this.numeroDipendenti,
  });

  factory Cantiere.fromJson(
      Map<String, dynamic> json, {
        required String capocantiere,
        required int dipendentiCount,
      }) {
    return Cantiere(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      nome: json['nome'] ?? 'Senza nome',
      luogo: json['luogo'] ?? 'Luogo non specificato',
      imgCantiere: json['img_cantiere'],
      dismesso: json['dismesso'] ?? false,
      nomeCapocantiere: capocantiere,
      numeroDipendenti: dipendentiCount,
    );
  }
}