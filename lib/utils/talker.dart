import 'package:flutter/foundation.dart';

enum LogLevel {
  verbose,
  debug,
  info,
  warning,
  error,
  success,
}

class Talker {
  final LogLevel _minLevel;
  
  Talker({LogLevel minLevel = LogLevel.verbose}) : _minLevel = minLevel;
  
  void _log(LogLevel level, String message) {
    if (level.index >= _minLevel.index) {
      final timestamp = DateTime.now().toIso8601String();
      final levelStr = level.toString().split('.').last.toUpperCase();
      
      // Выводим сообщение в консоль
      if (kDebugMode) {
        print('[$timestamp] [$levelStr] $message');
      }
    }
  }
  
  void verbose(String message) {
    _log(LogLevel.verbose, message);
  }
  
  void debug(String message) {
    _log(LogLevel.debug, message);
  }
  
  void info(String message) {
    _log(LogLevel.info, message);
  }
  
  void warning(String message) {
    _log(LogLevel.warning, message);
  }
  
  void error(String message) {
    _log(LogLevel.error, message);
  }
  
  void success(String message) {
    _log(LogLevel.success, message);
  }
}