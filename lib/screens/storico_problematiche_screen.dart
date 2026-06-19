import 'package:flutter/material.dart';
import '../models/problematica.dart';
import '../services/supabase_service.dart';
import 'problematica_detail_screen.dart'; // Import aggiunto

class StoricoProblematicheScreen extends StatefulWidget {
  final bool isMittente;
  final int? cantiereId;

  const StoricoProblematicheScreen({
    super.key,
    this.isMittente = false,
    this.cantiereId,
  });

  @override
  State<StoricoProblematicheScreen> createState() => _StoricoProblematicheScreenState();
}

class _StoricoProblematicheScreenState extends State<StoricoProblematicheScreen> {
  final SupabaseService _api = SupabaseService();
  final TextEditingController _searchController = TextEditingController();

  List<Problematica> _problematiche = [];
  bool _isLoading = true;
  String? _errorMsg;

  String _filtroSelezionato = 'Tutti';
  final List<String> _filtri = ['Tutti', 'Non Letto', 'Da Controllare', 'Errore', 'Approvato'];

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

  int? _mappaFiltroStato(String filtro) {
    switch (filtro) {
      case 'Non Letto': return 0;
      case 'Da Controllare': return 1;
      case 'Errore': return 2;
      case 'Approvato': return 3;
      default: return null;
    }
  }

  String _getTestoStato(int validazione) {
    switch (validazione) {
      case 0: return 'Non Letto';
      case 1: return 'Da Controllare';
      case 2: return 'Errore';
      case 3: return 'Approvato';
      default: return 'Sconosciuto';
    }
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMsg = null;
    });

    try {
      final result = await _api.getProblematiche(
        searchQuery: _searchController.text,
        stato: _mappaFiltroStato(_filtroSelezionato),
        isMittente: widget.isMittente,
        cantiereId: widget.cantiereId,
      );

      if (mounted) {
        setState(() {
          _problematiche = result;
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

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade400),
      ),
      child: TextField(
        controller: _searchController,
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => _loadData(),
        decoration: InputDecoration(
          hintText: 'Cerca',
          prefixIcon: const Icon(Icons.search, color: Colors.grey),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () {
              _searchController.clear();
              _loadData();
            },
          )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  Widget _buildFiltri() {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _filtri.length,
        itemBuilder: (context, index) {
          final filtro = _filtri[index];
          final isSelected = _filtroSelezionato == filtro;

          Color textColor = Colors.black87;
          if (isSelected) {
            textColor = Colors.purple.shade700;
          } else if (filtro == 'Errore') {
            textColor = Colors.red;
          }

          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(
                filtro,
                style: TextStyle(
                  color: textColor,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              selected: isSelected,
              onSelected: (selected) {
                if (selected && _filtroSelezionato != filtro) {
                  setState(() {
                    _filtroSelezionato = filtro;
                  });
                  _loadData();
                }
              },
              backgroundColor: Colors.grey.shade200,
              selectedColor: Colors.purple.shade100,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: Colors.transparent),
              ),
              showCheckmark: false,
            ),
          );
        },
      ),
    );
  }

  Widget _buildCardProblematica(Problematica problematica) {
    // Implementazione del tap con ricarica dati al ritorno
    return GestureDetector(
      onTap: () async {
        final refreshNeeded = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProblematicaDetailScreen(problematica: problematica),
          ),
        );

        // Ricarica la lista solo se ci sono stati salvataggi effettivi nella schermata di dettaglio
        if (refreshNeeded == true) {
          _loadData();
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  problematica.descrizione,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 16),
              Text(
                _getTestoStato(problematica.validazione),
                style: TextStyle(
                  fontSize: 14,
                  color: problematica.validazione == 2 ? Colors.red : Colors.grey.shade600,
                  fontWeight: problematica.validazione == 2 ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text(
          'Storico Problematiche',
          style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFF5F5F5),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildSearchBar(),
            const SizedBox(height: 16),
            _buildFiltri(),
            const SizedBox(height: 16),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _errorMsg != null
                  ? Center(child: Text('Errore: $_errorMsg', style: const TextStyle(color: Colors.red)))
                  : _problematiche.isEmpty
                  ? const Center(child: Text('Nessuna problematica registrata.'))
                  : RefreshIndicator(
                onRefresh: _loadData,
                child: ListView.builder(
                  itemCount: _problematiche.length,
                  itemBuilder: (context, index) {
                    return _buildCardProblematica(_problematiche[index]);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}