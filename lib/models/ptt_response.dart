// Model for PTT Response message
class PttResponse {
  final String messageId;
  final String destination;
  final int type; // 0=private voice, 2=group voice, 4=private video, 6=group video
  final int response; // 0=OK, 1=Busy

  PttResponse({
    required this.messageId,
    required this.destination,
    required this.type,
    required this.response,
  });

  Map<String, dynamic> toJson() {
    return {
      'MessageID': messageId,
      'Destination': destination,
      'Type': type,
      'Response': response,
    };
  }
}