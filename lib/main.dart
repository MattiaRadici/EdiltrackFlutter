import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'screens/auth_screen.dart';
import 'screens/dashboard_screen.dart';

Future<void> main() async {
  // Obbligatorio quando si eseguono operazioni asincrone nel main prima di runApp
  WidgetsFlutterBinding.ensureInitialized();

  // Inizializza Supabase con le chiavi in chiaro
  await Supabase.initialize(
      url: "https://watdqglokjhebzqexevx.supabase.co",
      anonKey: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6IndhdGRxZ2xva2poZWJ6cWV4ZXZ4Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTM4OTAzNjcsImV4cCI6MjA2OTQ2NjM2N30.ZvwoCvGyPK2X0HLW_uirEoDw8G-k8LG_N8Gavrh4xRM"
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {

    //recupero sessione nel caso sia loggato
    final session = Supabase.instance.client.auth.currentSession;

    return MaterialApp(
      title: 'EdilTrack',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: session != null ? const DashboardScreen() : const AuthScreen()

    );
  }
}