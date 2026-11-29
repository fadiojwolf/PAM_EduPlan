import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;

/// Адрес сервера. Переопределяется без правки кода:
///   flutter run --dart-define=API_BASE=http://192.168.1.50:8080
/// (физический телефон → IP ноутбука в локальной сети).
const _override = String.fromEnvironment('API_BASE');

String get apiBase {
  if (_override.isNotEmpty) return _override;
  if (kIsWeb) return 'http://localhost:8080';
  // Эмулятор Android не знает «localhost»: ноутбук для него — 10.0.2.2.
  if (Platform.isAndroid) return 'http://10.0.2.2:8080';
  return 'http://localhost:8080';
}
