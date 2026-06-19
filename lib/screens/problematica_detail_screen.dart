import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/problematica.dart';
import '../services/supabase_service.dart';
import '../utils/user_role.dart'; // Importa il tuo enum

class ProblematicaDetailScreen extends StatefulWidget {
  final Problematica problematica;

  const ProblematicaDetailScreen({super.key, required this.problematica});

  @override
  State<ProblematicaDetailScreen> createState() => _ProblematicaDetailScreenState();
}

class _ProblematicaDetailScreenState extends State<ProblematicaDetailScreen> {
  final SupabaseService _api = SupabaseService();

  String _nomeCantiere = 'Caricamento...';
  String _nomeMittente = 'Caricamento...';

  // CORREZIONE: Usa il tipo UserRole invece di int
  UserRole? _ruoloUtenteLoggato;

  bool _isLoading = true;
  bool _isSaving = false;

  final TextEditingController _commentoController = TextEditingController();
  int _statoSelezionato = 0; // Validazione (0, 1, 2, 3)

  @override
  void initState() {
    super.initState();
    _statoSelezionato = widget.problematica.validazione;
    if (widget.problematica.commento != null) {
      _commentoController.text = widget.problematica.commento!;
    }
    _caricaDati();
  }

  @override
  void dispose() {
    _commentoController.dispose();
    super.dispose();
  }

  Future<void> _caricaDati() async {
    try {
      // 1. Recupera ID utente loggato e suo ruolo
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        final utenteProfilo = await _api.getUtenteProfilo(user.id);
        _ruoloUtenteLoggato = utenteProfilo?.ruolo;
      }

      // 2. Recupera Nome Cantiere
      final cantieri = await _api.getCantieriAttivi();
      final cantiere = cantieri.where((c) => c.id == widget.problematica.cantiere).firstOrNull;
      _nomeCantiere = cantiere != null ? cantiere.nome : 'Cantiere non trovato';

      // 3. Recupera Nome Mittente (Emittente)
      final nome = await _api.getNomeUtente(widget.problematica.emittente);
      _nomeMittente = nome;

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _nomeCantiere = 'Errore';
          _nomeMittente = 'Errore';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _salvaModifiche() async {
    setState(() => _isSaving = true);
    try {
      await _api.updateStatoProblematica(
        idProblematica: widget.problematica.id,
        nuovoStato: _statoSelezionato,
        commento: _commentoController.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Aggiornato con successo!')),
        );
        Navigator.pop(context, true); // Ritorna 'true' per indicare un refresh necessario
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Errore salvataggio: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // Helper per Colori e Testi dello Stato (Ricalca il Kotlin enum)
  String _getStatoTesto(int validazione) {
    switch (validazione) {
      case 0: return 'NON LETTO';
      case 1: return 'DA CONTROLLARE';
      case 2: return 'ERRORE';
      case 3: return 'APPROVATO';
      default: return 'SCONOSCIUTO';
    }
  }

  Color _getStatoColore(int validazione) {
    switch (validazione) {
      case 0: return Colors.grey.shade600;
      case 1: return const Color(0xFFFFC107); // Giallo
      case 2: return Colors.red;
      case 3: return Colors.green;
      default: return Colors.black;
    }
  }

  // --- COSTRUZIONE UI PANNELLO CAPOCANTIERE ---
  Widget _buildPannelloGestione() {
    if (_isLoading) return const SizedBox.shrink();

    // CORREZIONE: Verifica l'ID del ruolo (1 = CapoCantiere)
    if (_ruoloUtenteLoggato?.id != 1) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Divider(height: 32, thickness: 1),
            const Text('Note o Commenti del Capocantiere', style: TextStyle(color: Colors.grey, fontSize: 14)),
            const SizedBox(height: 8),
            Text(
              _commentoController.text.isEmpty ? 'Nessuna nota presente.' : _commentoController.text,
              style: const TextStyle(fontSize: 16, color: Colors.black87),
            ),
          ],
        ),
      );
    }

    // Se Admin/Capocantiere (ruolo == 1), mostra i controlli attivi
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Divider(height: 32, thickness: 1),
          const Text(
            'Gestione Problematica',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
          ),
          const SizedBox(height: 16),

          // Dropdown Selezione Azione
          DropdownButtonFormField<int>(
            value: _statoSelezionato,
            decoration: const InputDecoration(
              labelText: 'Seleziona Azione',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            items: [0, 1, 2, 3].map((int valore) {
              return DropdownMenuItem<int>(
                value: valore,
                child: Text(_getStatoTesto(valore)),
              );
            }).toList(),
            onChanged: (int? newValue) {
              if (newValue != null) {
                setState(() {
                  _statoSelezionato = newValue;
                });
              }
            },
          ),
          const SizedBox(height: 16),

          // Note
          TextField(
            controller: _commentoController,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Note o Commenti',
              alignLabelWithHint: true,
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),

          // Bottone Conferma
          SizedBox(
            height: 55,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _salvaModifiche,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5E17EB), // Viola per il bottone di conferma
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: _isSaving
                  ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('CONFERMA MODIFICHE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Risoluzione URL immagine
    String? imageUrl;
    if (widget.problematica.imgCantiere != null && widget.problematica.imgCantiere!.isNotEmpty) {
      imageUrl = Supabase.instance.client.storage
          .from('problematica')
          .getPublicUrl(widget.problematica.imgCantiere!);
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        leading: Container(
          margin: const EdgeInsets.all(8.0),
          decoration: const BoxDecoration(
            color: Colors.white70,
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
      extendBodyBehindAppBar: true, // L'immagine va dietro l'appBar
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Immagine + Stato Overlay
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                SizedBox(
                  height: 260,
                  width: double.infinity,
                  child: imageUrl != null
                      ? Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(color: Colors.grey.shade300, child: const Icon(Icons.broken_image, size: 50, color: Colors.grey)),
                  )
                      : Container(color: Colors.grey.shade300, child: const Icon(Icons.image_not_supported, size: 50, color: Colors.grey)),
                ),

                // Card Stato
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Card(
                    elevation: 6,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      child: Text(
                        _getStatoTesto(widget.problematica.validazione),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _getStatoColore(widget.problematica.validazione),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Dati Testuali
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Descrizione', style: TextStyle(color: Colors.grey, fontSize: 14)),
                  const SizedBox(height: 4),
                  Text(
                    widget.problematica.descrizione,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black),
                  ),
                  const Divider(height: 32, thickness: 1),
                  const Text('Cantiere', style: TextStyle(color: Colors.grey, fontSize: 14)),
                  const SizedBox(height: 2),
                  Text(
                    _nomeCantiere,
                    style: const TextStyle(fontSize: 16, color: Colors.black),
                  ),
                  const SizedBox(height: 16),
                  const Text('Segnalato da', style: TextStyle(color: Colors.grey, fontSize: 14)),
                  const SizedBox(height: 2),
                  Text(
                    _nomeMittente,
                    style: const TextStyle(fontSize: 16, color: Colors.black),
                  ),
                ],
              ),
            ),

            // Pannello Dinamico
            _buildPannelloGestione(),
          ],
        ),
      ),
    );
  }
}