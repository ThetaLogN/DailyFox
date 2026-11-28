import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Motore aptico centralizzato di DailyFox.
///
/// Su iPhone sfrutta nativamente il **Taptic Engine** tramite `CoreHaptics` e
/// `UIFeedbackGenerator` (`.soft`, `.rigid`, `.success`, `.warning`, `.error` e
/// pattern multi-transiente personalizzati). Su altre piattaforme o nei test
/// esegue il fallback silenzioso verso [HapticFeedback].
class FoxHaptics {
  FoxHaptics._();

  static const MethodChannel _channel =
      MethodChannel('com.giorgiomartucci.DailyFox/haptics');

  static bool get _isIOS =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  /// Feedback progressivo per lo slider del voto (`1..10`).
  ///
  /// Ai voti bassi il tocco è morbido e sordo; salendo diventa più nitido e
  /// intenso; arrivando a `10` produce un doppio scatto cristallino di picco.
  static Future<void> ratingTick(int rating) async {
    if (_isIOS) {
      try {
        await _channel.invokeMethod<void>('ratingTick', {'rating': rating});
        return;
      } catch (_) {}
    }
    await HapticFeedback.selectionClick();
  }

  /// Rituale di conferma al salvataggio della giornata.
  static Future<void> saveSuccess() async {
    if (_isIOS) {
      try {
        await _channel.invokeMethod<void>('saveSuccess');
        return;
      } catch (_) {}
    }
    await HapticFeedback.mediumImpact();
  }

  /// Pattern "fuoco d'artificio / coriandoli" per lo sblocco di Badge, Streak e Caffè.
  static Future<void> celebration() async {
    if (_isIOS) {
      try {
        await _channel.invokeMethod<void>('celebration');
        return;
      } catch (_) {}
    }
    await HapticFeedback.heavyImpact();
  }

  /// Scossa di avviso (es. parola chiave mancante o rimozione elemento).
  static Future<void> warning() async {
    if (_isIOS) {
      try {
        await _channel.invokeMethod<void>('notification', {'type': 'warning'});
        return;
      } catch (_) {}
    }
    await HapticFeedback.mediumImpact();
  }

  /// Pattern di errore (es. salvataggio fallito).
  static Future<void> error() async {
    if (_isIOS) {
      try {
        await _channel.invokeMethod<void>('notification', {'type': 'error'});
        return;
      } catch (_) {}
    }
    await HapticFeedback.heavyImpact();
  }

  /// Impulso morbido e vellutato (`.soft`), ideale per sfogliamento pagine,
  /// apertura pannelli e pressioni preparatorie.
  static Future<void> soft({double intensity = 0.6}) async {
    if (_isIOS) {
      try {
        await _channel.invokeMethod<void>(
          'impact',
          {'style': 'soft', 'intensity': intensity},
        );
        return;
      } catch (_) {}
    }
    await HapticFeedback.lightImpact();
  }

  /// Impulso nitido e meccanico (`.rigid`), ideale per interruttori, scelte
  /// puntuali (emoji) e conferme rapide.
  static Future<void> rigid({double intensity = 0.7}) async {
    if (_isIOS) {
      try {
        await _channel.invokeMethod<void>(
          'impact',
          {'style': 'rigid', 'intensity': intensity},
        );
        return;
      } catch (_) {}
    }
    await HapticFeedback.selectionClick();
  }

  /// Scatto leggero di selezione (celle calendario, elementi secondari).
  static Future<void> selection() async {
    if (_isIOS) {
      try {
        await _channel.invokeMethod<void>('selection');
        return;
      } catch (_) {}
    }
    await HapticFeedback.selectionClick();
  }
}

