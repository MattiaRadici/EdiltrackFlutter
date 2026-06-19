import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/utente.dart';
import '../models/cantiere.dart';
import '../models/fase.dart';
import '../models/problematica.dart';

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  // Autenticazione
  Future<AuthResponse> login(String email, String password) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> recuperaPassword(String email) async {
    await _client.auth.resetPasswordForEmail(email);
  }

  Future<void> logout() async {
    await _client.auth.signOut();
  }

  // Lettura Dati Utente
  Future<Utente?> getUtenteProfilo(String uid) async {
    final response = await _client
        .from('utente')
        .select()
        .eq('uid', uid)
        .maybeSingle();

    if (response == null) return null;
    return Utente.fromJson(response);
  }

  // --- FETCH DEI CANTIERI ATTIVI ---
  Future<List<Cantiere>> getCantieriAttivi() async {
    try {
      final cantieriRes = await _client
          .from('cantiere')
          .select()
          .eq('dismesso', false)
          .order('created_at', ascending: false);

      final List<dynamic> cantieriList = cantieriRes;
      if (cantieriList.isEmpty) return [];

      final List<int> cantieriIds = cantieriList.map<int>((c) => c['id']).toList();

      final ponteRes = await _client
          .from('utente_cantiere')
          .select()
          .inFilter('id_cantiere', cantieriIds);

      final List<dynamic> collegamenti = ponteRes;

      final Set<String> utentiIds = collegamenti.map((uc) => uc['uid'].toString()).toSet();

      List<dynamic> utentiList = [];
      if (utentiIds.isNotEmpty) {
        final utentiRes = await _client
            .from('utente')
            .select()
            .inFilter('uid', utentiIds.toList());
        utentiList = utentiRes;
      }

      List<Cantiere> risultati = [];

      for (var cJson in cantieriList) {
        final int cantiereId = cJson['id'];
        final operaiCantiere = collegamenti.where((uc) => uc['id_cantiere'] == cantiereId).toList();
        final int conteggio = operaiCantiere.length;
        String nomeCapo = 'Non assegnato';

        for (var coll in operaiCantiere) {
          final String uidStr = coll['uid'].toString();
          Map<String, dynamic>? utenteDati;
          for (var u in utentiList) {
            if (u['uid'].toString() == uidStr) {
              utenteDati = u as Map<String, dynamic>;
              break;
            }
          }

          if (utenteDati != null && utenteDati['ruolo'] == 1) {
            nomeCapo = '${utenteDati['nome']} ${utenteDati['cognome']}';
            break;
          }
        }

        risultati.add(Cantiere.fromJson(
          cJson,
          capocantiere: nomeCapo,
          dipendentiCount: conteggio,
        ));
      }

      return risultati;
    } catch (e) {
      throw Exception('Errore durante l\'estrazione e calcolo dei cantieri: $e');
    }
  }

  // --- FETCH CANTIERI ASSEGNATI ALL'UTENTE CORRENTE ---
  Future<List<Cantiere>> getCantieriAssegnati() async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return [];

      // 1. Trova gli ID dei cantieri associati all'utente
      final ponteRes = await _client
          .from('utente_cantiere')
          .select('id_cantiere')
          .eq('uid', userId);

      final List<int> cantieriIds = (ponteRes as List).map<int>((e) => e['id_cantiere'] as int).toList();

      if (cantieriIds.isEmpty) return [];

      // 2. Estrae i dati dei cantieri (solo quelli attivi)
      final cantieriRes = await _client
          .from('cantiere')
          .select()
          .eq('dismesso', false)
          .inFilter('id', cantieriIds)
          .order('created_at', ascending: false);

      // Compilazione DTO ottimizzata (Capocantiere e conteggi ignorati perché non necessari nella card di selezione)
      return (cantieriRes as List).map((json) => Cantiere.fromJson(
        json,
        capocantiere: '',
        dipendentiCount: 0,
      )).toList();

    } catch (e) {
      throw Exception('Errore recupero cantieri assegnati: $e');
    }
  }

  // Lettura Fasi per specifico cantiere
  Future<List<Fase>> getFasiCantiere(String idCantiere) async {
    final response = await _client
        .from('fase')
        .select()
        .eq('cantiere', idCantiere);

    return (response as List).map((json) => Fase.fromJson(json)).toList();
  }

  // --- INSERIMENTO NUOVA PROBLEMATICA ---
  Future<void> inserisciProblematica({
    required int validazione,
    required String descrizione,
    required int cantiere,
    required int fase,
    String? imgCantiere,
    String? commento,
  }) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) throw Exception('Utente non autenticato');

      await _client.from('problematica').insert({
        'validazione': validazione,
        'descrizione': descrizione,
        'cantiere': cantiere,
        'emittente': userId,
        'img_cantiere': imgCantiere,
        'fase': fase,
        'commento': commento,
      });
    } catch (e) {
      throw Exception('Errore inserimento problematica: $e');
    }
  }

  // --- FETCH DEGLI OPERAI ---
  Future<List<Utente>> getOperai() async {
    try {
      final userId = _client.auth.currentUser?.id;
      var query = _client.from('utente').select();

      if (userId != null) {
        query = query.neq('uid', userId);
      }

      final response = await query.order('nome', ascending: true);
      return (response as List).map((json) => Utente.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Errore durante il recupero dei dipendenti: $e');
    }
  }

  // --- FETCH UTENTI FILTRATI PER RUOLO ---
  Future<List<Utente>> getUtentiPerRuolo(int ruolo) async {
    try {
      final response = await _client
          .from('utente')
          .select()
          .eq('ruolo', ruolo)
          .order('nome', ascending: true);

      return (response as List).map((json) => Utente.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Errore durante il recupero degli utenti per ruolo: $e');
    }
  }

  Future<void> updateDipendente({
    required String uid,
    required String nome,
    required String cognome,
    required int ruolo,
  }) async {
    try {
      await _client
          .from('utente')
          .update({
        'nome': nome,
        'cognome': cognome,
        'ruolo': ruolo,
      })
          .eq('uid', uid);
    } catch (e) {
      throw Exception('Errore durante l\'aggiornamento del dipendente: $e');
    }
  }

  Future<void> updateProfilo({
    required String uid,
    required String nome,
    required String cognome,
    String? img,
  }) async {
    try {
      final Map<String, dynamic> data = {
        'nome': nome,
        'cognome': cognome,
      };
      if (img != null) {
        data['img'] = img;
      }
      await _client.from('utente').update(data).eq('uid', uid);
    } catch (e) {
      throw Exception('Errore aggiornamento profilo: $e');
    }
  }

  Future<void> updatePassword(String newPassword) async {
    try {
      await _client.auth.updateUser(
        UserAttributes(password: newPassword),
      );
    } catch (e) {
      throw Exception('Errore aggiornamento password: $e');
    }
  }

  Future<void> deleteUtente(String uid) async {
    try {
      await _client.from('utente').delete().eq('uid', uid);
    } catch (e) {
      throw Exception('Errore durante l\'eliminazione dell\'account: $e');
    }
  }

  // ===========================================================================
  // METODI ATOMICI PER L'INSERIMENTO DEL CANTIERE
  // ===========================================================================

  Future<String?> uploadImmagine(File imageFile, {String bucketName = 'cantieri'}) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final estensione = imageFile.path.split('.').last;
      final fileName = 'img_$timestamp.$estensione';

      await _client.storage.from(bucketName).upload(
        fileName,
        imageFile,
        fileOptions: const FileOptions(cacheControl: '3600', upsert: false),
      );

      return fileName;
    } catch (e) {
      throw Exception('Errore caricamento immagine: $e');
    }
  }

  Future<int> insertCantiere({
    required String nome,
    required String luogo,
    String? imgCantiere,
    required bool dismesso,
  }) async {
    try {
      final response = await _client.from('cantiere').insert({
        'nome': nome,
        'luogo': luogo,
        'img_cantiere': imgCantiere,
        'dismesso': dismesso,
      }).select('id').single();

      return response['id'] as int;
    } catch (e) {
      throw Exception('Errore inserimento cantiere: $e');
    }
  }

  Future<void> associaUtenteACantiere(String uid, int idCantiere) async {
    try {
      await _client.from('utente_cantiere').insert({
        'uid': uid,
        'id_cantiere': idCantiere,
        'operativo': true,
      });
    } catch (e) {
      throw Exception('Errore associazione utente al cantiere: $e');
    }
  }

  Future<void> insertFase(Fase fase) async {
    try {
      await _client.from('fase').insert({
        'cantiere': fase.cantiere,
        'numeroFase': fase.numeroFase,
        'titolo': fase.titolo,
        'descrizione': fase.descrizione,
        'terminata': fase.terminata,
      });
    } catch (e) {
      throw Exception('Errore inserimento fase: $e');
    }
  }

  // ===========================================================================
  // ORCHESTRATORE SALVATAGGIO COMPLETO
  // ===========================================================================

  Future<void> salvaCantiereCompleto({
    required String nome,
    required String luogo,
    required bool dismesso,
    File? immagine,
    required String capocantiereId,
    required List<String> operaiIds,
    required List<Fase> fasi,
  }) async {
    try {
      String? fileName;
      if (immagine != null) {
        fileName = await uploadImmagine(immagine);
      }

      final idCantiere = await insertCantiere(
        nome: nome,
        luogo: luogo,
        imgCantiere: fileName,
        dismesso: dismesso,
      );

      await associaUtenteACantiere(capocantiereId, idCantiere);

      for (String uid in operaiIds) {
        await associaUtenteACantiere(uid, idCantiere);
      }

      for (Fase fase in fasi) {
        final faseDaSalvare = Fase(
          id: fase.id,
          titolo: fase.titolo,
          numeroFase: fase.numeroFase,
          descrizione: fase.descrizione,
          cantiere: idCantiere,
          terminata: fase.terminata,
        );
        await insertFase(faseDaSalvare);
      }
    } catch (e) {
      throw Exception('Errore durante il salvataggio completo del cantiere: $e');
    }
  }

  // --- FETCH PROBLEMATICHE ---
  Future<List<Problematica>> getProblematiche({
    String? searchQuery,
    int? stato,
    required bool isMittente,
    int? cantiereId,
  }) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return [];

      var query = _client.from('problematica').select();

      if (cantiereId != null) {
        query = query.eq('cantiere', cantiereId);
      } else if (!isMittente) {
        query = query.eq('emittente', userId);
      } else {
        final cantieri = await getCantieriAttivi();
        final List<int> cantieriIds = cantieri.map((c) => c.id).toList();

        if (cantieriIds.isEmpty) return [];
        query = query.inFilter('cantiere', cantieriIds);
      }

      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        query = query.ilike('descrizione', '%${searchQuery.trim()}%');
      }
      if (stato != null) {
        query = query.eq('validazione', stato);
      }

      final response = await query.order('id', ascending: false);
      return (response as List).map((json) => Problematica.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Errore durante il recupero delle problematiche: $e');
    }
  }

  // --- SINCRONIZZAZIONE FASI ---
  Future<void> sincronizzaFasiCantiere({
    required int idCantiere,
    required List<Fase> fasiAggiornate,
  }) async {
    try {
      final fasiAttuali = await getFasiCantiere(idCantiere.toString());
      final List<int> idAttuali = fasiAttuali.map((f) => f.id).toList();
      final List<int> idNuove = fasiAggiornate.map((f) => f.id).toList();

      final daEliminare = idAttuali.where((id) => !idNuove.contains(id)).toList();
      for (int idFase in daEliminare) {
        await _client.from('fase').delete().eq('id', idFase);
      }

      for (Fase fase in fasiAggiornate) {
        if (idAttuali.contains(fase.id)) {
          await _client.from('fase').update({
            'titolo': fase.titolo,
            'descrizione': fase.descrizione,
            'numeroFase': fase.numeroFase,
            'terminata': fase.terminata,
          }).eq('id', fase.id);
        } else {
          await _client.from('fase').insert({
            'cantiere': idCantiere,
            'numeroFase': fase.numeroFase,
            'titolo': fase.titolo,
            'descrizione': fase.descrizione,
            'terminata': false,
          });
        }
      }
    } catch (e) {
      throw Exception('Errore durante la sincronizzazione delle fasi: $e');
    }
  }

  // ===========================================================================
  // GESTIONE AGGIORNAMENTO UTENTI-CANTIERE (AGGIUNTO)
  // ===========================================================================

  Future<List<String>> getOperatori(int cantId) async {
    try {
      final response = await _client
          .from('utente_cantiere')
          .select('uid')
          .eq('id_cantiere', cantId);
      return (response as List).map((e) => e['uid'].toString()).toList();
    } catch (e) {
      throw Exception('Errore recupero operatori: $e');
    }
  }

  Future<String> getCapoUid(int cantId) async {
    try {
      final uids = await getOperatori(cantId);
      if (uids.isEmpty) return "";

      final response = await _client
          .from('utente')
          .select('uid')
          .inFilter('uid', uids)
          .eq('ruolo', 1)
          .maybeSingle();

      return response != null ? response['uid'].toString() : "";
    } catch (e) {
      throw Exception('Errore recupero UID Capocantiere: $e');
    }
  }

  Future<String> getNomeUtente(String uid) async {
    try {
      final response = await _client
          .from('utente')
          .select('nome, cognome')
          .eq('uid', uid)
          .maybeSingle();
      if (response != null) {
        return '${response['nome']} ${response['cognome']}';
      }
      return 'Utente non trovato';
    } catch (e) {
      return 'Errore';
    }
  }

  Future<void> rimuoviUtenteDaCantiere(String utenteId, int cantiereId) async {
    try {
      await _client
          .from('utente_cantiere')
          .delete()
          .eq('uid', utenteId)
          .eq('id_cantiere', cantiereId);
    } catch (e) {
      throw Exception('Errore rimozione utente: $e');
    }
  }

  Future<bool> aggiornaCapocantiere(int cantiereId, String nuovoCapoId) async {
    try {
      final vecchioCapo = await getCapoUid(cantiereId);

      if (vecchioCapo.isNotEmpty && vecchioCapo != nuovoCapoId) {
        await rimuoviUtenteDaCantiere(vecchioCapo, cantiereId);
      }

      final operatori = await getOperatori(cantiereId);
      if (!operatori.contains(nuovoCapoId)) {
        await associaUtenteACantiere(nuovoCapoId, cantiereId);
      }
      return true;
    } catch (e) {
      throw Exception('Errore aggiornamento capocantiere: $e');
    }
  }

  Future<bool> aggiornaListaOperaiCantiere(int cantiereId, List<String> nuovaListaIds) async {
    try {
      final operatoriAttuali = await getOperatori(cantiereId);
      final idCapo = await getCapoUid(cantiereId);

      final operaiAttuali = operatoriAttuali.where((id) => id != idCapo).toList();

      final daAggiungere = nuovaListaIds.where((id) => !operaiAttuali.contains(id)).toList();
      final daRimuovere = operaiAttuali.where((id) => !nuovaListaIds.contains(id)).toList();

      for (var id in daRimuovere) {
        await rimuoviUtenteDaCantiere(id, cantiereId);
      }
      for (var id in daAggiungere) {
        await associaUtenteACantiere(id, cantiereId);
      }
      return true;
    } catch (e) {
      throw Exception('Errore aggiornamento lista operai: $e');
    }
  }

  // --- AGGIORNAMENTO STATO PROBLEMATICA ---
  Future<void> updateStatoProblematica({
    required int idProblematica,
    required int nuovoStato,
    required String commento,
  }) async {
    try {
      await _client.from('problematica').update({
        'validazione': nuovoStato,
        'commento': commento,
      }).eq('id', idProblematica);
    } catch (e) {
      throw Exception('Errore durante l\'aggiornamento della problematica: $e');
    }
  }
}