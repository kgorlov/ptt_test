import 'dart:typed_data';
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter_sound/flutter_sound.dart';
import 'package:ptt_test/utils/talker.dart';

/// Надёжный VoicePlayer для PCM16 (signed 16-bit little-endian, mono)
class VoicePlayer {
  static final Talker _talker = Talker();

  static bool _isInitialized = false;
  static FlutterSoundPlayer? _flutterSoundPlayer;
  static int _sampleRate = 24000;
  static int _frameSize = 60;
  static bool _isPlaying = false;

  /// Минимальный рекомендуемый bufferSize в байтах (для стабильности)
  static const int _minBufferSizeBytes = 4096;

  /// Инициализация (вызвать один раз)
  static Future<void> initialize({int? sampleRate, int? frameSize}) async {
    if (_isInitialized) {
      if (sampleRate != null) _sampleRate = sampleRate;
      if (frameSize != null) _frameSize = frameSize;
      return;
    }
    try {
      _flutterSoundPlayer = FlutterSoundPlayer();
      // Открываем аудио-сессию (рекомендуемый вызов для новых версий)
      await _flutterSoundPlayer!.openPlayer();
      if (sampleRate != null) _sampleRate = sampleRate;
      if (frameSize != null) _frameSize = frameSize;

      _isInitialized = true;
      _talker.info(
        'VoicePlayer инициализирован: sr=$_sampleRate, frame=$_frameSize',
      );
    } catch (e, st) {
      _talker.error('Ошибка инициализации VoicePlayer: $e\n$st');
    }
  }

  /// Преобразование Int16List -> Uint8List (LE)
  static Uint8List _int16ToUint8LE(Int16List pcm) {
    final bd = ByteData(pcm.length * 2);
    for (int i = 0; i < pcm.length; i++) {
      bd.setInt16(i * 2, pcm[i], Endian.little);
    }
    return bd.buffer.asUint8List();
  }

  /// Старт плеера (если ещё не стартовал). Подбирает bufferSize безопасно.
  static Future<void> _ensurePlayerStarted() async {
    if (!_isInitialized || _flutterSoundPlayer == null) {
      _talker.warning(
        'VoicePlayer не инициализирован, вызываю initialize() автоматически',
      );
      await initialize();
    }

    if (_isPlaying) return;

    // Рассчитаем bufferSize: хотя API принимает int, укажем адекватный минимум
    final calculated = (_frameSize * 2 * 1).clamp(_minBufferSizeBytes, 1 << 20);
    final bufferSizeBytes = calculated;

    try {
      // Если уже играет — остановим аккуратно
      if (_flutterSoundPlayer!.isPlaying) {
        await _flutterSoundPlayer!.stopPlayer();
      }

      await _flutterSoundPlayer!.startPlayerFromStream(
        codec: Codec.pcm16,
        sampleRate: _sampleRate,
        numChannels: 1,
        interleaved: true,
        bufferSize: bufferSizeBytes,
      );

      _isPlaying = true;
      _talker.info(
        'startPlayerFromStream: bufferSize=$bufferSizeBytes, sampleRate=$_sampleRate',
      );
    } catch (e, st) {
      _talker.error('Ошибка старта playerFromStream: $e\n$st');
      _isPlaying = false;
    }
  }

  /// Подача PCM данных (Int16List). Используем feedUint8FromStream с await — это
  /// даёт back-pressure и предотвращает гонки/перекрывающиеся подачы.
  static Future<void> playPcmData(Int16List pcmData) async {
    try {
      if (pcmData.isEmpty) return;

      await _ensurePlayerStarted();

      if (!_isPlaying || _flutterSoundPlayer == null) {
        _talker.warning('Плеер не запущен после ensure — пропуск пакета');
        return;
      }

      final bytes = _int16ToUint8LE(pcmData);

      // Важно: для interleaved Uint8List используем feedUint8FromStream (await).
      // Это обеспечивает последовательную обработку пакетов (flow control).
      await _flutterSoundPlayer!.feedUint8FromStream(bytes);

      _talker.info(
        'Feed done: samples=${pcmData.length}, bytes=${bytes.length}',
      );
    } catch (e, st) {
      _talker.error('Ошибка playPcmData: $e\n$st');
    }
  }

  /// Утилита для воспроизведения тестового звука
  static Future<void> playTestBeep({
    int frequency = 1000,
    int durationMs = 200,
    int sampleRate = 24000,
  }) async {
    await dispose();
    await initialize(sampleRate: sampleRate);
    final sampleCount = (sampleRate * durationMs ~/ 1000);
    final pcmData = Int16List(sampleCount);
    for (int i = 0; i < sampleCount; i++) {
      final t = i / sampleRate;
      pcmData[i] = (math.sin(2 * math.pi * frequency * t) * 32767).toInt();
    }
    await playPcmData(pcmData);
    await Future.delayed(Duration(milliseconds: durationMs + 50));
    await stop();
  }

  /// Остановка воспроизведения (не dispose)
  static Future<void> stop() async {
    try {
      _isPlaying = false;
      if (_flutterSoundPlayer != null && _flutterSoundPlayer!.isPlaying) {
        await _flutterSoundPlayer!.stopPlayer();
      }
      _talker.info('VoicePlayer: stop');
    } catch (e, st) {
      _talker.error('Ошибка stop: $e\n$st');
    }
  }

  /// Полное освобождение
  static Future<void> dispose() async {
    try {
      await stop();
      await _flutterSoundPlayer?.closePlayer();
      _flutterSoundPlayer = null;
      _isInitialized = false;
      _sampleRate = 24000;
      _frameSize = 60;
      _talker.info('VoicePlayer: disposed');
    } catch (e, st) {
      _talker.error('Ошибка dispose: $e\n$st');
    }
  }
}
