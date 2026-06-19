import 'package:flutter/material.dart';
import '../models/utente.dart';
import '../widgets/dipendente_card.dart';
import '../services/supabase_service.dart';

enum UtenteMode { operaio, capocantiere }

class SelezionaUtentiScreen extends StatefulWidget {
  final UtenteMode mode;
  final List<String> preselezionati;

  const SelezionaUtentiScreen({
    super.key,
    required this.mode,
    this.preselezionati = const [],
  });

  @override
  State<SelezionaUtentiScreen> createState() => _SelezionaUtentiScreenState();
}

class _SelezionaUtentiScreenState extends State<SelezionaUtentiScreen> {
  final SupabaseService _api = SupabaseService();
  final Color _primaryColor = const Color(0xFFF76456);
  final TextEditingController _searchController = TextEditingController();

  List<Utente> _utenti = [];
  List<Utente> _utentiFiltrati = [];
  late Set<String> _selectedIds;
  bool _isLoading = true;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _selectedIds = widget.preselezionati.toSet();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final int ruoloTarget = widget.mode == UtenteMode.capocantiere ? 1 : 2;

      // Estrazione dati tramite SupabaseService
      final result = await _api.getUtentiPerRuolo(ruoloTarget);

      if (mounted) {
        setState(() {
          _utenti = result;
          _utentiFiltrati = result;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMsg = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  void _filtraUtenti(String query) {
    final lowerQuery = query.toLowerCase();
    setState(() {
      _utentiFiltrati = _utenti.where((utente) {
        final nomeCompleto = '${utente.nome} ${utente.cognome}'.toLowerCase();
        return nomeCompleto.contains(lowerQuery);
      }).toList();
    });
  }

  void _handleCheck(Utente utente, bool isChecked) {
    setState(() {
      if (widget.mode == UtenteMode.capocantiere) {
        if (isChecked) {
          _selectedIds.clear();
          _selectedIds.add(utente.uid);
          Navigator.pop(context, _selectedIds.toList());
        } else {
          _selectedIds.remove(utente.uid);
        }
      } else {
        if (isChecked) {
          _selectedIds.add(utente.uid);
        } else {
          _selectedIds.remove(utente.uid);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text(
          widget.mode == UtenteMode.capocantiere ? 'Seleziona Capocantiere' : 'Seleziona Operai',
          style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              onChanged: _filtraUtenti,
              decoration: InputDecoration(
                hintText: 'Cerca',
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor: Colors.transparent,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.grey),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: _primaryColor, width: 2),
                ),
              ),
            ),
          ),

          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMsg != null
                ? Center(child: Text('Errore: $_errorMsg'))
                : ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: _utentiFiltrati.length,
              itemBuilder: (context, index) {
                final utente = _utentiFiltrati[index];
                final isSelected = _selectedIds.contains(utente.uid);

                return DipendenteCard(
                  dipendente: utente,
                  showCheckbox: true,
                  isSelected: isSelected,
                  onCheckboxChanged: (checked) => _handleCheck(utente, checked ?? false),
                  onTap: () => _handleCheck(utente, !isSelected),
                );
              },
            ),
          ),

          if (widget.mode == UtenteMode.operaio)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context, _selectedIds.toList());
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  child: const Text('SALVA', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}