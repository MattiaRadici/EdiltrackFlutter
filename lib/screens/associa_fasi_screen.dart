import 'package:flutter/material.dart';
import '../models/fase.dart';
import '../widgets/fase_card.dart';

class AssociaFasiScreen extends StatefulWidget {
  final List<Fase> fasiIniziali;

  const AssociaFasiScreen({super.key, required this.fasiIniziali});

  @override
  State<AssociaFasiScreen> createState() => _AssociaFasiScreenState();
}

class _AssociaFasiScreenState extends State<AssociaFasiScreen> {
  final Color _primaryColor = const Color(0xFFF76456);
  late List<Fase> _fasi;

  @override
  void initState() {
    super.initState();
    _fasi = List.from(widget.fasiIniziali);
  }

  void _aggiungiFase() {
    setState(() {
      final newId = (_fasi.isEmpty ? 0 : _fasi.map((f) => f.id).reduce((a, b) => a > b ? a : b)) + 1;
      _fasi.add(
        Fase(
          id: newId,
          titolo: '',
          numeroFase: (_fasi.length + 1).toString(),
          descrizione: '',
          cantiere: 0,
          terminata: false,
        ),
      );
    });
  }

  void _rimuoviFase(int faseId) {
    setState(() {
      _fasi.removeWhere((f) => f.id == faseId);
      for (int i = 0; i < _fasi.length; i++) {
        _fasi[i] = Fase(
          id: _fasi[i].id,
          titolo: _fasi[i].titolo,
          numeroFase: (i + 1).toString(),
          descrizione: _fasi[i].descrizione,
          cantiere: _fasi[i].cantiere,
          terminata: _fasi[i].terminata,
        );
      }
    });
  }

  void _aggiornaFase(Fase faseAggiornata) {
    final index = _fasi.indexWhere((f) => f.id == faseAggiornata.id);
    if (index != -1) {
      _fasi[index] = faseAggiornata;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Associa Fasi', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: _fasi.length,
                itemBuilder: (context, index) {
                  return FaseCard(
                    fase: _fasi[index],
                    onRemove: () => _rimuoviFase(_fasi[index].id),
                    onChanged: _aggiornaFase,
                  );
                },
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _aggiungiFase,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(16.0),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                ),
                child: const Text('AGGIUNGI FASE', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context, _fasi);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(16.0),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                ),
                child: const Text('SALVA', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}