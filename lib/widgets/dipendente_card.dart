import 'package:flutter/material.dart';
import '../models/utente.dart';

class DipendenteCard extends StatelessWidget {
  final Utente dipendente;
  final VoidCallback onTap;

  // Parametri opzionali per la modalità selezione
  final bool showCheckbox;
  final bool isSelected;
  final ValueChanged<bool?>? onCheckboxChanged;

  const DipendenteCard({
    super.key,
    required this.dipendente,
    required this.onTap,
    this.showCheckbox = false,
    this.isSelected = false,
    this.onCheckboxChanged,
  });

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFFF76456);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 4, // Allineato all'XML (app:cardElevation="4dp")
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        // Bordo del colore primario dell'app
        side: const BorderSide(color: primaryColor, width: 2),
      ),
      color: Colors.white, // Sfondo bianco
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              // Immagine/Icona Sinistra (110x110dp come da XML)
              SizedBox(
                width: 110,
                height: 110,
                child: Image.asset(
                  'assets/logo.png', // Carica il logo della tua app
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    // Fallback nel caso in cui l'asset non sia ancora stato registrato in pubspec.yaml
                    return Container(
                      decoration: BoxDecoration(
                        color: primaryColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(Icons.person, color: Colors.white, size: 50),
                    );
                  },
                ),
              ),
              const SizedBox(width: 16),
              // Dati Anagrafici Destra
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${dipendente.nome} ${dipendente.cognome}',
                      style: const TextStyle(
                        fontSize: 18, // Allineato all'XML (18sp)
                        color: Colors.black,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 16), // Allineato all'XML (layout_marginBottom="16dp")
                    Text(
                      dipendente.ruolo.name.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 18, // Allineato all'XML (18sp)
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),

              // Checkbox condizionale
              if (showCheckbox)
                Checkbox(
                  value: isSelected,
                  activeColor: primaryColor,
                  onChanged: onCheckboxChanged,
                ),
            ],
          ),
        ),
      ),
    );
  }
}