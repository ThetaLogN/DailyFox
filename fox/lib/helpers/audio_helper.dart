import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Gestisce i memo vocali del giorno: percorsi, nomi univoci ed eliminazione.
///
/// Come per le foto (`PhotoHelper`), nel database viene salvato **solo il nome del
/// file**, mai il percorso assoluto. Su iOS il contenitore dell'app ha un UUID che
/// cambia a ogni aggiornamento e reinstallazione: un percorso assoluto salvato oggi
/// punterebbe al vuoto dopo il prossimo update dell'App Store. Il percorso va
/// ricostruito a ogni lettura con [resolve].
class AudioHelper {
  AudioHelper._();

  /// Sottocartella dei documenti dove vivono i memo vocali.
  static const String _folder = 'audios';

  /// La cartella degli audio, creata se non esiste.
  static Future<Directory> _audiosDirectory() async {
    final documents = await getApplicationDocumentsDirectory();
    final dir = Directory('${documents.path}/$_folder');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Nome file → file assoluto, ricalcolato a ogni chiamata.
  static Future<File> resolve(String fileName) async {
    final documents = await getApplicationDocumentsDirectory();
    return File('${documents.path}/$_folder/$fileName');
  }

  /// Restituisce il percorso assoluto in cui iniziare a registrare una nuova traccia.
  static Future<String> createRecordingPath(String dateKey) async {
    final dir = await _audiosDirectory();
    final fileName = fileNameFor(dateKey);
    return '${dir.path}/$fileName';
  }

  /// Nome file per una data, con marca temporale univoca (`YYYY-MM-DD_timestamp.m4a`).
  static String fileNameFor(String dateKey) =>
      '${dateKey}_${DateTime.now().millisecondsSinceEpoch}.m4a';

  /// Elimina il file specificato. Da chiamare quando un audio viene rimosso
  /// o sostituito per evitare accumulo di file orfani.
  static Future<void> delete(String fileName) async {
    try {
      final file = await resolve(fileName);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      debugPrint('Error deleting audio: $e');
    }
  }

  /// Verifica se il file audio esiste davvero sul disco.
  static Future<bool> exists(String fileName) async {
    try {
      final file = await resolve(fileName);
      return file.exists();
    } catch (_) {
      return false;
    }
  }
}
