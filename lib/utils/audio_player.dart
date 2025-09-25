import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';
import 'package:ptt_test/utils/talker.dart';

/// Аудио плеер для воспроизведения голосовых данных
class VoicePlayer {
  static final Talker _talker = Talker();
  static final AudioPlayer _audioPlayer = AudioPlayer();
  static bool _isInitialized = false;

  /// Инициализирует аудио плеер
  static Future<void> initialize() async {
    if (_isInitialized) {
      _talker.info('Аудио плеер уже инициализирован');
      return;
    }

    try {
      // Устанавливаем режим для голосовой связи
      await _audioPlayer.setReleaseMode(ReleaseMode.release);
      await _audioPlayer.setPlayerMode(PlayerMode.lowLatency);
      
      _isInitialized = true;
      _talker.info('Аудио плеер инициализирован');
    } catch (e) {
      _talker.error('Ошибка инициализации аудио плеера: $e');
    }
  }

  /// Воспроизводит PCM данные
  static void playPcmData(Int16List pcmData) {
    if (!_isInitialized) {
      _talker.warning('Аудио плеер не инициализирован');
      return;
    }

    try {
      // Конвертируем Int16List в Uint8List (PCM 16-bit)
      final byteData = Uint8List(pcmData.length * 2);
      for (int i = 0; i < pcmData.length; i++) {
        final sample = pcmData[i];
        byteData[i * 2] = sample & 0xFF;
        byteData[i * 2 + 1] = (sample >> 8) & 0xFF;
      }

      // Воспроизводим аудио данные
      _audioPlayer.play(BytesSource(byteData));
      
      _talker.info('Воспроизведено ${pcmData.length} сэмплов аудио данных');
    } catch (e) {
      _talker.error('Ошибка воспроизведения аудио данных: $e');
    }
  }

  /// Воспроизводит упрощенные PCM данные (для тестирования)
  static void playSimplePcmData(Float32List floatData) {
    if (!_isInitialized) {
      _talker.warning('Аудио плеер не инициализирован');
      return;
    }

    try {
      // Конвертируем Float32List в Int16List
      final pcmData = Int16List(floatData.length);
      for (int i = 0; i < floatData.length; i++) {
        pcmData[i] = (floatData[i] * 32767).toInt().clamp(-32768, 32767);
      }
      
      playPcmData(pcmData);
    } catch (e) {
      _talker.error('Ошибка воспроизведения упрощенных аудио данных: $e');
    }
  }

  /// Останавливает воспроизведение
  static Future<void> stop() async {
    try {
      await _audioPlayer.stop();
      _talker.info('Воспроизведение остановлено');
    } catch (e) {
      _talker.error('Ошибка остановки воспроизведения: $e');
    }
  }

  /// Освобождает ресурсы аудио плеера
  static Future<void> dispose() async {
    try {
      await _audioPlayer.dispose();
      _isInitialized = false;
      _talker.info('Аудио плеер освобожден');
    } catch (e) {
      _talker.error('Ошибка освобождения аудио плеера: $e');
    }
  }
}