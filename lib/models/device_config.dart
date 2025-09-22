class DeviceData {
  final String sessionID;
  final String id;
  final String deviceDescription;
  final String login;
  final String avatarHash;
  final String statusID;

  DeviceData({
    required this.sessionID,
    required this.id,
    required this.deviceDescription,
    required this.login,
    required this.avatarHash,
    required this.statusID,
  });

  Map<String, dynamic> toJson() {
    return {
      'SessionID': sessionID,
      'ID': id,
      'DeviceDescription': deviceDescription,
      'Login': login,
      'AvatarHash': avatarHash,
      'StatusID': statusID,
    };
  }

  @override
  String toString() {
    return 'DeviceData(sessionID: $sessionID, id: $id, deviceDescription: $deviceDescription, login: $login, avatarHash: $avatarHash, statusID: $statusID)';
  }
}

class DeviceConfig {
  final String messageID;
  final int ssrc;
  final String appName;
  final String versionName;
  final int versionCode;
  final int audioCodec;
  final bool voiceOverTcp;
  final String password;
  final DeviceData deviceData;

  DeviceConfig({
    required this.messageID,
    required this.ssrc,
    required this.appName,
    required this.versionName,
    required this.versionCode,
    required this.audioCodec,
    required this.voiceOverTcp,
    required this.password,
    required this.deviceData,
  });

  Map<String, dynamic> toJson() {
    return {
      'MessageID': messageID,
      'Ssrc': ssrc,
      'AppName': appName,
      'VersionName': versionName,
      'VersionCode': versionCode,
      'AudioCodec': audioCodec,
      'VoiceOverTcp': voiceOverTcp,
      'Password': password,
      'DeviceData': deviceData.toJson(),
    };
  }

  @override
  String toString() {
    return 'DeviceConfig(messageID: $messageID, ssrc: $ssrc, appName: $appName, versionName: $versionName, versionCode: $versionCode, audioCodec: $audioCodec, voiceOverTcp: $voiceOverTcp, password: $password, deviceData: $deviceData)';
  }
}

class LoginMessage {
  final String messageID;

  LoginMessage({required this.messageID});

  Map<String, dynamic> toJson() {
    return {
      'MessageID': messageID,
    };
  }

  @override
  String toString() {
    return 'LoginMessage(messageID: $messageID)';
  }
}