import 'package:flutter/material.dart';

/// Palette armonizzata per i voti 1–10, calibrata sulle superfici calde
/// chiare e scure di DailyFox e allineata alle 5 fasce testuali dell'app
/// (1–2, 3–4, 5–6, 7–8, 9–10).
class RatingPalette {
  const RatingPalette._();

  static const List<Color> _lightScale = [
    Color(0xFFC84B31), // 1–2: Terracotta caldo
    Color(0xFFD97236), // 3–4: Corallo ambrato
    Color(0xFFC98A27), // 5–6: Ocra dorata
    Color(0xFF5B8C5A), // 7–8: Salvia caldo
    Color(0xFF2D7A53), // 9–10: Smeraldo bosco
  ];

  static const List<Color> _darkScale = [
    Color(0xFFEA7A66), // 1–2: Corallo morbido
    Color(0xFFF09A59), // 3–4: Mandarino caldo
    Color(0xFFEAB354), // 5–6: Ambra luminosa
    Color(0xFF7CB67B), // 7–8: Salvia luminoso
    Color(0xFF56B886), // 9–10: Smeraldo morbido
  ];

  static int _bandIndex(int rating) {
    if (rating <= 2) return 0;
    if (rating <= 4) return 1;
    if (rating <= 6) return 2;
    if (rating <= 8) return 3;
    return 4;
  }

  /// Restituisce il colore armonizzato per [rating] (1–10) in base al tema.
  static Color of(BuildContext context, int rating) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scale = isDark ? _darkScale : _lightScale;
    return scale[_bandIndex(rating)];
  }

  /// Colore pieno adatto come sfondo con testo bianco sopra (es. badge o header).
  static Color solidOf(int rating) {
    return _lightScale[_bandIndex(rating)];
  }
}

