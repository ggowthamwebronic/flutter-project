import 'package:flutter/material.dart';
import 'package:supportapp/screens/store_notifications_screen.dart';
import '../models/store_model.dart';
import '../utils/app_theme.dart';
import '../screens/store_restart_screen.dart';


class StoreListItem extends StatelessWidget {
  final Store store;
  final double delay;

  const StoreListItem({
    super.key,
    required this.store,
    this.delay = 0,
  });

  // Get header background color based on allDeviceStatus
  Color get _headerBackgroundColor {
    if (store.allDeviceStatus != null) {
      final status = store.allDeviceStatus!.toLowerCase();
      if (status == 'active') {
        return Colors.lightGreen;
      } else if (status == 'inactive') {
        return Colors.redAccent;
      }
    }
    
    // Fallback to checking individual devices
    final hasActive = (store.devices[DeviceType.dc] == DeviceStatus.active) ||
                      (store.devices[DeviceType.sm] == DeviceStatus.active) ||
                      (store.devices[DeviceType.tv] == DeviceStatus.active) ||
                      (store.devices[DeviceType.pt] == DeviceStatus.active);
    
    final allInactive = (store.devices[DeviceType.dc] == DeviceStatus.inactive ||
                        store.devices[DeviceType.dc] == DeviceStatus.disabled) &&
                       (store.devices[DeviceType.sm] == DeviceStatus.inactive ||
                        store.devices[DeviceType.sm] == DeviceStatus.disabled) &&
                       (store.devices[DeviceType.tv] == DeviceStatus.inactive ||
                        store.devices[DeviceType.tv] == DeviceStatus.disabled) &&
                       (store.devices[DeviceType.pt] == DeviceStatus.inactive ||
                        store.devices[DeviceType.pt] == DeviceStatus.disabled);
    
    if (hasActive) return Colors.lightGreen;
    if (allInactive) return Colors.redAccent;
    return Colors.grey;
  }

  Color get _borderColor {
    if (store.isActive) {
      return AppTheme.activeGreen.withOpacity(0.3);
    } else if (store.isInactive) {
      return AppTheme.inactiveRed.withOpacity(0.3);
    }
    return Colors.grey.withOpacity(0.2);
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: (400 + delay * 100).toInt()),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.grey[100], // Grey/white background for whole card
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _borderColor, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => StoreRestartScreen(store: store)),
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with colored background
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _headerBackgroundColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(10),
                    topRight: Radius.circular(10),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            store.name,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            store.address,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[900],
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                           builder: (_) => StoreNotificationsScreen(store: store),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.orange,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.orange.withOpacity(0.4),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.notifications_active, color: Colors.white, size: 14),
                            const SizedBox(width: 4),
                            Text(
                              store.notificationCount.toString(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Device chips with grey/white background
              Padding(
                padding: const EdgeInsets.all(16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: DeviceType.values.map((type) {
                    final status = store.devices[type] ?? DeviceStatus.disabled;
                    return _buildDeviceChip(type, status);
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDeviceChip(DeviceType type, DeviceStatus status) {
    Color bgColor;
    Color iconColor;
    Color textColor;
    
    if (status == DeviceStatus.active) {
      bgColor = Colors.green.shade100;
      iconColor = Colors.green.shade700;
      textColor = Colors.green.shade900;
    } else if (status == DeviceStatus.inactive) {
      bgColor = Colors.red.shade100;
      iconColor = Colors.red.shade700;
      textColor = Colors.red.shade900;
    } else {
      bgColor = Colors.grey.shade200;
      iconColor = Colors.grey.shade500;
      textColor = Colors.grey.shade600;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: iconColor.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_getDeviceIcon(type), size: 16, color: iconColor),
          const SizedBox(width: 6),
          Text(
            type.name.toUpperCase(),
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: textColor),
          ),
        ],
      ),
    );
  }

  IconData _getDeviceIcon(DeviceType type) {
    switch (type) {
      case DeviceType.dc: return Icons.door_front_door;
      case DeviceType.sm: return Icons.shopping_cart;
      case DeviceType.pt: return Icons.print;
      case DeviceType.tv: return Icons.tv;
      case DeviceType.sf: return Icons.storefront;
      case DeviceType.vm: return Icons.local_drink;
      case DeviceType.rt: return Icons.router;
      case DeviceType.cam: return Icons.videocam;
    }
  }
}