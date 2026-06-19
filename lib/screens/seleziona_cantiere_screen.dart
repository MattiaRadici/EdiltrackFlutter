import 'package:flutter/material.dart';
import '../models/cantiere.dart';
import '../services/supabase_service.dart';
import '../widgets/sel_cant_card.dart';

class SelezionaCantiereScreen extends StatefulWidget {
  const SelezionaCantiereScreen({super.key});

  @override
  State<SelezionaCantiereScreen> createState() => _SelezionaCantiereScreenState();
}

class _SelezionaCantiereScreenState extends State<SelezionaCantiereScreen> {
  final SupabaseService _api = SupabaseService();

  List<Cantiere> _cantieri = [];
  bool _isLoading = true;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _loadCantieri();
  }

  Future<void> _loadCantieri() async {
    try {
      final result = await _api.getCantieriAssegnati();
      if (mounted) {
        setState(() {
          _cantieri = result;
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
        title: const Text('Seleziona Cantiere', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMsg != null
          ? Center(child: Text('Errore: $_errorMsg', style: const TextStyle(color: Colors.red)))
          : _cantieri.isEmpty
          ? const Center(child: Text('Nessun cantiere assegnato.'))
          : ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        itemCount: _cantieri.length,
        itemBuilder: (context, index) {
          final cantiere = _cantieri[index];
          return SelCantCard(
            cantiere: cantiere,
            onSelect: () {
              // Ritorna l'oggetto cantiere alla schermata chiamante
              Navigator.pop(context, cantiere);
            },
          );
        },
      ),
    );
  }
}