import 'dart:typed_data';
import 'dart:convert';

/// Утилита для декодирования голосовых данных из различных форматов в PCM
class VoiceDecoder {
  /// Декодирует один байт из формата Mu-law в PCM
  static int decodeMuLaw(int byte) {
    final a = byte ^ 0x55;
    final segment = (a & 0x70) >> 4;
    final t = ((a & 0x0F) << 4) + 8;
    final pcm = segment >= 1 ? t << segment : t;
    return (a & 0x80) == 0 ? pcm : -pcm;
  }

  /// Декодирует массив байтов из формата Mu-law в PCM
  static Int16List decodeMuLawToPCM(Uint8List data) {
    final pcm = Int16List(data.length);
    for (int i = 0; i < data.length; i++) {
      pcm[i] = decodeMuLaw(data[i]).toInt();
    }
    return pcm;
  }

  /// Обрабатывает голосовой пакет из Base64 строки
  /// Извлекает RTP пакет, затем Mu-law данные и декодирует их в PCM
  static Int16List processVoicePacket(String base64Message) {
    // Декодируем Base64 строку в байты (это RTP пакет)
    final rtpPacket = base64Decode(base64Message);
    
    // Извлекаем полезную нагрузку (пропускаем 12 байт RTP заголовка)
    // В документации сказано, что RTP заголовок имеет размер 12 байт
    final payload = rtpPacket.sublist(12);
    
    // Декодируем Mu-law в PCM
    final pcm = decodeMuLawToPCM(Uint8List.fromList(payload));
    
    return pcm;
  }

  /// Конвертирует PCM данные в массив значений с плавающей точкой
  static Float32List convertPCMToFloatArray(Int16List pcm) {
    final floatArray = Float32List(pcm.length);
    for (int i = 0; i < pcm.length; i++) {
      floatArray[i] = pcm[i] / 32768.0;
    }
    return floatArray;
  }

  /// Нормализует и усиливает PCM данные
  static Int16List amplifyPCM(Int16List pcm, double amplificationFactor) {
    // Находим максимальное значение в сигнале
    int maxValue = 0;
    for (int i = 0; i < pcm.length; i++) {
      final absValue = pcm[i].abs();
      if (absValue > maxValue) {
        maxValue = absValue;
      }
    }
    
    // Вычисляем коэффициент нормализации
    final normalizationFactor = maxValue > 0 ? 32767.0 / maxValue : 1.0;
    
    // Нормализуем и усиливаем сигнал
    final amplifiedPcm = Int16List(pcm.length);
    for (int i = 0; i < pcm.length; i++) {
      final normalized = (pcm[i] * normalizationFactor).toInt();
      final amplified = (normalized * amplificationFactor).toInt();
      amplifiedPcm[i] = amplified.clamp(-32768, 32767);
    }
    
    return amplifiedPcm;
  }
}