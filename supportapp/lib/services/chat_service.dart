import 'dart:convert';
import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final String? fileUrl;
  final String? fileName;
  final String? fileType; // 'image', 'pdf', 'document'
  final List<String> reactions;
  final bool isRead;

  ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.fileUrl,
    this.fileName,
    this.fileType,
    this.reactions = const [],
    this.isRead = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'text': text,
    'isUser': isUser,
    'timestamp': timestamp.toIso8601String(),
    'fileUrl': fileUrl,
    'fileName': fileName,
    'fileType': fileType,
    'reactions': reactions,
    'isRead': isRead,
  };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
    id: json['id'],
    text: json['text'],
    isUser: json['isUser'],
    timestamp: DateTime.parse(json['timestamp']),
    fileUrl: json['fileUrl'],
    fileName: json['fileName'],
    fileType: json['fileType'],
    reactions: List<String>.from(json['reactions'] ?? []),
    isRead: json['isRead'] ?? false,
  );

  ChatMessage copyWith({
    String? id,
    String? text,
    bool? isUser,
    DateTime? timestamp,
    String? fileUrl,
    String? fileName,
    String? fileType,
    List<String>? reactions,
    bool? isRead,
  }) => ChatMessage(
    id: id ?? this.id,
    text: text ?? this.text,
    isUser: isUser ?? this.isUser,
    timestamp: timestamp ?? this.timestamp,
    fileUrl: fileUrl ?? this.fileUrl,
    fileName: fileName ?? this.fileName,
    fileType: fileType ?? this.fileType,
    reactions: reactions ?? this.reactions,
    isRead: isRead ?? this.isRead,
  );
}

class ChatService {
  static const String _webhookUrl = 'https://discord.com/api/webhooks/1436340094217752626/6kDTc_aH7w3MmwJdVYFetBCOIHmKd0rC8bxdOYqXHtKsrEzDrqEHTstuU_HPGAkz2hlU';
  static const String _botToken = 'YOUR_BOT_TOKEN';
  static const String _channelId = '1436340094217752626';
  static const String _storageKey = 'chat_messages';
  static const String _lastCheckKey = 'last_check_time';
  bool get isOnline => DateTime.now().hour >= 9 && DateTime.now().hour <= 18;
  final ImagePicker _picker = ImagePicker();
  Timer? _pollTimer;

  void startPolling(Function(ChatMessage) onNewMessage) {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 3), (_) async {
      await _checkNewMessages(onNewMessage);
    });
  }
Future<void> markAllAsRead() async {
    final msgs = await getMessages();
    for (int i = 0; i < msgs.length; i++) {
      msgs[i] = msgs[i].copyWith(isRead: true);
    }
    await _saveAll(msgs);
  }

  Future<void> clearChat() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }
  void stopPolling() {
    _pollTimer?.cancel();
  }

  Future<void> _checkNewMessages(Function(ChatMessage) onNewMessage) async {
    try {
      if (_botToken.contains('YOUR_BOT_TOKEN')) return;

      final prefs = await SharedPreferences.getInstance();
      final lastCheck = prefs.getInt(_lastCheckKey) ?? 0;
      final lastCheckTime = DateTime.fromMillisecondsSinceEpoch(lastCheck);

      final response = await http.get(
        Uri.parse('https://discord.com/api/v10/channels/$_channelId/messages?limit=10'),
        headers: {'Authorization': 'Bot $_botToken'},
      );

      if (response.statusCode == 200) {
        final messages = json.decode(response.body) as List;
        
        for (var msg in messages) {
          final timestamp = DateTime.parse(msg['timestamp']);
          
          if (timestamp.isAfter(lastCheckTime) && msg['webhook_id'] == null) {
            final newMsg = ChatMessage(
              id: msg['id'],
              text: msg['content'] ?? '',
              isUser: false,
              timestamp: timestamp,
            );
            
            await _saveMessage(newMsg);
            onNewMessage(newMsg);
          }
        }
        
        await prefs.setInt(_lastCheckKey, DateTime.now().millisecondsSinceEpoch);
      }
    } catch (e) {
      print('Error checking messages: $e');
    }
  }

  Future<void> sendMessage(String text, {XFile? imageFile, PlatformFile? file}) async {
    String? fileType;
    String? filePath;
    String? fileName;

    if (imageFile != null) {
      fileType = 'image';
      filePath = imageFile.path;
      fileName = imageFile.name;
    } else if (file != null) {
      fileName = file.name;
      if (file.extension == 'pdf') {
        fileType = 'pdf';
      } else {
        fileType = 'document';
      }
      filePath = kIsWeb ? null : file.path;
    }

    final msg = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      isUser: true,
      timestamp: DateTime.now(),
      fileUrl: filePath,
      fileName: fileName,
      fileType: fileType,
    );

    await _saveMessage(msg);
    
    try {
      if (kIsWeb) {
        // Web: Send text only
        await _sendTextOnly(text, fileName);
      } else {
        // Mobile/Desktop: Send with file
        if (imageFile != null || file != null) {
          await _sendWithFile(text, imageFile, file);
        } else {
          await _sendTextOnly(text, null);
        }
      }
    } catch (e) {
      print('Error sending to Discord: $e');
    }
  }

  Future<void> _sendTextOnly(String text, String? fileName) async {
    String content = text;
    if (fileName != null && text.isEmpty) {
      content = '📎 $fileName';
    } else if (fileName != null) {
      content = '📎 $text';
    }

    await http.post(
      Uri.parse(_webhookUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'content': content, 'username': 'User'}),
    );
  }

  Future<void> _sendWithFile(String text, XFile? imageFile, PlatformFile? file) async {
    final request = http.MultipartRequest('POST', Uri.parse(_webhookUrl));
    
    if (imageFile != null) {
      request.files.add(await http.MultipartFile.fromPath('file', imageFile.path));
    } else if (file != null && file.path != null) {
      request.files.add(await http.MultipartFile.fromPath('file', file.path!));
    }
    
    if (text.isNotEmpty) {
      request.fields['content'] = text;
    }
    
    await request.send();
  }

  Future<XFile?> pickImage(ImageSource source) async {
    try {
      return await _picker.pickImage(source: source, imageQuality: 85);
    } catch (e) {
      return null;
    }
  }

  Future<PlatformFile?> pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'txt', 'xls', 'xlsx'],
      );
      return result?.files.first;
    } catch (e) {
      return null;
    }
  }

  Future<void> addReaction(String msgId, String emoji) async {
    final msgs = await getMessages();
    final idx = msgs.indexWhere((m) => m.id == msgId);
    if (idx != -1) {
      final msg = msgs[idx];
      final reactions = List<String>.from(msg.reactions);
      reactions.contains(emoji) ? reactions.remove(emoji) : reactions.add(emoji);
      msgs[idx] = msg.copyWith(reactions: reactions);
      await _saveAll(msgs);
    }
  }

  Future<void> deleteMessage(String msgId) async {
    final msgs = await getMessages();
    msgs.removeWhere((m) => m.id == msgId);
    await _saveAll(msgs);
  }

  Future<void> editMessage(String msgId, String newText) async {
    final msgs = await getMessages();
    final idx = msgs.indexWhere((m) => m.id == msgId);
    if (idx != -1) {
      msgs[idx] = msgs[idx].copyWith(text: newText);
      await _saveAll(msgs);
    }
  }

  Future<void> _saveMessage(ChatMessage msg) async {
    final msgs = await getMessages();
    if (!msgs.any((m) => m.id == msg.id)) {
      msgs.add(msg);
      await _saveAll(msgs);
    }
  }

  Future<void> _saveAll(List<ChatMessage> msgs) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_storageKey, msgs.map((m) => json.encode(m.toJson())).toList());
  }

  Future<List<ChatMessage>> getMessages() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList(_storageKey) ?? [];
    if (data.isEmpty) {
      return [
        ChatMessage(
          id: 'welcome',
          text: '👋 Welcome to Support Chat!',
          isUser: false,
          timestamp: DateTime.now(),
        )
      ];
    }
    return data.map((s) => ChatMessage.fromJson(json.decode(s))).toList();
  }
}