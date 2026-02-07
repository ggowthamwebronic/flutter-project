import 'package:flutter/material.dart';
import 'package:supportapp/screens/store_notifications_screen.dart';
import 'package:supportapp/services/api_services.dart';
import '../models/store_model.dart';
import '../utils/app_theme.dart';
import '../screens/store_restart_screen.dart';

class StoreCard extends StatefulWidget {
  final Store store;

  const StoreCard({super.key, required this.store});

  @override
  State<StoreCard> createState() => _StoreCardState();
}

class _StoreCardState extends State<StoreCard> {
  // Check if ANY main device is active
  bool get _hasMainDeviceActive {
    return widget.store.devices[DeviceType.dc] == DeviceStatus.active ||
           widget.store.devices[DeviceType.sm] == DeviceStatus.active ||
           widget.store.devices[DeviceType.tv] == DeviceStatus.active ||
           widget.store.devices[DeviceType.pt] == DeviceStatus.active;
  }

  // Check if ALL main devices are inactive/disabled
  bool get _allMainDevicesInactive {
    return (widget.store.devices[DeviceType.dc] == DeviceStatus.inactive ||
           widget.store.devices[DeviceType.dc] == DeviceStatus.disabled) &&
           (widget.store.devices[DeviceType.sm] == DeviceStatus.inactive ||
           widget.store.devices[DeviceType.sm] == DeviceStatus.disabled) &&
           (widget.store.devices[DeviceType.tv] == DeviceStatus.inactive ||
           widget.store.devices[DeviceType.tv] == DeviceStatus.disabled) &&
           (widget.store.devices[DeviceType.pt] == DeviceStatus.inactive ||
           widget.store.devices[DeviceType.pt] == DeviceStatus.disabled);
  }

  // Header background color based on overall device status
  Color get _headerBackgroundColor {
    // Use allDeviceStatus for header background (overall status)
    if (widget.store.allDeviceStatus != null) {
      final status = widget.store.allDeviceStatus!.toLowerCase();
      if (status == 'active') {
        return Colors.lightGreen;
      } else if (status == 'inactive') {
        return Colors.redAccent;
      }
    }
    
    // Fallback to checking individual devices
    if (_hasMainDeviceActive) {
      return Colors.lightGreen;
    } else if (_allMainDevicesInactive) {
      return Colors.redAccent;
    }
    
    return Colors.grey;
  }

  Color get _borderColor {
    if (_hasMainDeviceActive) {
      return AppTheme.activeGreen.withOpacity(0.3);
    } else if (_allMainDevicesInactive) {
      return AppTheme.inactiveRed.withOpacity(0.3);
    } else {
      return Colors.grey.withOpacity(0.2);
    }
  }

  Color get _shadowColor {
    if (_hasMainDeviceActive) {
      return Colors.green;
    } else if (_allMainDevicesInactive) {
      return Colors.red;
    } else {
      return Colors.grey;
    }
  }

 @override
Widget build(BuildContext context) {
  
  return Container(
    margin: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: Colors.grey[100], // Grey/white background for whole card
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: _borderColor,
        width: 2,
      ),
      boxShadow: [
        BoxShadow(
          color: _shadowColor.withOpacity(0.3),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => StoreRestartScreen(store: widget.store),
            ),
          );
        },
        child: LayoutBuilder(
          builder: (context, constraints) {
            final padding = constraints.maxWidth < 200 
                ? const EdgeInsets.all(8)
                : const EdgeInsets.all(12);
            
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with colored background
                Container(
                  padding: padding,
                  decoration: BoxDecoration(
                    color: _headerBackgroundColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(14),
                      topRight: Radius.circular(14),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildResponsiveHeader(context, constraints.maxWidth),
                      
                      if (constraints.maxWidth > 150)
                        ...[
                          const SizedBox(height: 6),
                          _buildAddress(),
                        ],
                    ],
                  ),
                ),
                
                // Device grid with grey/white background
                Padding(
                  padding: padding,
                  child: Column(
                    children: [
                      SizedBox(height: constraints.maxWidth < 200 ? 8 : 12),
                      _buildResponsiveDeviceGrid(constraints.maxWidth),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}

Widget _buildResponsiveHeader(BuildContext context, double maxWidth) {
  final apiService = ApiService();
  final notificationCount = apiService.getNotificationCountForStore(widget.store.id);
  
  return Row(
    children: [
      Expanded(
        child: Text(
          widget.store.name,
          style: TextStyle(
            fontSize: maxWidth < 200 ? 13 : 15,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
          maxLines: maxWidth < 200 ? 1 : 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      if (maxWidth > 150)
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => StoreNotificationsScreen(store: widget.store),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color:  Colors.orange,
              borderRadius: BorderRadius.circular(10),
              boxShadow:  [
                BoxShadow(
                  color: Colors.orange.withOpacity(0.4),
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
              ] ,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.notifications,
                  color: Colors.white,
                  size: maxWidth < 200 ? 12 : 14,
                ),
                if (notificationCount > 0 && maxWidth > 180)
                  ...[
                    const SizedBox(width: 2),
                    Text(
                      notificationCount.toString(),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: maxWidth < 200 ? 10 : 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
              ],
            ),
          ),
        ),
    ],
  );
}

Widget _buildResponsiveDeviceGrid(double maxWidth) {
  if (maxWidth < 200) {
    return Column(
      children: [
     Row(
      children: [
        _buildResponsiveDeviceItem(DeviceType.dc, widget.store.devices[DeviceType.dc], maxWidth),
        const SizedBox(width: 4),
        _buildResponsiveDeviceItem(DeviceType.sm, widget.store.devices[DeviceType.sm], maxWidth),
        const SizedBox(width: 4),
        _buildResponsiveDeviceItem(DeviceType.tv, widget.store.devices[DeviceType.tv], maxWidth),
        const SizedBox(width: 4),
          _buildResponsiveDeviceItem(DeviceType.tv, widget.store.devices[DeviceType.tv], maxWidth),
      ],
      
    ),
    const SizedBox(height: 6),
      Row(
        children: [
          _buildResponsiveDeviceItem(DeviceType.sf, widget.store.devices[DeviceType.sf], maxWidth),
          const SizedBox(width: 4),
          _buildResponsiveDeviceItem(DeviceType.vm, widget.store.devices[DeviceType.vm], maxWidth),
          const SizedBox(width: 4),
          _buildResponsiveDeviceItem(DeviceType.rt, widget.store.devices[DeviceType.rt], maxWidth),
          const SizedBox(width: 4),
          _buildResponsiveDeviceItem(DeviceType.cam, widget.store.devices[DeviceType.cam], maxWidth),
        ],
      ),
      ]
    );
    
  }
  
  return Column(
    children: [
      Row(
        children: [
          _buildResponsiveDeviceItem(DeviceType.dc, widget.store.devices[DeviceType.dc], maxWidth),
          const SizedBox(width: 4),
          _buildResponsiveDeviceItem(DeviceType.sm, widget.store.devices[DeviceType.sm], maxWidth),
          const SizedBox(width: 4),
          _buildResponsiveDeviceItem(DeviceType.pt, widget.store.devices[DeviceType.pt], maxWidth),
          const SizedBox(width: 4),
          _buildResponsiveDeviceItem(DeviceType.tv, widget.store.devices[DeviceType.tv], maxWidth),
        ],
      ),
      const SizedBox(height: 6),
      Row(
        children: [
          _buildResponsiveDeviceItem(DeviceType.sf, widget.store.devices[DeviceType.sf], maxWidth),
          const SizedBox(width: 4),
          _buildResponsiveDeviceItem(DeviceType.vm, widget.store.devices[DeviceType.vm], maxWidth),
          const SizedBox(width: 4),
          _buildResponsiveDeviceItem(DeviceType.rt, widget.store.devices[DeviceType.rt], maxWidth),
          const SizedBox(width: 4),
          _buildResponsiveDeviceItem(DeviceType.cam, widget.store.devices[DeviceType.cam], maxWidth),
        ],
      ),
    ],
  );
}

Widget _buildResponsiveDeviceItem(DeviceType type, DeviceStatus? status, double maxWidth) {
  final deviceStatus = status ?? DeviceStatus.disabled;
  final isSmallCard = maxWidth < 200;

  Color bgColor;
  Color iconColor;
  Color textColor;

  if (deviceStatus == DeviceStatus.active) {
    bgColor = Colors.green.shade50;
    iconColor = Colors.green.shade700;
    textColor = Colors.green.shade900;
  } else if (deviceStatus == DeviceStatus.inactive) {
    bgColor = Colors.red.shade50;
    iconColor = Colors.red.shade700;
    textColor = Colors.red.shade900;
  } else {
    bgColor = Colors.grey.shade100;
    iconColor = Colors.grey.shade500;
    textColor = Colors.grey.shade600;
  }

  return Expanded(
    child: Container(
      padding: EdgeInsets.symmetric(
        vertical: isSmallCard ? 4 : 6,
        horizontal: 2,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(isSmallCard ? 4 : 6),
        border: Border.all(color: iconColor.withOpacity(0.2), width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getDeviceIcon(type),
            size: isSmallCard ? 14 : 16,
            color: iconColor,
          ),
          if (!isSmallCard)
            ...[
              const SizedBox(height: 2),
              Text(
                type.name.toUpperCase(),
                style: TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                  height: 1.0,
                ),
              ),
            ],
        ],
      ),
    ),
  );
}

  IconData _getDeviceIcon(DeviceType type) {
    switch (type) {
      case DeviceType.dc:
        return Icons.door_front_door;
      case DeviceType.sm:
        return Icons.shopping_cart;
      case DeviceType.pt:
        return Icons.print;
      case DeviceType.tv:
        return Icons.tv;
      case DeviceType.sf:
        return Icons.storefront;
      case DeviceType.vm:
        return Icons.local_drink;
      case DeviceType.rt:
        return Icons.router;
      case DeviceType.cam:
        return Icons.videocam;
    }
  }
  
  Widget _buildAddress() {
    return Text(
      widget.store.address,
      style: TextStyle(
        fontSize: 12,
        color: Colors.grey[900],
        fontWeight: FontWeight.w500,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}