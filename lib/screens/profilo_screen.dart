import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../state/app_state.dart';
import '../services/supabase_service.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'auth_screen.dart';

class ProfiloScreen extends StatefulWidget {
  const ProfiloScreen({super.key});

  @override
  State<ProfiloScreen> createState() => _ProfiloScreenState();
}

class _ProfiloScreenState extends State<ProfiloScreen> {
  final Color _primaryColor = const Color(0xFFF76456); // Corallo
  final Color _bgColor = const Color(0xFFF5F5F5); // Grigio chiaro sfondo

  // Controller per i dati anagrafici
  late TextEditingController _nomeController;
  late TextEditingController _cognomeController;

  // Controller per la sicurezza
  final TextEditingController _oldPwdController = TextEditingController();
  final TextEditingController _newPwdController = TextEditingController();
  final TextEditingController _ripPwdController = TextEditingController();

  // Stato visibilità password
  bool _obsOldPwd = true;
  bool _obsNewPwd = true;
  bool _obsRipPwd = true;

  bool _isLoading = false;
  String? _imageUrl;

  @override
  void initState() {
    super.initState();
    // Pre-popola i campi con i dati dell'utente corrente
    final utente = AppState().utenteCorrente;
    _nomeController = TextEditingController(text: utente?.nome ?? '');
    _cognomeController = TextEditingController(text: utente?.cognome ?? '');
    if (utente?.img != null && utente!.img!.isNotEmpty) {
            _imageUrl = Supabase.instance.client.storage.from('utenti').getPublicUrl(utente.img!);
    }
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _cognomeController.dispose();
    _oldPwdController.dispose();
    _newPwdController.dispose();
    _ripPwdController.dispose();
    super.dispose();
  }

  Future<void> _logout() async {
    await Supabase.instance.client.auth.signOut();
    if (mounted) {
      AppState.of(context).clear();
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const AuthScreen()),
            (route) => false,
      );
    }
  }

  Future<void> _aggiornaProfilo() async {
    setState(() => _isLoading = true);
    try {
      final api = SupabaseService();
      final utente = AppState().utenteCorrente;
      if (utente != null) {
        await api.updateProfilo(
          uid: utente.uid, 
          nome: _nomeController.text.trim(), 
          cognome: _cognomeController.text.trim(),
        );
      }
      
      if (_newPwdController.text.isNotEmpty) {
        if (_newPwdController.text == _ripPwdController.text) {
          await api.updatePassword(_newPwdController.text);
        } else {
          throw Exception("Le nuove password non coincidono");
        }
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profilo aggiornato con successo')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Errore durante l\'aggiornamento: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _cambiaFoto() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null && mounted) {
      setState(() => _isLoading = true);
      try {
        final api = SupabaseService();
        final fileName = await api.uploadImmagine(File(image.path), bucketName: 'utenti');
        if (fileName != null) {
          final utente = AppState().utenteCorrente;
          if (utente != null) {
            await api.updateProfilo(uid: utente.uid, nome: utente.nome, cognome: utente.cognome, img: fileName);
            setState(() {
              _imageUrl = Supabase.instance.client.storage.from('utenti').getPublicUrl(fileName);
            });
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Foto aggiornata con successo')));
          }
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Errore caricamento foto: $e')));
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  void _eliminaAccount() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Elimina Account'),
        content: const Text('Sei sicuro di voler eliminare definitivamente il tuo account? Questa azione è irreversibile.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annulla'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              setState(() => _isLoading = true);
              try {
                final utente = AppState().utenteCorrente;
                if (utente != null) {
                  await SupabaseService().deleteUtente(utente.uid);
                  await _logout();
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Errore eliminazione: $e')));
                  setState(() => _isLoading = false);
                }
              }
            },
            child: const Text('Elimina', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // Metodo helper per costruire i campi di testo standardizzati
  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    bool isPassword = false,
    bool obscureText = false,
    VoidCallback? onToggleVisibility,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword ? obscureText : false,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide(color: _primaryColor),
        ),
        suffixIcon: isPassword
            ? IconButton(
          icon: Icon(
            obscureText ? Icons.visibility : Icons.visibility_off,
            color: Colors.grey.shade600,
          ),
          onPressed: onToggleVisibility,
        )
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Profilo',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 24),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0, top: 8.0, bottom: 8.0),
            child: OutlinedButton.icon(
              onPressed: _logout,
              icon: Icon(Icons.undo, color: _primaryColor, size: 18),
              label: Text('ESCI', style: TextStyle(color: _primaryColor, fontWeight: FontWeight.bold)),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: _primaryColor),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- Sezione Foto Profilo ---
            Align(
              alignment: Alignment.center,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  shape: BoxShape.circle,
                  image: _imageUrl != null
                      ? DecorationImage(
                          image: NetworkImage(_imageUrl!),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: _imageUrl == null
                    ? Icon(Icons.person, size: 50, color: Colors.grey.shade600)
                    : null,
              ),
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.center,
              child: OutlinedButton.icon(
                onPressed: _cambiaFoto,
                icon: Icon(Icons.camera_alt, color: _primaryColor, size: 18),
                label: Text('CAMBIA FOTO', style: TextStyle(color: _primaryColor, fontSize: 12)),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: _primaryColor),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                ),
              ),
            ),
            const SizedBox(height: 32),

            // --- Sezione Anagrafica ---
            _buildTextField(controller: _nomeController, hint: 'Nome'),
            const SizedBox(height: 16),
            _buildTextField(controller: _cognomeController, hint: 'Cognome'),
            const SizedBox(height: 24),

            // --- Sezione Sicurezza ---
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
                ],
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Sicurezza', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _oldPwdController,
                    hint: 'Vecchia Password',
                    isPassword: true,
                    obscureText: _obsOldPwd,
                    onToggleVisibility: () => setState(() => _obsOldPwd = !_obsOldPwd),
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: _newPwdController,
                    hint: 'Nuova Password',
                    isPassword: true,
                    obscureText: _obsNewPwd,
                    onToggleVisibility: () => setState(() => _obsNewPwd = !_obsNewPwd),
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: _ripPwdController,
                    hint: 'Ripeti Password',
                    isPassword: true,
                    obscureText: _obsRipPwd,
                    onToggleVisibility: () => setState(() => _obsRipPwd = !_obsRipPwd),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // --- Pulsante Aggiorna Profilo ---
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _aggiornaProfilo,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                ),
                child: _isLoading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Aggiorna Profilo', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 48),

            // --- Pulsante Elimina Account ---
            SizedBox(
              height: 50,
              child: OutlinedButton.icon(
                onPressed: _eliminaAccount,
                icon: Icon(Icons.delete, color: _primaryColor),
                label: Text('ELIMINA ACCOUNT', style: TextStyle(color: _primaryColor, fontWeight: FontWeight.bold)),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: _primaryColor),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  backgroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}