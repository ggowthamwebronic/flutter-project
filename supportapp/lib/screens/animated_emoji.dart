import 'package:flutter/material.dart';
import '../models/store_model.dart';

class AnimatedEmoji extends StatefulWidget {
  final DeviceStatus status;
  const AnimatedEmoji({super.key, required this.status});

  @override
  State<AnimatedEmoji> createState() => _AnimatedEmojiState();
}

class _AnimatedEmojiState extends State<AnimatedEmoji>
    with SingleTickerProviderStateMixin {
  late AnimationController _emojiController;

  @override
  void initState() {
    super.initState();
    _emojiController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _emojiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget emojiWidget;
    
    if (widget.status == DeviceStatus.active) {
      
      emojiWidget = Image.asset(
        'assets/activemonkey.gif',
        width: 40,
        height: 40,
        errorBuilder: (context, error, stackTrace) {
          // Fallback if GIF fails to load
          return const Text('🐵', style: TextStyle(fontSize: 24));
        },
      );
    } else if (widget.status == DeviceStatus.inactive) {
      emojiWidget = Image.asset(
        'assets/yoyomonkey.gif',
        width: 40,
        height: 40,
        errorBuilder: (context, error, stackTrace) {
          // Fallback if GIF fails to load
          return const Text('😡', style: TextStyle(fontSize: 24));
        },
      );
      
    } else {
      emojiWidget = const Text('🙈', style: TextStyle(fontSize: 24));
    }

    // Only animate non-GIF emojis
    if (widget.status == DeviceStatus.active || widget.status == DeviceStatus.inactive) {
      return emojiWidget; // Return GIF without animation wrapper
    }
    

    return AnimatedBuilder(
      animation: _emojiController,
      builder: (context, child) {
        double offset = (_emojiController.value * 6) - 3;
        return Transform.translate(
          offset: Offset(offset, 0),
          child: emojiWidget,
        );
      },
    );
  }
}