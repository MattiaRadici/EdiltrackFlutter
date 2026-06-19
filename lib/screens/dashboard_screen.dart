import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../state/app_state.dart';
import '../utils/user_role.dart';
import '../services/supabase_service.dart';

import 'cantieri_screen.dart';
import 'dipendenti_screen.dart';
import 'nuova_problematica_screen.dart';
import 'storico_problematiche_screen.dart';
import 'profilo_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final SupabaseService _api = SupabaseService();
  int _selectedIndex = 0;
  bool _isLoading = true;

  final List<Widget> _capoScreens = [
    const CantieriScreen(),
    const DipendentiScreen(),
    const ProfiloScreen(), // Questa è la tua schermata Impostazioni/Profilo
  ];

  final List<Widget> _operaioScreens = [
    const NuovaProblematicaScreen(),
    const StoricoProblematicheScreen(),
    const ProfiloScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _inizializzaUtente();
  }

  Future<void> _inizializzaUtente() async {
    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId != null) {
        final utente = await _api.getUtenteProfilo(userId);
        AppState.of(context).utenteCorrente = utente;
      }
    } catch (e) {
      debugPrint("Errore DB: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final utente = AppState.of(context).utenteCorrente;

    if (utente == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Errore: Impossibile caricare il profilo.'),
              TextButton(
                onPressed: () => Supabase.instance.client.auth.signOut(),
                child: const Text('Torna al Login'),
              )
            ],
          ),
        ),
      );
    }

    final isManager = utente.ruolo == UserRole.admin;
    final currentScreens = isManager ? _capoScreens : _operaioScreens;
    const primaryColor = Color(0xFFF76456);

    return Scaffold(
      body: currentScreens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (int index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        backgroundColor: Colors.white,
        selectedItemColor: primaryColor, // Colore Corallo per l'icona attiva
        unselectedItemColor: Colors.grey.shade400, // Colore spento per inattive
        showSelectedLabels: false, // Disabilita testo come nell'XML
        showUnselectedLabels: false, // Disabilita testo come nell'XML
        type: BottomNavigationBarType.fixed, // Evita animazioni di spostamento non volute
        elevation: 8,
        items: isManager
            ? const [
          BottomNavigationBarItem(
            icon: Icon(Icons.apartment, size: 28), // Equivalente di "home"
            label: 'Cantieri',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people, size: 28), // Equivalente di "personale"
            label: 'Dipendenti',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings, size: 28), // Equivalente di "impostazioni_icon"
            label: 'Impostazioni',
          ),
        ]
            : const [
          BottomNavigationBarItem(
            icon: Icon(Icons.add_alert, size: 28),
            label: 'Segnala',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history, size: 28),
            label: 'Storico',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings, size: 28),
            label: 'Impostazioni',
          ),
        ],
      ),
    );
  }
}