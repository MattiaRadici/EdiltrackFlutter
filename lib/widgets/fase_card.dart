import 'package:flutter/material.dart';
import '../models/fase.dart';

class FaseCard extends StatefulWidget {
  final Fase fase;
  final VoidCallback onRemove;
  final ValueChanged<Fase> onChanged;

  const FaseCard({
    super.key,
    required this.fase,
    required this.onRemove,
    required this.onChanged,
  });

  @override
  State<FaseCard> createState() => _FaseCardState();
}

class _FaseCardState extends State<FaseCard> {
  late TextEditingController _numeroController;
  late TextEditingController _titoloController;
  late TextEditingController _descrizioneController;
  late bool _terminata;

  @override
  void initState() {
    super.initState();
    _numeroController = TextEditingController(text: widget.fase.numeroFase);
    _titoloController = TextEditingController(text: widget.fase.titolo);
    _descrizioneController = TextEditingController(text: widget.fase.descrizione);
    _terminata = widget.fase.terminata;
  }

  @override
  void didUpdateWidget(covariant FaseCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.fase.numeroFase != widget.fase.numeroFase) {
      _numeroController.text = widget.fase.numeroFase;
    }
  }

  @override
  void dispose() {
    _numeroController.dispose();
    _titoloController.dispose();
    _descrizioneController.dispose();
    super.dispose();
  }

  void _notifyChange() {
    final updatedFase = Fase(
      id: widget.fase.id,
      titolo: _titoloController.text,
      numeroFase: _numeroController.text,
      descrizione: _descrizioneController.text,
      cantiere: widget.fase.cantiere,
      terminata: _terminata,
    );
    widget.onChanged(updatedFase);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8.0),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Color(0xFFFF6B5B), width: 1),
      ),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: 60,
                  child: Focus(
                    onFocusChange: (hasFocus) {
                      if (!hasFocus) _notifyChange();
                    },
                    child: TextField(
                      controller: _numeroController,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      decoration: const InputDecoration(
                        hintText: 'N°',
                        isDense: true,
                      ),
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Focus(
                    onFocusChange: (hasFocus) {
                      if (!hasFocus) _notifyChange();
                    },
                    child: TextField(
                      controller: _titoloController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: 'Titolo',
                        isDense: true,
                      ),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Focus(
              onFocusChange: (hasFocus) {
                if (!hasFocus) _notifyChange();
              },
              child: TextField(
                controller: _descrizioneController,
                textCapitalization: TextCapitalization.sentences,
                keyboardType: TextInputType.multiline,
                maxLines: null,
                decoration: const InputDecoration(
                  hintText: 'Descrizione',
                  isDense: true,
                  border: InputBorder.none,
                ),
                style: const TextStyle(fontSize: 16),
              ),
            ),
            const Divider(color: Color(0xFFE0E0E0), height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Checkbox(
                      value: _terminata,
                      activeColor: const Color(0xFFF76456),
                      onChanged: (bool? value) {
                        setState(() {
                          _terminata = value ?? false;
                        });
                        _notifyChange();
                      },
                    ),
                    const Text('Terminata', style: TextStyle(fontSize: 14)),
                  ],
                ),
                TextButton.icon(
                  onPressed: widget.onRemove,
                  icon: const Icon(Icons.delete, color: Colors.red),
                  label: const Text(
                    'ELIMINA',
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}