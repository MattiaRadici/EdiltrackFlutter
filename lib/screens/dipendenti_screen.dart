import 'package:flutter/material.dart';
import '../models/utente.dart';
import '../services/supabase_service.dart';
import '../widgets/dipendente_card.dart';
import './dettaglio_dipendenti_screen.dart';

// 1. Classe principale (Widget)
class DipendentiScreen extends StatefulWidget {
  const DipendentiScreen({super.key});

  @override
  State<DipendentiScreen> createState() => _DipendentiScreenState();
}

// 2. Classe di stato (Logica e UI)
class _DipendentiScreenState extends State<DipendentiScreen> {
  final SupabaseService _api = SupabaseService();
  final TextEditingController _searchController = TextEditingController();

  List<Utente> _dipendenti = [];
  List<Utente> _dipendentiFiltrati = [];
  bool _isLoading = true;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final result = await _api.getOperai();
      if (mounted) {
        setState(() {
          _dipendenti = result;
          _dipendentiFiltrati = result;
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

  void _filtraDipendenti(String query) {
    final lowerQuery = query.toLowerCase();
    setState(() {
      _dipendentiFiltrati = _dipendenti.where((utente) {
        final nomeCompleto = '${utente.nome} ${utente.cognome}'.toLowerCase();
        return nomeCompleto.contains(lowerQuery);
      }).toList();
    });
  }

  Widget _buildLista() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_errorMsg != null) return Center(child: Text('Errore: $_errorMsg'));
    if (_dipendentiFiltrati.isEmpty) return const Center(child: Text('Nessun dipendente trovato.'));

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80, top: 8),
      itemCount: _dipendentiFiltrati.length,
      itemBuilder: (context, index) {
        final dipendente = _dipendentiFiltrati[index];
        return DipendenteCard(
          dipendente: dipendente,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DettaglioDipendenteScreen(dipendente: dipendente),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFFF76456);
    const bgColor = Color(0xFFF5F5F5);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text('Dipendenti', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: bgColor,
        elevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: TextField(
              controller: _searchController,
              onChanged: _filtraDipendenti,
              decoration: InputDecoration(
                hintText: 'Cerca',
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(8),
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: primaryColor, width: 2),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
          Expanded(child: _buildLista()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab_nuovo_utente',
        onPressed: () {
          // Navigazione futura
        },
        backgroundColor: primaryColor,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}