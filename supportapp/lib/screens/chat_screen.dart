// screens/chat_screen.dart
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final String? senderName;
  final String? senderAvatar;
  final MessageStatus status;
  final List<Attachment>? attachments;
  final String? replyTo;
  final List<Reaction>? reactions;
  final bool isEdited;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.senderName,
    this.senderAvatar,
    this.status = MessageStatus.sent,
    this.attachments,
    this.replyTo,
    this.reactions,
    this.isEdited = false,
  });

  Map<String, dynamic> toJson() => {
        'text': text,
        'isUser': isUser,
        'timestamp': timestamp.toIso8601String(),
        'senderName': senderName,
        'senderAvatar': senderAvatar,
        'attachments': attachments?.map((a) => a.toJson()).toList(),
        'replyTo': replyTo,
        'reactions': reactions?.map((r) => r.toJson()).toList(),
        'isEdited': isEdited,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        text: json['text'] ?? '',
        isUser: json['isUser'] ?? false,
        timestamp: DateTime.parse(json['timestamp']),
        senderName: json['senderName'],
        senderAvatar: json['senderAvatar'],
        attachments: (json['attachments'] as List?)
            ?.map((a) => Attachment.fromJson(a))
            .toList(),
        replyTo: json['replyTo'],
        reactions: (json['reactions'] as List?)
            ?.map((r) => Reaction.fromJson(r))
            .toList(),
        isEdited: json['isEdited'] ?? false,
      );
}

class Attachment {
  final String url;
  final String name;
  final String type;
  final int size;

  Attachment({
    required this.url,
    required this.name,
    required this.type,
    required this.size,
  });

  Map<String, dynamic> toJson() => {
        'url': url,
        'name': name,
        'type': type,
        'size': size,
      };

  factory Attachment.fromJson(Map<String, dynamic> json) => Attachment(
        url: json['url'],
        name: json['name'],
        type: json['type'],
        size: json['size'],
      );
}

class Reaction {
  final String emoji;
  final int count;
  final bool userReacted;

  Reaction({
    required this.emoji,
    required this.count,
    this.userReacted = false,
  });

  Map<String, dynamic> toJson() => {
        'emoji': emoji,
        'count': count,
        'userReacted': userReacted,
      };

  factory Reaction.fromJson(Map<String, dynamic> json) => Reaction(
        emoji: json['emoji'],
        count: json['count'],
        userReacted: json['userReacted'] ?? false,
      );
}

enum MessageStatus { sending, sent, delivered, read, failed }

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  final TextEditingController _messageController = TextEditingController();
  final List<ChatMessage> _messages = [];
  final ScrollController _scrollController = ScrollController();
  bool _isConnected = true;
  bool _isTyping = false;
  late AnimationController _typingAnimationController;
  Timer? _pollTimer;
  final List<File> _selectedFiles = [];
  ChatMessage? _replyingTo;
  bool _showEmojiPicker = false;
  final ImagePicker _imagePicker = ImagePicker();

  // Discord Webhook URL - Replace with your actual webhook
  final String discordWebhook =
      'https://discord.com/api/webhooks/1436340094217752626/6kDTc_aH7w3MmwJdVYFetBCOIHmKd0rC8bxdOYqXHtKsrEzDrqEHTstuU_HPGAkz2hlU';

  // Backend API URL for receiving Discord messages
  final String backendApiUrl = 'YOUR_BACKEND_API_URL/messages';

  final List<String> _quickEmojis = ['👍', '❤️', '😂', '😮', '😢', '🎉', '🔥', '✅'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _typingAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..repeat();
    _addWelcomeMessage();
    _startPollingMessages();
  }

  void _startPollingMessages() {
    _pollTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      _fetchNewMessages();
    });
  }

  Future<void> _fetchNewMessages() async {
    try {
      final response = await http.get(
        Uri.parse(backendApiUrl),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> messagesJson = json.decode(response.body);
        for (var msgJson in messagesJson) {
          final msg = ChatMessage.fromJson(msgJson);
          if (!_messages.any((m) =>
              m.text == msg.text &&
              m.timestamp.difference(msg.timestamp).inSeconds.abs() < 2)) {
            setState(() {
              _messages.add(msg);
            });
            _scrollToBottom();
            _showNotification('${msg.senderName ?? "Support"}: ${msg.text}');
          }
        }
      }
    } catch (e) {
      print('Error fetching messages: $e');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _showNotification('New message received');
    }
  }

  void _showNotification(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF5865F2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.discord, color: Colors.white, size: 16),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message.length > 50 ? '${message.substring(0, 50)}...' : message,
                ),
              ),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          backgroundColor: const Color(0xFF2C2F33),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  void _addWelcomeMessage() {
    setState(() {
      _messages.add(ChatMessage(
        text: '👋 Welcome to Store Monitor Support! How can we help you today?',
        isUser: false,
        timestamp: DateTime.now(),
        senderName: 'Support Bot',
        senderAvatar: '🤖',
      ));
    });
  }

  Future<void> _sendMessageToDiscord(String text, {List<File>? files}) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse(discordWebhook));

      // Create embed for rich formatting
      final embed = {
        'embeds': [
          {
            'title': '📱 New Support Message',
            'description': text,
            'color': 15158332, // Red color
            'author': {
              'name': 'Store Monitor User',
              'icon_url':
                  'https://cdn-icons-png.flaticon.com/512/1077/1077114.png'
            },
            'timestamp': DateTime.now().toIso8601String(),
            'footer': {
              'text': 'Store Monitor Support',
              'icon_url':
                  'https://cdn-icons-png.flaticon.com/512/2950/2950294.png'
            },
          }
        ],
      };

      request.fields['payload_json'] = json.encode(embed);

      // Add file attachments
      if (files != null && files.isNotEmpty) {
        for (var i = 0; i < files.length; i++) {
          request.files.add(await http.MultipartFile.fromPath(
            'file$i',
            files[i].path,
          ));
        }
      }

      final response = await request.send();

      if (response.statusCode == 200 || response.statusCode == 204) {
        print('Message sent to Discord successfully');
        setState(() => _isConnected = true);
      } else {
        print('Failed to send message: ${response.statusCode}');
        setState(() => _isConnected = false);
      }
    } catch (e) {
      print('Error sending message to Discord: $e');
      setState(() => _isConnected = false);
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? image = await _imagePicker.pickImage(source: source);
    if (image != null) {
      setState(() {
        _selectedFiles.add(File(image.path));
      });
    }
  }

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.any,
    );

    if (result != null) {
      setState(() {
        _selectedFiles.addAll(result.paths.map((path) => File(path!)));
      });
    }
  }

  void _showAttachmentOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF2C2F33),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[600],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Color(0xFF5865F2)),
                title: const Text('Camera',
                    style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: Color(0xFF5865F2)),
                title: const Text('Gallery',
                    style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.insert_drive_file,
                    color: Color(0xFF5865F2)),
                title:
                    const Text('File', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  _pickFile();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty && _selectedFiles.isEmpty) return;

    final attachments = _selectedFiles
        .map((file) => Attachment(
              url: file.path,
              name: file.path.split('/').last,
              type: file.path.split('.').last,
              size: file.lengthSync(),
            ))
        .toList();

    final newMessage = ChatMessage(
      text: text,
      isUser: true,
      timestamp: DateTime.now(),
      status: MessageStatus.sending,
      attachments: attachments.isEmpty ? null : attachments,
      replyTo: _replyingTo?.text,
    );

    setState(() {
      _messages.add(newMessage);
      _messageController.clear();
      _replyingTo = null;
      _selectedFiles.clear();
    });

    _scrollToBottom();

    // Send to Discord
    await _sendMessageToDiscord(text,
        files: attachments.isNotEmpty
            ? attachments.map((a) => File(a.url)).toList()
            : null);

    if (mounted) {
      setState(() {
        _messages[_messages.length - 1] = ChatMessage(
          text: text,
          isUser: true,
          timestamp: newMessage.timestamp,
          status: _isConnected ? MessageStatus.delivered : MessageStatus.failed,
          attachments: newMessage.attachments,
          replyTo: newMessage.replyTo,
        );
      });
    }

    if (_isConnected) {
      setState(() => _isTyping = true);
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) {
        setState(() => _isTyping = false);
      }
    }
  }

  void _addReaction(int messageIndex, String emoji) {
    setState(() {
      final message = _messages[messageIndex];
      final reactions = message.reactions ?? [];
      final existingReaction = reactions.indexWhere((r) => r.emoji == emoji);

      if (existingReaction != -1) {
        reactions[existingReaction] = Reaction(
          emoji: emoji,
          count: reactions[existingReaction].count + 1,
          userReacted: true,
        );
      } else {
        reactions.add(Reaction(emoji: emoji, count: 1, userReacted: true));
      }

      _messages[messageIndex] = ChatMessage(
        text: message.text,
        isUser: message.isUser,
        timestamp: message.timestamp,
        senderName: message.senderName,
        senderAvatar: message.senderAvatar,
        status: message.status,
        attachments: message.attachments,
        replyTo: message.replyTo,
        reactions: reactions,
        isEdited: message.isEdited,
      );
    });
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pollTimer?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    _typingAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF36393F),
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: _messages.length + (_isTyping ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length && _isTyping) {
                  return _buildTypingIndicator();
                }
                return _buildMessageBubble(_messages[index], index);
              },
            ),
          ),
          if (_replyingTo != null) _buildReplyPreview(),
          if (_selectedFiles.isNotEmpty) _buildFilePreview(),
          _buildInputArea(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFF2C2F33),
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      title: Row(
        children: [
          Stack(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF5865F2),
                ),
                child: const Icon(Icons.support_agent, color: Colors.white, size: 20),
              ),
              if (_isConnected)
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: const Color(0xFF3BA55D),
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFF2C2F33), width: 2),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Discord Support',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  _isTyping
                      ? 'typing...'
                      : _isConnected
                          ? 'Online'
                          : 'Offline',
                  style: TextStyle(
                    color: _isTyping
                        ? const Color(0xFF5865F2)
                        : const Color(0xFFB9BBBE),
                    fontSize: 12,
                    fontWeight: _isTyping ? FontWeight.w500 : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.video_call, color: Color(0xFFB9BBBE)),
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Voice/Video call coming soon!')),
            );
          },
        ),
        IconButton(
          icon: const Icon(Icons.refresh, color: Color(0xFFB9BBBE)),
          onPressed: _fetchNewMessages,
        ),
        IconButton(
          icon: const Icon(Icons.more_vert, color: Color(0xFFB9BBBE)),
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            margin: const EdgeInsets.only(right: 12),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFF5865F2),
            ),
            child: const Icon(Icons.support_agent, color: Colors.white, size: 16),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF40444B),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(3, (index) {
                return AnimatedBuilder(
                  animation: _typingAnimationController,
                  builder: (context, child) {
                    final delay = index * 0.2;
                    final value = (_typingAnimationController.value - delay) % 1.0;
                    final opacity = (value < 0.5 ? value * 2 : (1 - value) * 2);
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: const Color(0xFFB9BBBE)
                            .withOpacity(opacity.clamp(0.3, 1.0)),
                        shape: BoxShape.circle,
                      ),
                    );
                  },
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message, int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment:
            message.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!message.isUser) ...[
            Container(
              width: 32,
              height: 32,
              margin: const EdgeInsets.only(right: 12, top: 4),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF5865F2),
              ),
              child: Center(
                child: Text(
                  message.senderAvatar ?? '👤',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: message.isUser
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                if (!message.isUser && message.senderName != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          message.senderName!,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF5865F2),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _formatTimestamp(message.timestamp),
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF72767D),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (message.replyTo != null) _buildReplyIndicator(message.replyTo!),
                GestureDetector(
                  onLongPress: () => _showMessageOptions(index, message),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: message.isUser
                          ? const Color(0xFF5865F2)
                          : const Color(0xFF40444B),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (message.text.isNotEmpty)
                          Text(
                            message.text,
                            style: TextStyle(
                              color: message.isUser
                                  ? Colors.white
                                  : const Color(0xFFDCDDDE),
                              fontSize: 15,
                              height: 1.4,
                            ),
                          ),
                        if (message.attachments != null &&
                            message.attachments!.isNotEmpty)
                          _buildAttachments(message.attachments!),
                      ],
                    ),
                  ),
                ),
                if (message.reactions != null && message.reactions!.isNotEmpty)
                  _buildReactions(message.reactions!, index),
                if (message.isUser)
                  Padding(
                    padding: const EdgeInsets.only(top: 4, right: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (message.isEdited)
                          const Padding(
                            padding: EdgeInsets.only(right: 4),
                            child: Text(
                              '(edited)',
                              style: TextStyle(
                                fontSize: 10,
                                color: Color(0xFF72767D),
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        Icon(
                          _getStatusIcon(message.status),
                          size: 14,
                          color: message.status == MessageStatus.failed
                              ? Colors.red
                              : const Color(0xFF72767D),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReplyIndicator(String replyText) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF2C2F33),
        borderRadius: BorderRadius.circular(8),
        border: Border(
          left: BorderSide(color: const Color(0xFF5865F2), width: 3),
        ),
      ),
      child: Text(
        replyText.length > 50 ? '${replyText.substring(0, 50)}...' : replyText,
        style: const TextStyle(
          color: Color(0xFF72767D),
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildAttachments(List<Attachment> attachments) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: attachments.map((attachment) {
        final isImage = ['jpg', 'jpeg', 'png', 'gif', 'webp']
            .contains(attachment.type.toLowerCase());

        if (isImage) {
          return Container(
            margin: const EdgeInsets.only(top: 8),
            constraints: const BoxConstraints(maxWidth: 250, maxHeight: 250),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              image: DecorationImage(
                image: FileImage(File(attachment.url)),
                fit: BoxFit.cover,
              ),
            ),
          );
        } else {
          return Container(
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF2C2F33),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.insert_drive_file,
                    color: Color(0xFF5865F2), size: 20),
                const SizedBox(width: 8),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        attachment.name,
                        style: const TextStyle(
                          color: Color(0xFF5865F2),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${(attachment.size / 1024).toStringAsFixed(1)} KB',
                        style: const TextStyle(
                          color: Color(0xFF72767D),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }
      }).toList(),
    );
  }

  Widget _buildReactions(List<Reaction> reactions, int messageIndex) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Wrap(
        spacing: 4,
        children: reactions.map((reaction) {
          return GestureDetector(
            onTap: () => _addReaction(messageIndex, reaction.emoji),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: reaction.userReacted
                    ? const Color(0xFF5865F2).withOpacity(0.2)
                    : const Color(0xFF2C2F33),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: reaction.userReacted
                      ? const Color(0xFF5865F2)
                      : Colors.transparent,
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(reaction.emoji, style: const TextStyle(fontSize: 14)),
                  const SizedBox(width: 4),
                  Text(
                    '${reaction.count}',
                    style: TextStyle(
                      color: reaction.userReacted
                          ? const Color(0xFF5865F2)
                          : const Color(0xFFB9BBBE),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  void _showMessageOptions(int index, ChatMessage message) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF2C2F33),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: _quickEmojis
                    .map((emoji) => Expanded(
                          child: GestureDetector(
                            onTap: () {
                              Navigator.pop(context);
                              _addReaction(index, emoji);
                            },
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF40444B),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Text(emoji,
                                    style: const TextStyle(fontSize: 20)),
                              ),
                            ),
                          ),
                        ))
                    .toList(),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.reply, color: Color(0xFF5865F2)),
              title: const Text('Reply', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                setState(() => _replyingTo = message);
              },
            ),
            if (message.isUser)
              ListTile(
                leading: const Icon(Icons.edit, color: Color(0xFF5865F2)),
                title: const Text('Edit', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  _messageController.text = message.text;
                },
              ),
            if (message.isUser)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Delete', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _messages.removeAt(index));
                },
              ),
            ListTile(
              leading: const Icon(Icons.copy, color: Color(0xFF5865F2)),
              title: const Text('Copy Text', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                // Copy to clipboard logic
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReplyPreview() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: const BoxDecoration(
        color: Color(0xFF2C2F33),
        border: Border(top: BorderSide(color: Color(0xFF40444B), width: 1)),
      ),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF5865F2),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _replyingTo!.senderName ?? 'You',
                  style: const TextStyle(
                    color: Color(0xFF5865F2),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  _replyingTo!.text.length > 50
                      ? '${_replyingTo!.text.substring(0, 50)}...'
                      : _replyingTo!.text,
                  style: const TextStyle(
                    color: Color(0xFFB9BBBE),
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Color(0xFFB9BBBE), size: 20),
            onPressed: () => setState(() => _replyingTo = null),
          ),
        ],
      ),
    );
  }

  Widget _buildFilePreview() {
    return Container(
      height: 100,
      padding: const EdgeInsets.all(8),
      decoration: const BoxDecoration(
        color: Color(0xFF2C2F33),
        border: Border(top: BorderSide(color: Color(0xFF40444B), width: 1)),
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _selectedFiles.length,
        itemBuilder: (context, index) {
          final file = _selectedFiles[index];
          final isImage = ['jpg', 'jpeg', 'png', 'gif', 'webp']
              .any((ext) => file.path.toLowerCase().endsWith(ext));

          return Stack(
            children: [
              Container(
                width: 80,
                margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF40444B),
                  borderRadius: BorderRadius.circular(8),
                  image: isImage
                      ? DecorationImage(
                          image: FileImage(file),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: !isImage
                    ? const Center(
                        child: Icon(Icons.insert_drive_file,
                            color: Color(0xFF5865F2), size: 32),
                      )
                    : null,
              ),
              Positioned(
                top: 4,
                right: 12,
                child: GestureDetector(
                  onTap: () => setState(() => _selectedFiles.removeAt(index)),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close, color: Colors.white, size: 16),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  IconData _getStatusIcon(MessageStatus status) {
    switch (status) {
      case MessageStatus.sending:
        return Icons.schedule;
      case MessageStatus.sent:
        return Icons.check;
      case MessageStatus.delivered:
        return Icons.done_all;
      case MessageStatus.read:
        return Icons.done_all;
      case MessageStatus.failed:
        return Icons.error_outline;
    }
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: const BoxDecoration(
        color: Color(0xFF40444B),
      ),
      child: SafeArea(
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.add_circle_outline, color: Color(0xFFB9BBBE)),
              onPressed: _showAttachmentOptions,
            ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF36393F),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: TextField(
                  controller: _messageController,
                  style: const TextStyle(color: Color(0xFFDCDDDE)),
                  decoration: const InputDecoration(
                    hintText: 'Message #support',
                    hintStyle: TextStyle(color: Color(0xFF72767D)),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                  maxLines: null,
                  textCapitalization: TextCapitalization.sentences,
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
            ),
            const SizedBox(width: 4),
            IconButton(
              icon: const Icon(Icons.emoji_emotions_outlined,
                  color: Color(0xFFB9BBBE)),
              onPressed: () => setState(() => _showEmojiPicker = !_showEmojiPicker),
            ),
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: Color(0xFF5865F2),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.send, color: Colors.white, size: 20),
                onPressed: _sendMessage,
                padding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h';
    } else if (difference.inDays == 1) {
      return 'Yesterday ${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}';
    } else {
      return '${timestamp.day}/${timestamp.month} ${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}';
    }
  }
}