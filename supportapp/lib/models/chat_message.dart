import 'dart:io';

class ChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final String? imageUrl;
  final String? videoUrl;
  final String? fileUrl;
  final String? fileName;
  final String userEmail;
  final List<String> reactions;
  final bool isRead;

  ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.imageUrl,
    this.videoUrl,
    this.fileUrl,
    this.fileName,
    required this.userEmail,
    this.reactions = const [],
    this.isRead = false,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      text: json['text'] ?? '',
      isUser: json['isUser'] ?? false,
      timestamp: DateTime.parse(json['timestamp']),
      imageUrl: json['imageUrl'],
      videoUrl: json['videoUrl'],
      fileUrl: json['fileUrl'],
      fileName: json['fileName'],
      userEmail: json['userEmail'] ?? '',
      reactions: List<String>.from(json['reactions'] ?? []),
      isRead: json['isRead'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'isUser': isUser,
      'timestamp': timestamp.toIso8601String(),
      'imageUrl': imageUrl,
      'videoUrl': videoUrl,
      'fileUrl': fileUrl,
      'fileName': fileName,
      'userEmail': userEmail,
      'reactions': reactions,
      'isRead': isRead,
    };
  }
}