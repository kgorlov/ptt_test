import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:async';
import 'package:ptt_test/models/device_config.dart';
import 'package:ptt_test/models/voice_packet.dart';
import 'package:ptt_test/utils/audio_player.dart';
import 'package:ptt_test/utils/talker.dart';
import 'package:ptt_test/utils/voice_decoder.dart';
import 'package:ptt_test/utils/rtp_sender.dart';

class WalkieFleetService {
  static const String _serverUrl = 'wss://wfleet-inline.a505.ru:9997';
  static const String _login = 'user7';
  static const String _password = 'user7';

  WebSocket? _webSocket;
  bool _isConnected = false;
  final Talker _talker = Talker();

  // Таймер для отслеживания PING сообщений
  Timer? _pingTimer;
  int _pingTimeout = 30000; // По умолчанию 30 секунд

  // Параметры для RTP передачи
  int? _serverVoipPort;
  String? _currentCallId;
  int? _ssrc;

  // Аудио параметры из конфигурации сервера
  int? _audioBitRate;
  int? _audioSampleRate;
  int? _audioFrameSize;

  // Callbacks для обработки различных событий
  Function(Map<String, dynamic>)? onServerConfigReceived;
  Function(Map<String, dynamic>)? onConfigServerResponseAck;
  Function(Map<String, dynamic>)? onConfigServerResponseNack;
  Function(Map<String, dynamic>)? onLoginResponse;
  Function(Map<String, dynamic>)? onDeviceContext;
  Function(String)? onConnectionStatusChanged;
  Function(double)? onVoiceActivity; // Callback для активности голоса
  Function(String)? onPttStatusChanged; // Callback для статуса PTT

  bool get isConnected => _isConnected;

  // Генерация случайного SSRC
  int _generateSsrc() {
    final random = Random();
    return random.nextInt(0xFFFFFFFF);
  }

  // Генерация случайного SessionID в формате Base64
  String _generateSessionId() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (i) => random.nextInt(256));
    return base64Encode(bytes);
  }

  // Генерация Device ID в формате Base64
  String _generateDeviceId() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (i) => random.nextInt(256));
    return base64Encode(bytes);
  }

  // Создание конфигурации устройства
  DeviceConfig _createDeviceConfig(int ssrc, int voipPort) {
    final deviceData = DeviceData(
      sessionID: _generateSessionId(),
      id: _generateDeviceId(),
      deviceDescription:
          'MANUFACTURER=Flutter;MODEL=PTT_APP;SERIAL=12345;OSVERSION=5.0',
      login: _login,
      avatarHash: '',
      statusID: 'AAAAAAAAAAAAAAAAAAAAAA==',
    );

    return DeviceConfig(
      messageID: 'DEVICE_CONFIG',
      ssrc: ssrc,
      appName: 'FlutterPTT',
      versionName: '5.7.7',
      versionCode: 1,
      audioCodec: 2, // ULAW
      voiceOverTcp: true,
      password: _password,
      deviceData: deviceData,
    );
  }

  // Подключение к серверу
  Future<void> connect() async {
    try {
      _talker.info('Подключение к серверу: $_serverUrl');
      onConnectionStatusChanged?.call('Подключение...');

      _webSocket = await WebSocket.connect(_serverUrl);
      _isConnected = true;

      _talker.success('Успешное подключение к серверу');
      onConnectionStatusChanged?.call('Подключено');

      // Начинаем прослушивание сообщений
      _listenForMessages();
    } catch (e) {
      _talker.error('Ошибка подключения к серверу: $e');
      onConnectionStatusChanged?.call('Ошибка подключения: $e');
      _isConnected = false;
    }
  }

  // Прослушивание входящих сообщений
  void _listenForMessages() {
    _webSocket?.listen(
      (data) {
        try {
          _talker.info('Получено сообщение от сервера: $data');

          // Парсим JSON сообщение
          final List<dynamic> messages = jsonDecode(data);

          // Обрабатываем каждое сообщение в массиве
          for (var message in messages) {
            if (message is Map<String, dynamic>) {
              _handleMessage(message);
            }
          }
        } catch (e) {
          _talker.error('Ошибка обработки сообщения: $e');
        }
      },
      onError: (error) {
        _talker.error('Ошибка WebSocket: $error');
        _isConnected = false;
        onConnectionStatusChanged?.call('Ошибка соединения: $error');
      },
      onDone: () {
        _talker.warning('Соединение с сервером закрыто');
        _isConnected = false;
        onConnectionStatusChanged?.call('Отключено');
        _resetPingTimer();
      },
    );
  }

  // Обработка входящих сообщений
  void _handleMessage(Map<String, dynamic> message) {
    final String? messageId = message['MessageID'] as String?;

    if (messageId == null) {
      _talker.warning('Получено сообщение без MessageID: $message');
      return;
    }

    _talker.info('Обработка сообщения: $messageId');

    switch (messageId) {
      case 'SERVER_CONFIG':
        _handleServerConfig(message);
        break;
      case 'CONFIG_SERVER_RESPONSE_ACK':
        _handleConfigServerResponseAck(message);
        break;
      case 'CONFIG_SERVER_RESPONSE_NACK':
        _handleConfigServerResponseNack(message);
        break;
      case 'LOGIN_RESPONSE':
        _handleLoginResponse(message);
        break;
      case 'DEVICE_CONTEXT':
        _handleDeviceContext(message);
        break;
      case 'PING':
        _handlePing(message);
        break;
      case 'VOICE_PACKET':
        _handleVoicePacket(message);
        break;
      case 'PTT_CONTROL':
        _handlePttControl(message);
        break;
      default:
        _talker.warning('Неизвестный тип сообщения: $messageId');
    }
  }

  // Обработка SERVER_CONFIG сообщения
  Future<void> _handleServerConfig(Map<String, dynamic> message) async {
    _talker.success('Получена конфигурация сервера: $message');
    onServerConfigReceived?.call(message);

    // Извлекаем параметры сервера
    final int? voipPort = message['VoipPort'] as int?;
    final int? videoPort = message['VideoPort'] as int?;
    final int? audioBitRate = message['AudioBitRate'] as int?;
    final int? audioSampleRate = message['AudioSampleRate'] as int?;
    final int? audioFrameSize = message['AudioFrameSize'] as int?;

    _talker.info(
      'Параметры сервера: VoIP Port=$voipPort, Video Port=$videoPort, Audio Bit Rate=$audioBitRate, Audio Sample Rate=$audioSampleRate, Audio Frame Size=$audioFrameSize',
    );

    // Сохраняем VoIP порт для использования в RTP
    if (voipPort != null) {
      _serverVoipPort = voipPort;
    }

    // Сохраняем аудио параметры для использования в обработке голоса
    if (audioBitRate != null) {
      _audioBitRate = audioBitRate;
    }
    if (audioSampleRate != null) {
      _audioSampleRate = audioSampleRate;
    }
    if (audioFrameSize != null) {
      _audioFrameSize = audioFrameSize;
    }

    // Инициализируем аудиоплеер с параметрами сервера
    await VoicePlayer.initialize(
      sampleRate: audioSampleRate,
      frameSize: audioFrameSize,
    );

    // Генерируем SSRC и создаем конфигурацию устройства
    final int ssrc = _generateSsrc();
    _ssrc = ssrc; // Сохраняем SSRC для использования в RTP

    final DeviceConfig deviceConfig = _createDeviceConfig(
      ssrc,
      voipPort ?? 10000,
    );

    // Отправляем конфигурацию устройства
    _sendDeviceConfig(deviceConfig);
  }

  // Обработка CONFIG_SERVER_RESPONSE_ACK сообщения
  void _handleConfigServerResponseAck(Map<String, dynamic> message) {
    _talker.success('Сервер подтвердил конфигурацию: $message');
    onConfigServerResponseAck?.call(message);

    // Отправляем сообщение LOGIN
    _sendLogin();
  }

  // Обработка CONFIG_SERVER_RESPONSE_NACK сообщения
  void _handleConfigServerResponseNack(Map<String, dynamic> message) {
    _talker.error('Сервер отклонил конфигурацию: $message');
    onConfigServerResponseNack?.call(message);

    final int? responseCode = message['ResponseCode'] as int?;
    final String? reason = message['Reason'] as String?;

    _talker.error('Код ошибки: $responseCode, Причина: $reason');
  }

  // Обработка LOGIN_RESPONSE сообщения
  void _handleLoginResponse(Map<String, dynamic> message) {
    _talker.success('Получен ответ на авторизацию: $message');
    onLoginResponse?.call(message);

    final int? response = message['Response'] as int?;
    final String? userId = message['UserID'] as String?;

    if (response == 0) {
      _talker.success('Успешная авторизация. UserID: $userId');
      onConnectionStatusChanged?.call('Авторизован');
    } else {
      _talker.error('Ошибка авторизации. Код: $response');
      onConnectionStatusChanged?.call('Ошибка авторизации: $response');
    }
  }

  // Обработка DEVICE_CONTEXT сообщения
  void _handleDeviceContext(Map<String, dynamic> message) {
    _talker.success('Получен контекст устройства: $message');
    onDeviceContext?.call(message);

    final String? networkName = message['NetworkName'] as String?;
    final int? pingTimeout = message['PingTimeout'] as int?;

    // Устанавливаем таймаут для PING сообщений
    if (pingTimeout != null) {
      _pingTimeout = pingTimeout;
      _talker.info('Установлен таймаут PING: $_pingTimeout ms');
    }

    _talker.info(
      'Подключен к сети: $networkName, Ping Timeout: $pingTimeout ms',
    );
  }

  // Обработка PING сообщения
  void _handlePing(Map<String, dynamic> message) {
    _talker.info('Получено PING сообщение от сервера: $message');

    // Сбросим таймер, так как мы получили PING
    _resetPingTimer();

    // Отправим PONG ответ (в данном случае просто логируем,
    // так как протокол не требует явного ответа на PING)
    _talker.success('PING обработан, соединение активно');
  }

  // Обработка PTT_CONTROL сообщений
  void _handlePttControl(Map<String, dynamic> message) {
    try {
      final int? control = message['Control'] as int?;
      final String? sourceName = message['SourceName'] as String?;
      final String? targetName = message['TargetName'] as String?;
      final String? sourceId = message['SourceID'] as String?;
      final String? targetId = message['TargetID'] as String?;
      final String? callId = message['CallID'] as String?;

      _talker.info(
        'Получено PTT_CONTROL сообщение: Control=$control, Source=$sourceName, Target=$targetName',
      );

      if (control != null) {
        String statusMessage = "";

        switch (control) {
          case 0: // VOICE_PRIVATE_BEGIN
            statusMessage = 'Начало приватного вызова от $sourceName';
            _talker.info(statusMessage);
            // Отправляем PTT_RESPONSE для подтверждения входящего вызова
            _sendPttResponse(sourceId, 0); // 0 - тип приватного вызова
            break;
          case 1: // VOICE_PRIVATE_PRESSED
            statusMessage = 'PTT нажата в приватном вызове от $sourceName';
            _talker.info(statusMessage);
            // Отправляем пустой RTP пакет для получения голоса
            _sendEmptyRtpPacket();
            break;
          case 2: // VOICE_PRIVATE_RELEASED
            statusMessage = 'PTT отпущена в приватном вызове от $sourceName';
            _talker.info(statusMessage);
            break;
          case 3: // VOICE_PRIVATE_END
            statusMessage = 'Завершение приватного вызова от $sourceName';
            _talker.info(statusMessage);
            break;
          case 4: // VOICE_GROUP_BEGIN
            statusMessage =
                'Начало группового вызова от $sourceName к $targetName';
            _talker.info(statusMessage);
            break;
          case 5: // VOICE_GROUP_PRESSED
            statusMessage =
                'PTT нажата в групповом вызове от $sourceName к $targetName';
            _talker.info(statusMessage);
            // Отправляем пустой RTP пакет для получения голоса
            _sendEmptyRtpPacket();
            break;
          case 6: // VOICE_GROUP_RELEASED
            statusMessage =
                'PTT отпущена в групповом вызове от $sourceName к $targetName';
            _talker.info(statusMessage);
            break;
          case 7: // VOICE_GROUP_END
            statusMessage =
                'Завершение группового вызова от $sourceName к $targetName';
            _talker.info(statusMessage);
            break;
          case 9: // VOICE_PRIVATE_ENTER
            statusMessage = 'Устройство вошло в приватный вызов от $sourceName';
            _talker.info(statusMessage);
            if (callId != null) {
              _currentCallId = callId;
            }
            // Отправляем пустой RTP пакет для получения голоса
            _sendEmptyRtpPacket();
            break;
          case 10: // VOICE_GROUP_ENTER
            statusMessage =
                'Устройство вошло в групповой вызов от $sourceName к $targetName';
            _talker.info(statusMessage);
            if (callId != null) {
              _currentCallId = callId;
            }
            // Отправляем пустой RTP пакет для получения голоса
            _sendEmptyRtpPacket();
            break;
          default:
            statusMessage = 'Неизвестный тип контроля PTT: $control';
            _talker.warning(statusMessage);
        }

        // Обновляем статус PTT в UI
        onPttStatusChanged?.call(statusMessage);
      }
    } catch (e) {
      _talker.error('Ошибка обработки PTT_CONTROL сообщения: $e');
    }
  }

  // Обработка голосовых пакетов
  void _handleVoicePacket(Map<String, dynamic> message) {
    try {
      _talker.info('Получен голосовой пакет: ${message['MessageID']}');

      // Создаем объект голосового пакета
      final voicePacket = VoicePacket.fromJson(message);

      // Обрабатываем голосовые данные
      _processVoiceData(voicePacket);
    } catch (e) {
      _talker.error('Ошибка обработки голосового пакета: $e');
    }
  }

  // Сброс таймера PING
  void _resetPingTimer() {
    _pingTimer?.cancel();
    _pingTimer = Timer(Duration(milliseconds: _pingTimeout), () {
      _talker.warning(
        'Таймаут PING: не получено сообщений в течение ${_pingTimeout}ms',
      );
      _talker.warning(
        'Возможно, соединение потеряно. Рекомендуется переподключиться.',
      );
      // Здесь можно добавить автоматическое переподключение
    });
  }

  // Отправка конфигурации устройства
  void _sendDeviceConfig(DeviceConfig deviceConfig) {
    try {
      final List<Map<String, dynamic>> message = [deviceConfig.toJson()];
      final String jsonMessage = jsonEncode(message);

      _talker.info('Отправка конфигурации устройства: $jsonMessage');
      _webSocket?.add(jsonMessage);
    } catch (e) {
      _talker.error('Ошибка отправки конфигурации устройства: $e');
    }
  }

  // Отправка PTT_RESPONSE сообщения для подтверждения входящего вызова
  void _sendPttResponse(String? destination, int type) {
    try {
      final pttResponse = {
        'MessageID': 'PTT_RESPONSE',
        'Destination': destination,
        'Type': type,
        'Response': 0, // 0 = OK (подтверждение вызова)
      };

      final List<Map<String, dynamic>> message = [pttResponse];
      final String jsonMessage = jsonEncode(message);

      _talker.info('Отправка PTT_RESPONSE: $jsonMessage');
      _webSocket?.add(jsonMessage);
    } catch (e) {
      _talker.error('Ошибка отправки PTT_RESPONSE: $e');
    }
  }

  // Отправка LOGIN сообщения
  void _sendLogin() {
    try {
      final LoginMessage loginMessage = LoginMessage(messageID: 'LOGIN');
      final List<Map<String, dynamic>> message = [loginMessage.toJson()];
      final String jsonMessage = jsonEncode(message);

      _talker.info('Отправка сообщения LOGIN: $jsonMessage');
      _webSocket?.add(jsonMessage);
    } catch (e) {
      _talker.error('Ошибка отправки сообщения LOGIN: $e');
    }
  }

  // Отключение от сервера
  void disconnect() {
    _talker.info('Отключение от сервера');
    onConnectionStatusChanged?.call('Отключение...');

    _resetPingTimer();
    _webSocket?.close();
    _isConnected = false;

    _talker.success('Отключено от сервера');
    onConnectionStatusChanged?.call('Отключено');
  }

  // Обработка голосовых данных
  void _processVoiceData(VoicePacket voicePacket) async {
    try {
      _talker.info(
        'Обработка голосовых данных, длина: ${voicePacket.data.length}',
      );

      // Декодируем голосовые данные
      final pcmData = VoiceDecoder.processVoicePacket(voicePacket.data);

      // Вычисляем амплитуду для визуализации
      double amplitude = 0.0;
      if (pcmData.isNotEmpty) {
        // Для визуализации используем raw PCM
        int maxValue = 0;
        for (int i = 0; i < pcmData.length; i++) {
          final absValue = pcmData[i].abs();
          if (absValue > maxValue) {
            maxValue = absValue;
          }
        }
        amplitude = maxValue / 32768.0;

        // Воспроизводим аудио данные (без повторной инициализации)
        VoicePlayer.playPcmData(pcmData);
      }

      // Вызываем callback для визуализации
      onVoiceActivity?.call(amplitude);

      _talker.info('Голосовой пакет обработан, амплитуда: $amplitude');
    } catch (e) {
      _talker.error('Ошибка обработки голосовых данных: $e');
    }
  }

  // Отправка пустого RTP пакета для получения голоса
  void _sendEmptyRtpPacket() {
    try {
      if (_serverVoipPort != null && _ssrc != null) {
        // Извлекаем IP-адрес из URL сервера
        final uri = Uri.parse(_serverUrl);
        final serverAddress = uri.host;

        // Инициализируем RTP сокет с SSRC
        RtpSender.initialize(_ssrc!);

        // Отправляем пустой RTP пакет
        RtpSender.sendEmptyRtpPacket(serverAddress, _serverVoipPort!);

        _talker.info('Отправлен пустой RTP пакет для получения голоса');
      } else {
        _talker.warning(
          'Не удалось отправить пустой RTP пакет: отсутствуют SSRC или VoIP порт',
        );
      }
    } catch (e) {
      _talker.error('Ошибка отправки пустого RTP пакета: $e');
    }
  }
}
