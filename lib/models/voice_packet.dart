class VoicePacket {
  final String messageId;
  final String data; // Base64 encoded RTP packet
  final String? networkId;

  VoicePacket({
    required this.messageId,
    required this.data,
    this.networkId,
  });

  factory VoicePacket.fromJson(Map<String, dynamic> json) {
    return VoicePacket(
      messageId: json['MessageID'] as String,
      data: json['Data'] as String,
      networkId: json['NetworkID'] as String?,
    );
  }

  @override
  String toString() {
    return 'VoicePacket(messageId: $messageId, dataLength: ${data.length}, networkId: $networkId)';
  }
}