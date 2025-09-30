import 'package:flutter/material.dart';
import 'package:ptt_test/services/walkie_fleet_service.dart';
import 'package:ptt_test/utils/talker.dart';
import 'package:ptt_test/widgets/audio_visualizer.dart';
import 'package:ptt_test/utils/audio_player.dart';

class CallPage extends StatefulWidget {
  const CallPage({super.key});

  @override
  State<CallPage> createState() => _CallPageState();
}

class _CallPageState extends State<CallPage> {
  final WalkieFleetService _walkieFleetService = WalkieFleetService();
  final Talker _talker = Talker();

  String _connectionStatus = "Не подключено";
  bool _isConnecting = false;
  bool _isReceivingVoice = false;
  double _voiceAmplitude = 0.0;
  String _pttStatus = "Нет активных вызовов";

  @override
  void initState() {
    super.initState();

    // Устанавливаем обработчики событий сервиса
    _walkieFleetService.onConnectionStatusChanged = (status) {
      setState(() {
        _connectionStatus = status;
        _isConnecting = status == "Подключение...";
      });
    };

    _walkieFleetService.onServerConfigReceived = (message) {
      _talker.info("Получена конфигурация сервера: $message");
    };

    _walkieFleetService.onConfigServerResponseAck = (message) {
      _talker.success("Сервер подтвердил конфигурацию: $message");
    };

    _walkieFleetService.onConfigServerResponseNack = (message) {
      _talker.error("Сервер отклонил конфигурацию: $message");
    };

    _walkieFleetService.onLoginResponse = (message) {
      _talker.info("Получен ответ на авторизацию: $message");
    };

    _walkieFleetService.onDeviceContext = (message) {
      _talker.info("Получен контекст устройства: $message");
    };

    // Обработчик активности голоса
    _walkieFleetService.onVoiceActivity = (amplitude) {
      setState(() {
        _isReceivingVoice = amplitude > 0.01; // Порог активности
        _voiceAmplitude = amplitude;
      });

      // Автоматически сбрасываем состояние через короткое время
      Future.delayed(const Duration(milliseconds: 100), () {
        if (mounted) {
          setState(() {
            _isReceivingVoice = false;
            _voiceAmplitude = 0.0;
          });
        }
      });
    };

    // Обработчик статуса PTT
    _walkieFleetService.onPttStatusChanged = (status) {
      setState(() {
        _pttStatus = status;
      });
    };
  }

  // Подключение к серверу
  void _connectToServer() async {
    if (!_walkieFleetService.isConnected) {
      await _walkieFleetService.connect();
    } else {
      _talker.info("Уже подключено к серверу");
    }
  }

  // Отключение от сервера
  void _disconnectFromServer() {
    if (_walkieFleetService.isConnected) {
      _walkieFleetService.disconnect();
    } else {
      _talker.info("Нет активного соединения");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Тест PTT WalkieFleet"),
        backgroundColor: _walkieFleetService.isConnected
            ? Colors.green
            : (_isConnecting ? Colors.orange : Colors.red),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Статус подключения
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Статус подключения",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _connectionStatus,
                      style: TextStyle(
                        fontSize: 16,
                        color: _walkieFleetService.isConnected
                            ? Colors.green
                            : (_isConnecting ? Colors.orange : Colors.red),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _isConnecting ? null : _connectToServer,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                            ),
                            child: const Text("Подключиться"),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _walkieFleetService.isConnected
                                ? _disconnectFromServer
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                            ),
                            child: const Text("Отключиться"),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Статус PTT
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Статус вызова",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(_pttStatus, style: const TextStyle(fontSize: 14)),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Визуализатор голоса
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Активность голоса",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    AudioVisualizer(
                      isReceiving: _isReceivingVoice,
                      amplitude: _voiceAmplitude,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isReceivingVoice
                          ? "Получение голосовых данных..."
                          : "Нет активности",
                      style: TextStyle(
                        fontSize: 14,
                        color: _isReceivingVoice ? Colors.blue : Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Кнопка вызова
            ElevatedButton.icon(
              onPressed: _walkieFleetService.isConnected
                  ? () async {
                      _talker.info("Кнопка вызова нажата");
                      // Воспроизвести beep
                      await VoicePlayer.playTestBeep();
                      // Здесь будет логика вызова
                    }
                  : null,
              icon: const Icon(Icons.call),
              label: const Text("Позвонить User7"),
            ),

            const SizedBox(height: 20),

            // Лог сообщений
            const Text(
              "Лог сообщений",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: SingleChildScrollView(
                    child: Text(
                      "Лог будет отображаться здесь\n"
                      "Пока что это заглушка - в реальном приложении здесь будут отображаться сообщения от Talker",
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
