import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/cantiere.dart';
import '../models/fase.dart';
import '../services/supabase_service.dart';
import 'storico_problematiche_screen.dart';
import 'associa_fasi_screen.dart';
import 'seleziona_utenti_screen.dart';

class DettaglioCantiereScreen extends StatefulWidget {
  final Cantiere cantiere;

  const DettaglioCantiereScreen({super.key, required this.cantiere});

  @override
  State<DettaglioCantiereScreen> createState() => _DettaglioCantiereScreenState();
}

class _DettaglioCantiereScreenState extends State<DettaglioCantiereScreen> {
  final SupabaseService _api = SupabaseService();
  final Color _primaryColor = const Color(0xFFF76456);
  final Color _purpleColor = const Color(0xFF5E17EB);
  final Color _bgColor = const Color(0xFFF5F5F5);

  String? _imageUrl;
  bool _isLoadingFasi = false;
  bool _isUpdatingUtenti = false;

  late String _nomeCapocantiere;
  late int _numeroOperai;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _nomeCapocantiere = widget.cantiere.nomeCapocantiere;
    _numeroOperai = widget.cantiere.numeroDipendenti;
    _risolviImmagine();
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _risolviImmagine() {
    final imagePath = widget.cantiere.imgCantiere;
    if (imagePath != null && imagePath.isNotEmpty) {
      _imageUrl = Supabase.instance.client.storage
          .from('cantieri')
          .getPublicUrl(imagePath);
    }
  }

  // --- LOGICA MODIFICA CAPOCANTIERE ---
  Future<void> _modificaCapocantiere() async {
    if (_isUpdatingUtenti) return;
    setState(() => _isUpdatingUtenti = true);

    try {
      final currentCapoId = await _api.getCapoUid(widget.cantiere.id);
      if (!mounted) return;

      final List<String>? risultato = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SelezionaUtentiScreen(
            mode: UtenteMode.capocantiere,
            preselezionati: currentCapoId.isNotEmpty ? [currentCapoId] : [],
          ),
        ),
      );

      if (risultato != null && risultato.isNotEmpty && risultato.first != currentCapoId) {
        await _api.aggiornaCapocantiere(widget.cantiere.id, risultato.first);
        final nuovoNome = await _api.getNomeUtente(risultato.first);
        setState(() {
          _nomeCapocantiere = nuovoNome;
        });
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Errore: $e')));
    } finally {
      if (mounted) setState(() => _isUpdatingUtenti = false);
    }
  }

  // --- LOGICA MODIFICA OPERAI ---
  Future<void> _modificaOperai() async {
    if (_isUpdatingUtenti) return;
    setState(() => _isUpdatingUtenti = true);

    try {
      final operatori = await _api.getOperatori(widget.cantiere.id);
      final capoid = await _api.getCapoUid(widget.cantiere.id);
      final currentOperaiIds = operatori.where((id) => id != capoid).toList();

      if (!mounted) return;

      final List<String>? risultato = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SelezionaUtentiScreen(
            mode: UtenteMode.operaio,
            preselezionati: currentOperaiIds,
          ),
        ),
      );

      if (risultato != null) {
        await _api.aggiornaListaOperaiCantiere(widget.cantiere.id, risultato);
        setState(() {
          _numeroOperai = risultato.length;
        });
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Errore: $e')));
    } finally {
      if (mounted) setState(() => _isUpdatingUtenti = false);
    }
  }

  Future<void> _gestisciFasi() async {
    setState(() {
      _isLoadingFasi = true;
    });

    try {
      final fasiAttuali = await _api.getFasiCantiere(widget.cantiere.id.toString());
      if (!mounted) return;

      final List<Fase>? fasiModificate = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => AssociaFasiScreen(fasiIniziali: fasiAttuali),
        ),
      );

      if (fasiModificate != null && mounted) {
        await _api.sincronizzaFasiCantiere(
          idCantiere: widget.cantiere.id,
          fasiAggiornate: fasiModificate,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Fasi aggiornate con successo')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Errore: $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingFasi = false;
        });
      }
    }
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2.0),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.grey.shade500,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildEditButton({required VoidCallback onPressed}) {
    return Transform.translate(
      offset: const Offset(-8, 0),
      child: TextButton.icon(
        onPressed: _isUpdatingUtenti ? null : onPressed,
        icon: Icon(Icons.edit, size: 14, color: _isUpdatingUtenti ? Colors.grey : _purpleColor),
        label: Text(
          'MODIFICA',
          style: TextStyle(fontSize: 12, color: _isUpdatingUtenti ? Colors.grey : _purpleColor, fontWeight: FontWeight.bold),
        ),
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
          minimumSize: const Size(0, 32),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );
  }

  Widget _buildImageFallback() {
    return Container(
      color: Colors.blueGrey.shade700,
      width: double.infinity,
      height: double.infinity,
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.construction, size: 64, color: Colors.white54),
          SizedBox(height: 8),
          Text('Nessuna immagine', style: TextStyle(color: Colors.white54)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: SingleChildScrollView(
        child: Stack(
          children: [
            SizedBox(
              height: 260,
              width: double.infinity,
              child: _imageUrl != null
                  ? Image.network(
                _imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => _buildImageFallback(),
              )
                  : _buildImageFallback(),
            ),
            Container(
              margin: const EdgeInsets.only(top: 230),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Card(
                      elevation: 8,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      color: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.cantiere.nome,
                              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.black),
                            ),
                            const SizedBox(height: 20),
                            _buildLabel('Luogo'),
                            Text(
                              widget.cantiere.luogo,
                              style: const TextStyle(fontSize: 18, color: Colors.black),
                            ),
                            const SizedBox(height: 16),
                            _buildLabel('Capocantiere'),
                            Text(
                              _nomeCapocantiere,
                              style: const TextStyle(fontSize: 18, color: Colors.black),
                            ),
                            _buildEditButton(onPressed: _modificaCapocantiere),
                            const SizedBox(height: 12),
                            _buildLabel('Dipendenti'),
                            Text(
                              '$_numeroOperai Operai',
                              style: const TextStyle(fontSize: 18, color: Colors.black),
                            ),
                            _buildEditButton(onPressed: _modificaOperai),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text('Fasi', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: 0.5,
                            minHeight: 12,
                            backgroundColor: Colors.grey.shade300,
                            color: _primaryColor,
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 54,
                          child: ElevatedButton.icon(
                            onPressed: _isLoadingFasi ? null : _gestisciFasi,
                            icon: _isLoadingFasi
                                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                : const Icon(Icons.calendar_month),
                            label: Text(_isLoadingFasi ? 'ATTENDI...' : 'GESTISCI FASI', style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.0)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primaryColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              elevation: 0,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text('Report', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 54,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => StoricoProblematicheScreen(
                                    isMittente: true,
                                    cantiereId: widget.cantiere.id,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.bar_chart),
                            label: const Text('VISUALIZZA REPORT', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.0)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primaryColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              elevation: 0,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
            Positioned(
              top: MediaQuery.of(context).padding.top + 16,
              left: 16,
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.black26,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}