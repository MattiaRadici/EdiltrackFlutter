import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/utente.dart';
import '../utils/user_role.dart';
import '../services/supabase_service.dart';

class DettaglioDipendenteScreen extends StatefulWidget {
  final Utente dipendente;

  const DettaglioDipendenteScreen({super.key, required this.dipendente});

  @override
  State<DettaglioDipendenteScreen> createState() => _DettaglioDipendenteScreenState();
}

class _DettaglioDipendenteScreenState extends State<DettaglioDipendenteScreen> {
  final Color _primaryColor = const Color(0xFFF76456);

  late TextEditingController _nomeController;
  late TextEditingController _cognomeController;
  late UserRole _ruoloSelezionato;

  bool _isNomeEnabled = false;
  bool _isCognomeEnabled = false;
  bool _isRuoloEnabled = false;

  String? _imageUrl;

  @override
  void initState() {
    super.initState();
    _nomeController = TextEditingController(text: widget.dipendente.nome);
    _cognomeController = TextEditingController(text: widget.dipendente.cognome);
    _ruoloSelezionato = widget.dipendente.ruolo;
    _risolviImmagine();
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _cognomeController.dispose();
    super.dispose();
  }

  void _risolviImmagine() {
    if (widget.dipendente.img != null && widget.dipendente.img!.isNotEmpty) {
      _imageUrl = Supabase.instance.client.storage
          .from('utenti')
          .getPublicUrl(widget.dipendente.img!);
    }
  }

  Widget _buildFieldRow({
    required String label,
    required Widget inputWidget,
    required VoidCallback onEditPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(child: inputWidget),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: onEditPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  elevation: 0,
                ),
                child: const Text('Modifica', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      extendBodyBehindAppBar: true,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Immagine Testata
            SizedBox(
              height: 200,
              width: double.infinity,
              child: _imageUrl != null
                  ? Image.network(
                _imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(color: _primaryColor),
              )
                  : Container(
                color: _primaryColor,
                child: const Icon(Icons.person, size: 80, color: Colors.white),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Titolo
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade400, width: 2),
                    ),
                    child: const Text(
                      'ANAGRAFICA',
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.grey),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Campi
                  _buildFieldRow(
                    label: 'Nome',
                    inputWidget: TextField(
                      controller: _nomeController,
                      enabled: _isNomeEnabled,
                      decoration: const InputDecoration(border: OutlineInputBorder()),
                    ),
                    onEditPressed: () => setState(() => _isNomeEnabled = !_isNomeEnabled),
                  ),

                  _buildFieldRow(
                    label: 'Cognome',
                    inputWidget: TextField(
                      controller: _cognomeController,
                      enabled: _isCognomeEnabled,
                      decoration: const InputDecoration(border: OutlineInputBorder()),
                    ),
                    onEditPressed: () => setState(() => _isCognomeEnabled = !_isCognomeEnabled),
                  ),

                  _buildFieldRow(
                    label: 'Ruolo',
                    inputWidget: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: _isRuoloEnabled ? Colors.black54 : Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(4),
                        color: _isRuoloEnabled ? Colors.white : Colors.grey.shade100,
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<UserRole>(
                          value: _ruoloSelezionato,
                          isExpanded: true,
                          icon: const Icon(Icons.arrow_drop_down),
                          style: TextStyle(
                            fontSize: 16,
                            color: _isRuoloEnabled ? Colors.black : Colors.grey.shade600,
                          ),
                          onChanged: _isRuoloEnabled
                              ? (UserRole? newValue) {
                            if (newValue != null) {
                              setState(() => _ruoloSelezionato = newValue);
                            }
                          }
                              : null,
                          items: UserRole.values.map<DropdownMenuItem<UserRole>>((UserRole role) {
                            return DropdownMenuItem<UserRole>(
                              value: role,
                              child: Text(role.name.toUpperCase()),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    onEditPressed: () => setState(() => _isRuoloEnabled = !_isRuoloEnabled),
                  ),

                  const SizedBox(height: 32),

                    SizedBox(
                      width: 200,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () async {
                          try {
                            final api = SupabaseService();
                            await api.updateDipendente(
                              uid: widget.dipendente.uid,
                              nome: _nomeController.text.trim(),
                              cognome: _cognomeController.text.trim(),
                              ruolo: _ruoloSelezionato.id,
                            );
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Dipendente aggiornato con successo')),
                              );
                              setState(() {
                                _isNomeEnabled = false;
                                _isCognomeEnabled = false;
                                _isRuoloEnabled = false;
                              });
                            }
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Errore: $e')),
                              );
                            }
                          }
                        },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                        elevation: 0,
                      ),
                      child: const Text('Salva', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}