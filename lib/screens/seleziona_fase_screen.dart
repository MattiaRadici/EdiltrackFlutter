import 'package:flutter/material.dart';
import '../models/fase.dart';
import '../services/supabase_service.dart';
import '../widgets/sel_fase_card.dart';

class SelezionaFaseScreen extends StatefulWidget {
  final int cantiereId;

  const SelezionaFaseScreen({super.key, required this.cantiereId});

  @override
  State<SelezionaFaseScreen> createState() => _SelezionaFaseScreenState();
}

class _SelezionaFaseScreenState extends State<SelezionaFaseScreen> {
  final SupabaseService _api = SupabaseService();

  List<Fase> _fasi = [];
  bool _isLoading = true;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _loadFasi();
  }

  Future<void> _loadFasi() async {
    try {
      final result = await _api.getFasiCantiere(widget.cantiereId.toString());
      if (mounted) {
        setState(() {
          _fasi = result;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Seleziona Fase', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMsg != null
          ? Center(child: Text('Errore: $_errorMsg', style: const TextStyle(color: Colors.red)))
          : _fasi.isEmpty
          ? const Center(child: Text('Nessuna fase presente in questo cantiere.'))
          : ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        itemCount: _fasi.length,
        itemBuilder: (context, index) {
          final fase = _fasi[index];
          return SelFaseCard(
            fase: fase,
            onSelect: () {
              Navigator.pop(context, fase);
            },
          );
        },
      ),
    );
  }
}