import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/cantiere.dart';
import '../models/fase.dart';
import '../services/supabase_service.dart';
import 'seleziona_cantiere_screen.dart';
import 'seleziona_fase_screen.dart';

class NuovaProblematicaScreen extends StatefulWidget {
  const NuovaProblematicaScreen({super.key});

  @override
  State<NuovaProblematicaScreen> createState() => _NuovaProblematicaScreenState();
}

class _NuovaProblematicaScreenState extends State<NuovaProblematicaScreen> {
  final SupabaseService _api = SupabaseService();
  final TextEditingController _descController = TextEditingController();
  final Color _primaryColor = const Color(0xFFF76456);

  bool _isLoading = false;

  File? _immagineSelezionata;
  Cantiere? _cantiereSelezionato;
  Fase? _faseSelezionata;

  @override
  void dispose() {
    _descController.dispose();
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

  Future<void> _salvaProblematica() async {
    if (_descController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Inserisci una descrizione')),
      );
      return;
    }
    if (_cantiereSelezionato == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seleziona un cantiere')),
      );
      return;
    }
    if (_faseSelezionata == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seleziona una fase')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      String? fileName;
      if (_immagineSelezionata != null) {
        fileName = await _api.uploadImmagine(_immagineSelezionata!, bucketName: 'problematica');
      }

      await _api.inserisciProblematica(
        validazione: 0, // Stato iniziale (Es. 0 = Da validare)
        descrizione: _descController.text.trim(),
        cantiere: _cantiereSelezionato!.id,
        fase: _faseSelezionata!.id,
        imgCantiere: fileName,
        commento: '',
      );
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Errore: $e')));
      }
      return;
    }
    if (mounted) {
      setState(() {
        _isLoading = false;
        _descController.clear();
        _immagineSelezionata = null;
        _cantiereSelezionato = null;
        _faseSelezionata = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Problematica salvata con successo')),
      );
    }
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, top: 24.0),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.grey.shade600,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildSelectionButton({
    required String label,
    required String? selectedValue,
    required VoidCallback onPressed,
  }) {
    final buttonText = selectedValue ?? label;
    final isSelected = selectedValue != null;

    return Align(
      alignment: Alignment.centerLeft,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: isSelected ? Colors.green.shade600 : _primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        child: Text(
          buttonText,
          style: const TextStyle(fontWeight: FontWeight.bold),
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
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Center(
                      child: Text(
                        'NUOVA PROBLEMATICA',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF555555),
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    _buildLabel('Descrizione'),
                    TextField(
                      controller: _descController,
                      decoration: InputDecoration(
                        hintText: 'Descrizione',
                        hintStyle: TextStyle(color: Colors.grey.shade400),
                        contentPadding: const EdgeInsets.symmetric(vertical: 8),
                        border: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey.shade400),
                        ),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey.shade400),
                        ),
                        focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: _primaryColor, width: 2),
                        ),
                      ),
                    ),

                    _buildLabel('Immagine'),
                    _buildSelectionButton(
                      label: 'Carica immagine',
                      selectedValue: _immagineSelezionata != null ? '1 Immagine selezionata' : null,
                      onPressed: _scegliImmagine,
                    ),

                    _buildLabel('Cantiere'),
                    _buildSelectionButton(
                      label: 'Seleziona Cantiere',
                      selectedValue: _cantiereSelezionato?.nome,
                      onPressed: () async {
                        final Cantiere? risultato = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SelezionaCantiereScreen(),
                          ),
                        );

                        if (risultato != null && mounted) {
                          setState(() {
                            _cantiereSelezionato = risultato;
                            _faseSelezionata = null; // Resetta la fase se il cantiere cambia
                          });
                        }
                      },
                    ),

                    _buildLabel('Fase'),
                    _buildSelectionButton(
                      label: 'Seleziona fase',
                      selectedValue: _faseSelezionata?.titolo,
                      onPressed: () async {
                        if (_cantiereSelezionato == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Seleziona prima un cantiere')),
                          );
                          return;
                        }

                        final Fase? risultato = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SelezionaFaseScreen(cantiereId: _cantiereSelezionato!.id),
                          ),
                        );

                        if (risultato != null && mounted) {
                          setState(() {
                            _faseSelezionata = risultato;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24.0),
              color: Colors.white,
              child: SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _salvaProblematica,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                      : const Text(
                    'Salva',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}