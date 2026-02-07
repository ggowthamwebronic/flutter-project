// widgets/store_quick_view_item.dart
import 'package:flutter/material.dart';
import '../models/store_model.dart';
import '../screens/animated_emoji.dart';
import '../screens/store_restart_screen.dart';

class StoreQuickViewItem extends StatelessWidget {
  final Store store;
  final int index;

  const StoreQuickViewItem({
    super.key,
    required this.store,
    required this.index,
  });

  bool _hasMainDevicesActive(Store store) {
    if (store.allDeviceStatus != null) {
      return store.allDeviceStatus!.toLowerCase() == 'active';
    }
    return (store.devices[DeviceType.dc] == DeviceStatus.active) ||
        (store.devices[DeviceType.sm] == DeviceStatus.active) ||
        (store.devices[DeviceType.tv] == DeviceStatus.active);
  }

  @override
  Widget build(BuildContext context) {
    /// Background color logic
    final Color cardColor = store.allDeviceStatus != null
        ? (store.allDeviceStatus!.toLowerCase() == 'active'
            ? const Color(0xFF90EE90)
            : const Color(0xFFFFCDD2))
        : (_hasMainDevicesActive(store)
            ? const Color(0xFF90EE90)
            : const Color(0xFFFFCDD2));

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: -100.0, end: 0.0),
          duration: Duration(milliseconds: 300 + (index * 30)),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) {
            return Transform.translate(
              offset: Offset(value, 0),
              child: Opacity(
                opacity: value == 0 ? 1.0 : (value + 100) / 100,
                child: child,
              ),
            );
          },
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => StoreRestartScreen(store: store),
                ),
              );
            },
            child: Container(
              color: cardColor,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  /// Store Name
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.4,
                    child: Text(
                      store.name,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ),

                  /// Device Emojis
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 12),
                      child: Wrap(
                        spacing: 10,
                        runSpacing: 2,
                        alignment: WrapAlignment.end,
                        children: DeviceType.values.map((type) {
                          final status =
                              store.devices[type] ?? DeviceStatus.disabled;
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.75),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: AnimatedEmoji(status: status),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                type.name.toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
