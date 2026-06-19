import 'package:flutter/material.dart';
import '../models/utente.dart';

class AppState {
  // Istanza privata statica per il pattern Singleton
  static final AppState _instance = AppState._internal();

  // Costruttore factory che restituisce sempre la stessa istanza
  factory AppState() {
    return _instance;
  }

  AppState._internal();

  Utente? utenteCorrente;

  // Emula l'interfaccia dichiarativa dei widget di stato nativi di Flutter
  static AppState of(BuildContext context) {
    return _instance;
  }

  // Svuota la memoria durante il logout
  void clear() {
    utenteCorrente = null;
  }
}