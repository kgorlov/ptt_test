import 'dart:io';
import 'dart:typed_data';
import 'package:ptt_test/utils/talker.dart';

/// Утилита для отправки RTP пакетов
class RtpSender {
  static final Talker _talker = Talker();
  static RawDatagramSocket? _socket;
  static int _ssrc = 0;
  static bool _isInitialized = false;

  /// Инициализирует RTP сокет
  static Future<void> initialize(int ssrc) async {
    if (_isInitialized) {
      _talker.info('RTP сокет уже инициализирован');
      return;
    }
    
    try {
      _ssrc = ssrc;
      _socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
      _isInitialized = true;
      _talker.info('RTP сокет инициализирован, локальный порт: ${_socket?.port}');
    } catch (e) {
      _talker.error('Ошибка инициализации RTP сокета: $e');
      _isInitialized = false;
    }
  }

  /// Отправляет пустой RTP пакет на указанный сервер
  static void sendEmptyRtpPacket(String serverAddress, int serverPort) {
    _talker.info('Попытка отправки пустого RTP пакета на $serverAddress:$serverPort');
    
    if (!_isInitialized || _socket == null) {
      _talker.warning('RTP сокет не инициализирован, пропускаем отправку');
      return;
    }

    _resolveAndSendEmptyRtpPacket(serverAddress, serverPort);
  }

  /// Преобразует доменное имя в IP-адрес и отправляет пустой RTP пакет
  static Future<void> _resolveAndSendEmptyRtpPacket(String serverAddress, int serverPort) async {
    try {
      _talker.info('Начинаем преобразование адреса $serverAddress');
      
      // Преобразуем доменное имя в IP-адрес
      final addresses = await InternetAddress.lookup(serverAddress);
      _talker.info('Получено ${addresses.length} адресов для $serverAddress');
      
      if (addresses.isNotEmpty) {
        final ipAddress = addresses.first.address;
        _talker.info('Преобразован адрес $serverAddress в $ipAddress');
        
        // Создаем пустой RTP пакет (минимальный размер 12 байт заголовка)
        final emptyPacket = Uint8List(12);
        
        // Версия RTP (2) в битах 0-1
        emptyPacket[0] = (2 << 6);
        
        // Тип полезной нагрузки (106 для mu-law)
        emptyPacket[1] = 106;
        
        // Номер последовательности (пока 0)
        emptyPacket[2] = 0;
        emptyPacket[3] = 0;
        
        // Временная метка (пока 0)
        emptyPacket[4] = 0;
        emptyPacket[5] = 0;
        emptyPacket[6] = 0;
        emptyPacket[7] = 0;
        
        // SSRC (источник потока)
        emptyPacket[8] = ((_ssrc >> 24) & 0xFF).toUnsigned(8);
        emptyPacket[9] = ((_ssrc >> 16) & 0xFF).toUnsigned(8);
        emptyPacket[10] = ((_ssrc >> 8) & 0xFF).toUnsigned(8);
        emptyPacket[11] = (_ssrc & 0xFF).toUnsigned(8);
        
        _talker.info('Создан RTP пакет, SSRC: $_ssrc');
        
        // Отправляем пакет
        final address = InternetAddress(ipAddress);
        _socket?.send(emptyPacket, address, serverPort);
        
        _talker.info('Отправлен пустой RTP пакет на $ipAddress:$serverPort');
      } else {
        _talker.error('Не удалось преобразовать адрес $serverAddress - получено 0 адресов');
      }
    } catch (e) {
      _talker.error('Ошибка отправки пустого RTP пакета: $e');
    }
  }

  /// Закрывает RTP сокет
  static void close() {
    _socket?.close();
    _socket = null;
    _isInitialized = false;
    _talker.info('RTP сокет закрыт');
  }
}