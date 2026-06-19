import 'package:ediltrackflutter/utils/user_role.dart';

class Utente {
  final String uid;
  final String nome;
  final String cognome;
  final UserRole ruolo;
  final String? img;

  Utente({
    required this.uid,
    required this.nome,
    required this.cognome,
    required this.ruolo,
    this.img,
  });

  factory Utente.fromJson(Map<String, dynamic> json) {
    return Utente(
      uid: json['uid'] as String,
      nome: json['nome'] as String,
      cognome: json['cognome'] as String,
      ruolo: UserRole.fromId(json['ruolo'] as int),
      img: json['img'] as String?,
    );
  }
}