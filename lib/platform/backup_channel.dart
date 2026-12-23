import 'package:flutter/services.dart';

/// Salva e apre un file scelto dall'utente col selettore di sistema.
class BackupChannel {
  static const _channel = MethodChannel('com.koru/backup');

  /// `false` se l'utente ha annullato; lancia se la scrittura fallisce.
  Future<bool> save({required String name, required String content}) async =>
      (await _channel.invokeMethod<bool>('save', {
        'name': name,
        'content': content,
      })) ??
      false;

  /// Il testo del file scelto, `null` se l'utente ha annullato.
  Future<String?> open() => _channel.invokeMethod<String>('open');
}
