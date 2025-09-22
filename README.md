# ptt_test

## Структура проекта

В этом репозитории содержатся два основных компонента:

1. **radio2** - Исходный клиентский проект на Kotlin для сервера Walkiefleet, который представляет собой рацию для Android устройств.

2. **Flutter PTT приложение** - Тестовое приложение рации, созданное на Flutter, расположено в корневой папке.

## Документация

В папке `doc` содержится описание протокола Walkiefleet.

## Ключевые файлы проекта radio2 для реализации подключения к серверу

Для реализации подключения к серверу WalkieFleet в Flutter приложении можно использовать следующие файлы из проекта radio2 как образец:

1. **`radio2/app/src/main/java/com/example/radio2/service/WebSocketService.kt`** - Основной сервис для управления WebSocket-соединением:
   - Установка и поддержание WebSocket-соединения
   - Обработка входящих сообщений
   - Отправка сообщений на сервер
   - Обработка переподключения
   - Работа с уведомлениями

2. **`radio2/app/src/main/java/com/example/radio2/data/DataModels.kt`** - Модели данных:
   - DeviceConfig - конфигурация устройства для отправки на сервер
   - DeviceData - данные устройства
   - LoginMessage - сообщение для авторизации

3. **`radio2/app/src/main/java/com/example/radio2/MessageHandlers.kt`** - Обработчики сообщений:
   - ServerConfigHandler - обработчик конфигурации сервера
   - ConfigServerResponseAckHandler - обработчик подтверждения конфигурации
   - LoginResponseHandler - обработчик ответа на авторизацию

4. **`radio2/app/src/main/java/com/example/radio2/MessageHandlerFactory.kt`** - Фабрика обработчиков сообщений:
   - Создание обработчиков в зависимости от типа сообщения

5. **`radio2/app/src/main/java/com/example/radio2/data/Protocol.kt`** - Константы протокола:
   - PTT_CONTROL - константы управления передачей
   - PTT_REQUEST - константы запросов
   - PTT_RESPONSE - константы ответов

6. **`radio2/app/src/main/java/com/example/radio2/data/HandlersStorage.kt`** - Хранилище конфигурации:
   - AudioConfigStorage - хранение параметров аудио
   - userDataStorage - хранение данных пользователя

7. **`radio2/app/src/main/java/com/example/radio2/Rtp/RtpServer.kt`** - RTP сервер:
   - Обработка RTP пакетов
   - Отправка пустых RTP пакетов

8. **`radio2/app/src/main/java/com/example/radio2/LoginNewActivity.kt`** - Активити для подключения:
   - Инициализация подключения к серверу
   - Управление сервисом WebSocket

