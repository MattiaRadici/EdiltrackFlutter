import 'package:flutter/material.dart';
import '../models/cantiere.dart';
import '../services/supabase_service.dart';
import '../widgets/cantiere_card.dart';
import 'dettaglio_cantiere_screen.dart';
import 'nuovo_cantiere_screen.dart';
import 'storico_problematiche_screen.dart';

class CantieriScreen extends StatefulWidget {
  const CantieriScreen({super.key});

  @override
  State<CantieriScreen> createState() => _CantieriScreenState();
}

class _CantieriScreenState extends State<CantieriScreen> {
  final SupabaseService _api = SupabaseService();
  final TextEditingController _searchController = TextEditingController();

  List<Cantiere> _cantieri = [];
  List<Cantiere> _cantieriFiltrati = [];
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
      final result = await _api.getCantieriAttivi();
      if (mounted) {
        setState(() {
          _cantieri = result;

          if (_searchController.text.isNotEmpty) {
            final lowerQuery = _searchController.text.toLowerCase();
            _cantieriFiltrati = _cantieri.where((cantiere) {
              return cantiere.nome.toLowerCase().contains(lowerQuery) ||
                  cantiere.luogo.toLowerCase().contains(lowerQuery);
            }).toList();
          } else {
            _cantieriFiltrati = result;
          }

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

  void _filtraCantieri(String query) {
    final lowerQuery = query.toLowerCase();
    setState(() {
      _cantieriFiltrati = _cantieri.where((cantiere) {
        return cantiere.nome.toLowerCase().contains(lowerQuery) ||
            cantiere.luogo.toLowerCase().contains(lowerQuery);
      }).toList();
    });
  }

  Widget _buildLista() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_errorMsg != null) return Center(child: Text('Errore: $_errorMsg'));
    if (_cantieriFiltrati.isEmpty) return const Center(child: Text('Nessun cantiere trovato.'));

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 100),
      itemCount: _cantieriFiltrati.length,
      itemBuilder: (context, index) {
        final cantiere = _cantieriFiltrati[index];
        return CantiereCard(
          nome: cantiere.nome,
          luogo: cantiere.luogo,
          capocantiere: cantiere.nomeCapocantiere,
          dipendenti: '${cantiere.numeroDipendenti} Operai',
          stato: cantiere.dismesso ? 'CHIUSO' : 'ATTIVO',
          onDettagliPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DettaglioCantiereScreen(cantiere: cantiere),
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

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('I Miei Cantieri', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: _filtraCantieri,
              decoration: InputDecoration(
                hintText: 'Cerca cantiere...',
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.grey),
                ),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.grey.shade400),
                ),
                focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: primaryColor),
                ),
              ),
            ),
          ),
          Expanded(
            child: _buildLista(),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            FloatingActionButton(
              heroTag: 'btn_notifiche',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const StoricoProblematicheScreen(
                      isMittente: true,
                      cantiereId: null,
                    ),
                  ),
                );
              },
              backgroundColor: primaryColor,
              shape: const CircleBorder(),
              child: const Icon(Icons.announcement, color: Colors.white),
            ),
            FloatingActionButton(
              heroTag: 'btn_nuovo_cantiere',
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NuovoCantiereScreen(),
                  ),
                );
                _loadData();
              },
              backgroundColor: primaryColor,
              shape: const CircleBorder(),
              child: const Icon(Icons.add, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}