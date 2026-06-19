import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/fase.dart';
import '../services/supabase_service.dart';
import 'associa_fasi_screen.dart';
import 'seleziona_utenti_screen.dart';

class NuovoCantiereScreen extends StatefulWidget {
  const NuovoCantiereScreen({super.key});

  @override
  State<NuovoCantiereScreen> createState() => _NuovoCantiereScreenState();
}

class _NuovoCantiereScreenState extends State<NuovoCantiereScreen> {
  final SupabaseService _api = SupabaseService();
  final Color _primaryColor = const Color(0xFFF76456);

  final TextEditingController _nomeController = TextEditingController();
  final TextEditingController _luogoController = TextEditingController();

  bool _isDismesso = false;
  File? _immagineSelezionata;
  bool _isSaving = false;

  String? _capocantiereSelezionato;
  List<String> _operaiSelezionati = [];
  List<Fase> _fasiSelezionate = [];

  @override
  void dispose() {
    _nomeController.dispose();
    _luogoController.dispose();
    super.dispose();
  }

  Future<void> _scegliImmagine() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _immagineSelezionata = File(image.path);
      });
    }
  }

  Future<void> _salvaCantiere() async {
    if (_nomeController.text.trim().isEmpty || _luogoController.text.trim().isEmpty) {
      _mostraMessaggio('Inserire nome e luogo');
      return;
    }
    if (_fasiSelezionate.isEmpty) {
      _mostraMessaggio('Inserire almeno una fase');
      return;
    }
    if (_operaiSelezionati.isEmpty) {
      _mostraMessaggio('Inserire almeno un operatore');
      return;
    }
    if (_capocantiereSelezionato == null) {
      _mostraMessaggio('Inserire almeno un capocantiere');
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await _api.salvaCantiereCompleto(
        nome: _nomeController.text.trim(),
        luogo: _luogoController.text.trim(),
        dismesso: _isDismesso,
        immagine: _immagineSelezionata,
        capocantiereId: _capocantiereSelezionato!,
        operaiIds: _operaiSelezionati,
        fasi: _fasiSelezionate,
      );

      if (mounted) {
        _mostraMessaggio('Cantiere salvato con successo');
        Navigator.pop(context);
      }
    } catch (e) {
      _mostraMessaggio(e.toString());
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _mostraMessaggio(String messaggio) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(messaggio), duration: const Duration(seconds: 2)),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 16.0, bottom: 4.0),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.grey.shade700,
        ),
      ),
    );
  }

  Widget _buildFullWidthButton(String text, VoidCallback onPressed) {
    return Padding(
      padding: const EdgeInsets.only(top: 16.0),
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: _primaryColor,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
            elevation: 2,
          ),
          child: Text(
            text,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: _isSaving
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Padding(
                padding: EdgeInsets.only(top: 8.0, bottom: 20.0),
                child: Text(
                  'NUOVO CANTIERE',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.black54,
                  ),
                ),
              ),
            ),
            _buildLabel('Nome'),
            TextField(
              controller: _nomeController,
              decoration: const InputDecoration(
                hintText: 'Nome',
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 8.0),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey)),
                focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey)),
              ),
            ),
            _buildLabel('Luogo'),
            TextField(
              controller: _luogoController,
              decoration: const InputDecoration(
                hintText: 'Luogo',
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 8.0),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey)),
                focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey)),
              ),
            ),

            _buildLabel('Immagine cantiere'),
            Row(
              children: [
                ElevatedButton(
                  onPressed: _scegliImmagine,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                    elevation: 2,
                  ),
                  child: const Text('Carica immagine', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 16),
                if (_immagineSelezionata != null)
                  const Text('1 Immagine selezionata', style: TextStyle(color: Colors.green)),
              ],
            ),

            _buildLabel('Cantiere dismesso?'),
            Switch(
              value: _isDismesso,
              activeColor: _primaryColor,
              onChanged: (value) {
                setState(() {
                  _isDismesso = value;
                });
              },
            ),
            const SizedBox(height: 8),

            _buildFullWidthButton(
                _capocantiereSelezionato != null ? 'Capocantiere Selezionato' : 'Associa capocantiere',
                    () async {
                  final List<String>? risultato = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SelezionaUtentiScreen(
                        mode: UtenteMode.capocantiere,
                        preselezionati: _capocantiereSelezionato != null ? [_capocantiereSelezionato!] : [],
                      ),
                    ),
                  );
                  if (risultato != null && mounted) {
                    setState(() {
                      _capocantiereSelezionato = risultato.isNotEmpty ? risultato.first : null;
                    });
                  }
                }
            ),

            _buildFullWidthButton(
                'Associa operai (${_operaiSelezionati.length})',
                    () async {
                  final List<String>? risultato = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SelezionaUtentiScreen(
                        mode: UtenteMode.operaio,
                        preselezionati: _operaiSelezionati,
                      ),
                    ),
                  );
                  if (risultato != null && mounted) {
                    setState(() {
                      _operaiSelezionati = risultato;
                    });
                  }
                }
            ),

            _buildFullWidthButton('Associa Fasi (${_fasiSelezionate.length})', () async {
              final fasiAggiornate = await Navigator.push<List<Fase>>(
                context,
                MaterialPageRoute(
                  builder: (context) => AssociaFasiScreen(fasiIniziali: _fasiSelezionate),
                ),
              );
              if (fasiAggiornate != null && mounted) {
                setState(() {
                  _fasiSelezionate = fasiAggiornate;
                });
              }
            }),

            const SizedBox(height: 8),
            _buildFullWidthButton('Salva', _salvaCantiere),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}