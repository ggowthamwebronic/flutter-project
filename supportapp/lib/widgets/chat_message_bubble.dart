import 'package:flutter/material.dart';
import 'dart:io';
import 'package:supportapp/models/chat_message.dart';

class ChatMessageBubble extends StatefulWidget {
  final ChatMessage message;
  final Function(String)? onReact;
  final VoidCallback? onImageTap;

  const ChatMessageBubble({
    super.key,
    required this.message,
    this.onReact,
    this.onImageTap,
  });

  @override
  State<ChatMessageBubble> createState() => _ChatMessageBubbleState();
}

class _ChatMessageBubbleState extends State<ChatMessageBubble> {
  bool _showReactions = false;
  bool _isHovering = false;
  final List<String> _availableReactions = ['👍', '❤️', '😂', '😮', '😢', '🎉'];

  // Handle reaction click
  void _handleReactionClick(String emoji) {
    if (widget.onReact != null) {
      // Check if this emoji is already reacted
      final hasReacted = widget.message.reactions.contains(emoji);
      
      if (hasReacted) {
        // Remove reaction (toggle off)
        // We need to tell parent to remove this reaction
        widget.onReact!('remove:$emoji');
      } else {
        // Add reaction
        widget.onReact!(emoji);
      }
      
      setState(() {
        _showReactions = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) {
        setState(() {
          _isHovering = true;
        });
      },
      onExit: (_) {
        setState(() {
          _isHovering = false;
          _showReactions = false;
        });
      },
      child: GestureDetector(
        onLongPress: () {
          setState(() {
            _showReactions = !_showReactions;
          });
        },
        onTap: () {
          if (_showReactions) {
            setState(() {
              _showReactions = false;
            });
          }
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: widget.message.isUser
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              // Sender name (for support messages only)
              if (!widget.message.isUser)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    widget.message.userEmail.split('@').first,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),

              // Message bubble
              Row(
                mainAxisAlignment: widget.message.isUser
                    ? MainAxisAlignment.end
                    : MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Support agent icon (left side)
                  if (!widget.message.isUser)
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: Colors.red.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.support_agent,
                        size: 16,
                        color: Colors.red.shade700,
                      ),
                    ),
                  const SizedBox(width: 8),

                  // Message content
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: widget.message.isUser
                            ? Colors.red.shade50
                            : Colors.grey.shade100,
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(16),
                          topRight: const Radius.circular(16),
                          bottomLeft:
                              Radius.circular(widget.message.isUser ? 16 : 0),
                          bottomRight:
                              Radius.circular(widget.message.isUser ? 0 : 16),
                        ),
                        border: Border.all(
                          color: widget.message.isUser
                              ? Colors.red.shade100
                              : Colors.grey.shade300,
                          width: 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Image preview
                          if (widget.message.imageUrl != null &&
                              widget.message.imageUrl!.isNotEmpty)
                            _buildImagePreview(widget.message.imageUrl!),
                          if (widget.message.imageUrl != null &&
                              widget.message.text.isNotEmpty)
                            const SizedBox(height: 8),

                          // Message text
                          if (widget.message.text.isNotEmpty)
                            Text(
                              widget.message.text,
                              style: TextStyle(
                                color: Colors.grey.shade800,
                                fontSize: 14,
                              ),
                            ),

                          // File attachment
                          if (widget.message.fileName != null &&
                              widget.message.imageUrl == null)
                            Container(
                              padding: const EdgeInsets.all(8),
                              margin: const EdgeInsets.only(top: 8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    _getFileIcon(widget.message.fileName!),
                                    color: Colors.red.shade700,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      widget.message.fileName!,
                                      style: const TextStyle(fontSize: 12),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                  // User icon (right side)
                  if (widget.message.isUser)
                    Container(
                      width: 28,
                      height: 28,
                      margin: const EdgeInsets.only(left: 8),
                      decoration: BoxDecoration(
                        color: Colors.red.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.person,
                        size: 16,
                        color: Colors.red.shade700,
                      ),
                    ),
                ],
              ),

              // Timestamp and status row (BELOW message bubble)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  mainAxisAlignment: widget.message.isUser
                      ? MainAxisAlignment.end
                      : MainAxisAlignment.start,
                  children: [
                    Text(
                      _formatTime(widget.message.timestamp),
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey.shade500,
                      ),
                    ),
                    if (widget.message.isUser)
                      Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: Icon(
                          Icons.done_all,
                          size: 12,
                          color:
                              widget.message.isRead ? Colors.blue : Colors.grey,
                        ),
                      ),
                  ],
                ),
              ),

              // Existing reactions with REMOVE option
              if (widget.message.reactions.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Wrap(
                    spacing: 4,
                    children: widget.message.reactions
                        .map((reaction) => GestureDetector(
                              onTap: () {
                                // Tap on existing reaction to remove it
                                if (widget.onReact != null) {
                                  widget.onReact!('remove:$reaction');
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.grey.shade300,
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  reaction,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                            ))
                        .toList(),
                  ),
                ),

              // Reaction selector (appears BELOW timestamp on hover)
              if ((_isHovering || _showReactions) && widget.onReact != null)
                Container(
                  margin: const EdgeInsets.only(top: 6),
                  child: _buildReactionSelector(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReactionSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: _availableReactions
            .map((emoji) {
              // Check if this emoji is already reacted
              final hasReacted = widget.message.reactions.contains(emoji);
              
              return GestureDetector(
                onTap: () => _handleReactionClick(emoji),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: hasReacted
                        ? Colors.red.shade50  // Highlight if already reacted
                        : Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: hasReacted
                          ? Colors.red.shade200  // Border color for reacted
                          : Colors.grey.shade200,
                      width: hasReacted ? 1.5 : 1,
                    ),
                  ),
                  child: Text(
                    emoji,
                    style: TextStyle(
                      fontSize: 16,
                      color: hasReacted ? Colors.red.shade700 : Colors.black,
                    ),
                  ),
                ),
              );
            })
            .toList(),
      ),
    );
  }

  // ... rest of the methods (image preview, file icon, etc.) remain same
  Widget _buildImagePreview(String imageUrl) {
    // Check if it's a network URL or local file
    final isNetworkUrl = imageUrl.startsWith('http');

    if (isNetworkUrl) {
      return GestureDetector(
        onTap: widget.onImageTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            imageUrl,
            width: double.infinity,
            height: 150,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return _buildImagePlaceholder();
            },
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return _buildImageLoading();
            },
          ),
        ),
      );
    } else {
      // Local file
      final file = File(imageUrl);
      return FutureBuilder<bool>(
        future: file.exists(),
        builder: (context, snapshot) {
          if (snapshot.data == true) {
            return GestureDetector(
              onTap: widget.onImageTap,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  file,
                  width: double.infinity,
                  height: 150,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return _buildImagePlaceholder();
                  },
                ),
              ),
            );
          }
          return _buildImagePlaceholder();
        },
      );
    }
  }

  Widget _buildImagePlaceholder() {
    return Container(
      height: 150,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.image,
            size: 40,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 8),
          Text(
            'Image',
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageLoading() {
    return Container(
      height: 150,
      color: Colors.grey.shade200,
      child: Center(
        child: CircularProgressIndicator(
          color: Colors.red.shade700,
        ),
      ),
    );
  }

  IconData _getFileIcon(String fileName) {
    final ext = fileName.split('.').last.toLowerCase();
    if (['jpg', 'jpeg', 'png', 'gif'].contains(ext)) {
      return Icons.image;
    } else if (['mp4', 'mov', 'avi'].contains(ext)) {
      return Icons.video_file;
    } else if (['pdf'].contains(ext)) {
      return Icons.picture_as_pdf;
    } else if (['doc', 'docx'].contains(ext)) {
      return Icons.description;
    } else {
      return Icons.insert_drive_file;
    }
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}