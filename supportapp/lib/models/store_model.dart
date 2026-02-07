// models/store_model.dart
import 'package:flutter/material.dart';
class Storeproject {
  final String id;
  final String name;
  final String? logo; // Optional logo path
  final bool isActive;

  Storeproject({
    required this.id,
    required this.name,
    this.logo,
    this.isActive = true,
  });

  // Factory method to create from JSON if needed
  factory Storeproject.fromJson(Map<String, dynamic> json) {
    return Storeproject(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      logo: json['logo'],
      isActive: json['isActive'] ?? true,
    );
  }

  // Convert to JSON if needed
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'logo': logo,
      'isActive': isActive,
    };
  }
}
class Store {
  final String id;
  final String name;
  final String address;
  final StoreStatus status;
 Map<DeviceType, DeviceStatus> devices;
  final int notificationCount;
    final String? allDeviceStatus;

  Store({
    required this.id,
    required this.name,
    required this.address,
    required this.status,
    required this.devices,
    this.notificationCount = 0,
    this.allDeviceStatus,
  });



bool get isActive {
    // Prioritize allDeviceStatus
    if (allDeviceStatus != null) {
      final status = allDeviceStatus!.toLowerCase();
      return status == 'active';
    }
    
    // Fallback to individual device check
    return (devices[DeviceType.dc] == DeviceStatus.active) ||
           (devices[DeviceType.sm] == DeviceStatus.active) ||
           (devices[DeviceType.tv] == DeviceStatus.active) ||
           (devices[DeviceType.pt] == DeviceStatus.active);
  }

  bool get isInactive {
    // Prioritize allDeviceStatus
    if (allDeviceStatus != null) {
      final status = allDeviceStatus!.toLowerCase();
      return status == 'inactive';
    }
    
    // Fallback: check if all main devices are inactive or disabled
    return (devices[DeviceType.dc] == DeviceStatus.inactive || 
           devices[DeviceType.dc] == DeviceStatus.disabled) &&
           (devices[DeviceType.sm] == DeviceStatus.inactive || 
           devices[DeviceType.sm] == DeviceStatus.disabled) &&
           (devices[DeviceType.tv] == DeviceStatus.inactive || 
           devices[DeviceType.tv] == DeviceStatus.disabled) &&
           (devices[DeviceType.pt] == DeviceStatus.inactive || 
           devices[DeviceType.pt] == DeviceStatus.disabled);
  }
  int get activeDevicesCount {
    return devices.values.where((s) => s == DeviceStatus.active).length;
  }

  int get inactiveDevicesCount {
    return devices.values.where((s) => s == DeviceStatus.inactive).length;
  }

 

  bool get isPreparation => status == StoreStatus.preparation;
  bool get isClosed => status == StoreStatus.closed;
  bool get isOpen => status == StoreStatus.open;


  int get disabledDevicesCount {
    return devices.values.where((d) => d == DeviceStatus.disabled).length;
  }

  // models/store_model.dart - UPDATED copyWith method

Store copyWith({
  String? id,
  String? name,
  String? address,
  StoreStatus? status,
  Map<DeviceType, DeviceStatus>? devices,
  int? notificationCount,
  String? allDeviceStatus,
}) {
  return Store(
    id: id ?? this.id,
    name: name ?? this.name,
    address: address ?? this.address,
    status: status ?? this.status,
    devices: devices ?? this.devices,
    notificationCount: notificationCount ?? this.notificationCount,
    allDeviceStatus: allDeviceStatus ?? this.allDeviceStatus, // Add this!
  );
}

  // JSON serialization
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'status': status.toString(),
      'devices': devices.map((key, value) => MapEntry(key.toString(), value.toString())),
      'notificationCount': notificationCount,
    };
  }

  factory Store.fromJson(Map<String, dynamic> json) {
    return Store(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      address: json['address'] ?? '',
      status: _parseStoreStatus(json['status']),
      devices: _parseDevices(json['devices']),
      notificationCount: json['notificationCount'] ?? 0,
    );
  }

  static StoreStatus _parseStoreStatus(dynamic status) {
    if (status == null) return StoreStatus.closed;
    final statusStr = status.toString().toLowerCase();
    switch (statusStr) {
      case 'open':
        return StoreStatus.open;
      case 'active':
        return StoreStatus.active;
      case 'inactive':
        return StoreStatus.inactive;
      case 'preparation':
        return StoreStatus.preparation;
      case 'closed':
        return StoreStatus.closed;
      default:
        return StoreStatus.closed;
    }
  }

  static Map<DeviceType, DeviceStatus> _parseDevices(dynamic devices) {
    if (devices == null) return {};
    
    final Map<DeviceType, DeviceStatus> result = {};
    
    if (devices is Map) {
      devices.forEach((key, value) {
        final deviceType = _parseDeviceType(key.toString());
        final deviceStatus = _parseDeviceStatus(value.toString());
        if (deviceType != null) {
          result[deviceType] = deviceStatus;
        }
      });
    }
    
    return result;
  }

  static DeviceType? _parseDeviceType(String type) {
    switch (type.toLowerCase()) {
      case 'dc':
      case 'door_controller':
        return DeviceType.dc;
      case 'sm':
      case 'shopping_machine':
        return DeviceType.sm;
      case 'pt':
      case 'printer':
        return DeviceType.pt;
      case 'tv':
        return DeviceType.tv;
      case 'sf':
      case 'self_service':
        return DeviceType.sf;
      case 'vm':
      case 'vending_machine':
        return DeviceType.vm;
      case 'rt':
      case 'router':
        return DeviceType.rt;
      case 'cam':
      case 'camera':
        return DeviceType.cam;
      default:
        return null;
    }
  }

  static DeviceStatus _parseDeviceStatus(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return DeviceStatus.active;
      case 'inactive':
        return DeviceStatus.inactive;
      case 'disabled':
        return DeviceStatus.disabled;
      default:
        return DeviceStatus.disabled;
    }
  }
}

enum StoreStatus {
  open,
  active,
  inactive,
  preparation,
  closed,
}

enum DeviceType {
  dc,  // Door Controller
  sm,  // Shopping Machine
  pt,  // Printer
  tv,  // TV
  sf,  // Self Service
  vm,  // Vending Machine
  rt,  // Router
  cam, // Camera
}

enum DeviceStatus {
  active,
  inactive,
  disabled,
}

// Extension for DeviceType display names
extension DeviceTypeExtension on DeviceType {
  String get displayName {
    switch (this) {
      case DeviceType.dc:
        return 'Door Controller';
      case DeviceType.sm:
        return 'Shopping Machine';
      case DeviceType.pt:
        return 'Printer';
      case DeviceType.tv:
        return 'TV';
      case DeviceType.sf:
        return 'Self Service';
      case DeviceType.vm:
        return 'Vending Machine';
      case DeviceType.rt:
        return 'Router';
      case DeviceType.cam:
        return 'Camera';
    }
  }
}

// StoreNotification class with updated parsing
class StoreNotification {
  final String id;
  final String shopId;
  final String? shopName;
  final String deviceName;
  final String message;
  final DateTime timestamp;
  final bool isConnected;
  final String? type;
  final String? priority;
  final String? picture;
  final String? status;

  StoreNotification({
    required this.id,
    required this.shopId,
    this.shopName,
    required this.deviceName,
    required this.message,
    required this.timestamp,
    required this.isConnected,
    this.type,
    this.priority,
    this.picture,
    this.status,
  });

  factory StoreNotification.fromJson(Map<String, dynamic> json) {
    // Parse shop_id
    final shopId = json['shop_id']?.toString() 
        ?? json['shopId']?.toString() 
        ?? json['storeId']?.toString() 
        ?? '';

    // Parse title as deviceName (e.g., "24SJU Finja - SM")
    final title = json['title']?.toString() ?? 'Unknown Device';
    
    // Extract device name from title (e.g., "SM" from "24SJU Finja - SM")
    String deviceName = title;
    if (title.contains(' - ')) {
      final parts = title.split(' - ');
      deviceName = parts.length > 1 ? parts.last : title;
    }

    // Parse description as message
    final message = json['desc']?.toString() 
        ?? json['description']?.toString() 
        ?? json['message']?.toString() 
        ?? 'No message';

    // Parse timestamp from 'time' field (Unix timestamp in milliseconds)
    DateTime timestamp;
    if (json['time'] != null) {
      try {
        final timeValue = json['time'];
        if (timeValue is int) {
          timestamp = DateTime.fromMillisecondsSinceEpoch(timeValue);
        } else if (timeValue is String) {
          timestamp = DateTime.fromMillisecondsSinceEpoch(int.parse(timeValue));
        } else {
          timestamp = DateTime.now();
        }
      } catch (e) {
        timestamp = DateTime.now();
      }
    } else if (json['created'] != null) {
      try {
        timestamp = DateTime.parse(json['created'].toString());
      } catch (e) {
        timestamp = DateTime.now();
      }
    } else {
      timestamp = DateTime.now();
    }

    // Parse connection status from description
    // "connected" in desc = true, "disconnected" in desc = false
    final isConnected = _parseConnectionStatus(json['desc']?.toString() ?? '');

    // Parse type (e.g., "Shopping_Machine", "Door_Controller")
    final type = json['type']?.toString();

    // Parse shop name from title (e.g., "24SJU Finja" from "24SJU Finja - SM")
    String? shopName;
    if (title.contains(' - ')) {
      final parts = title.split(' - ');
      shopName = parts.first;
    }

    return StoreNotification(
      id: json['id']?.toString() ?? '',
      shopId: shopId,
      shopName: shopName,
      deviceName: deviceName,
      message: message,
      timestamp: timestamp,
      isConnected: isConnected,
      type: type,
      priority: json['priority']?.toString(),
      picture: json['picture']?.toString(),
      status: json['status']?.toString(),
    );
  }

  static bool _parseConnectionStatus(String description) {
    final lowerDesc = description.toLowerCase();
    
    // Check for "connected" keywords
    if (lowerDesc.contains('connected') || 
        lowerDesc.contains('active') ||
        lowerDesc.contains('online')) {
      return true;
    }
    
    // Check for "disconnected" keywords
    if (lowerDesc.contains('disconnected') || 
        lowerDesc.contains('inactive') ||
        lowerDesc.contains('offline') ||
        lowerDesc.contains('failed')) {
      return false;
    }
    
    // Default to false for unknown status
    return false;
  }

  // Get device icon based on type
  String get deviceIcon {
    if (type == null) return '📱';
    
    switch (type!.toLowerCase()) {
      case 'shopping_machine':
        return '🛒';
      case 'door_controller':
        return '🚪';
      case 'printer':
        return '🖨️';
      case 'tv':
        return '📺';
      case 'camera':
        return '📹';
      case 'router':
        return '📡';
      default:
        return '📱';
    }
  }

  // Get status color
  Color get statusColor {
    return isConnected ? Colors.green : Colors.red;
  }

  // Format timestamp to readable string
  String get formattedTime {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return 'Just now';
        }
        return '${difference.inMinutes}m ago';
      }
      return '${difference.inHours}h ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${(difference.inDays / 7).floor()}w ago';
    }
  }

}