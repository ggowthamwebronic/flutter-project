import 'package:supportapp/models/store_model.dart';

enum TanluxStoreStatus { open, closed, maintenance, preparation }

enum TanluxDeviceType { dc, sm, pt, tv, sf, vm, rt, cam }

enum TanluxDeviceStatus { active, inactive, disabled }

class TanluxStore {
  final String id;
  final String name;
  final String address;
  final TanluxStoreStatus status;
  final Map<TanluxDeviceType, TanluxDeviceStatus> devices;
  final int notificationCount;
  final String? allDeviceStatus;

  TanluxStore({
    required this.id,
    required this.name,
    required this.address,
    required this.status,
    required this.devices,
    this.notificationCount = 0,
    this.allDeviceStatus,
  });

  TanluxStore copyWith({
    String? id,
    String? name,
    String? address,
    TanluxStoreStatus? status,
    Map<TanluxDeviceType, TanluxDeviceStatus>? devices,
    int? notificationCount,
    String? allDeviceStatus,
  }) {
    return TanluxStore(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      status: status ?? this.status,
      devices: devices ?? this.devices,
      notificationCount: notificationCount ?? this.notificationCount,
      allDeviceStatus: allDeviceStatus ?? this.allDeviceStatus,
    );
  }
}

class TanluxNotification {
  final String id;
  final String title;
  final String message;
  final DateTime timestamp;
  final bool isRead;
  final TanluxNotificationSeverity severity;

  TanluxNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    this.isRead = false,
    this.severity = TanluxNotificationSeverity.info,
  });
}

enum TanluxNotificationSeverity { info, warning, critical }

// ========================================
// STORETECH MODELS
// ========================================

enum StoretechStoreStatus { open, closed, maintenance, preparation, inactive }

enum StoretechDeviceType { dc, sm, pt, tv, sf, vm, rt, cam }

enum StoretechDeviceStatus { active, inactive, disabled }

class StoretechStore {
  final String id;
  final String name;
  final String address;
  final StoretechStoreStatus status;
  final Map<StoretechDeviceType, StoretechDeviceStatus> devices;
  final int notificationCount;
  final String? allDeviceStatus;

  StoretechStore({
    required this.id,
    required this.name,
    required this.address,
    required this.status,
    required this.devices,
    this.notificationCount = 0,
    this.allDeviceStatus,
  });

  StoretechStore copyWith({
    String? id,
    String? name,
    String? address,
    StoretechStoreStatus? status,
    Map<StoretechDeviceType, StoretechDeviceStatus>? devices,
    int? notificationCount,
    String? allDeviceStatus,
  }) {
    return StoretechStore(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      status: status ?? this.status,
      devices: devices ?? this.devices,
      notificationCount: notificationCount ?? this.notificationCount,
      allDeviceStatus: allDeviceStatus ?? this.allDeviceStatus,
    );
  }
}

class StoretechNotification {
  final String id;
  final String title;
  final String message;
  final DateTime timestamp;
  final bool isRead;
  final StoretechNotificationSeverity severity;

  StoretechNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    this.isRead = false,
    this.severity = StoretechNotificationSeverity.info,
  });
}

enum StoretechNotificationSeverity { info, warning, critical }

// ========================================
// CONVERTER UTILITIES (for UI compatibility)
// ========================================

class CompanyModelConverter {
  // Convert Tanlux to 24sju format for UI
  static Store tanluxToStore(TanluxStore tanlux) {
    return Store(
      id: tanlux.id,
      name: tanlux.name,
      address: tanlux.address,
      status: _convertTanluxStatus(tanlux.status),
      devices: _convertTanluxDevices(tanlux.devices),
      notificationCount: tanlux.notificationCount,
      allDeviceStatus: tanlux.allDeviceStatus,
    );
  }

  // Convert Storetech to 24sju format for UI
  static Store storetechToStore(StoretechStore storetech) {
    return Store(
      id: storetech.id,
      name: storetech.name,
      address: storetech.address,
      status: _convertStoretechStatus(storetech.status),
      devices: _convertStoretechDevices(storetech.devices),
      notificationCount: storetech.notificationCount,
      allDeviceStatus: storetech.allDeviceStatus,
    );
  }

  static StoreStatus _convertTanluxStatus(TanluxStoreStatus status) {
    switch (status) {
      case TanluxStoreStatus.open:
        return StoreStatus.open;
      case TanluxStoreStatus.closed:
        return StoreStatus.closed;
      case TanluxStoreStatus.maintenance:
        return StoreStatus.preparation;
      case TanluxStoreStatus.preparation:
        return StoreStatus.preparation;
    }
  }

  static StoreStatus _convertStoretechStatus(StoretechStoreStatus status) {
    switch (status) {
      case StoretechStoreStatus.open:
        return StoreStatus.open;
      case StoretechStoreStatus.closed:
        return StoreStatus.closed;
      case StoretechStoreStatus.maintenance:
        return StoreStatus.preparation;
      case StoretechStoreStatus.preparation:
        return StoreStatus.preparation;
      case StoretechStoreStatus.inactive:
        return StoreStatus.inactive;
    }
  }

  static Map<DeviceType, DeviceStatus> _convertTanluxDevices(
    Map<TanluxDeviceType, TanluxDeviceStatus> devices,
  ) {
    return {
      DeviceType.dc: _convertTanluxDeviceStatus(devices[TanluxDeviceType.dc]!),
      DeviceType.sm: _convertTanluxDeviceStatus(devices[TanluxDeviceType.sm]!),
      DeviceType.pt: _convertTanluxDeviceStatus(devices[TanluxDeviceType.pt]!),
      DeviceType.tv: _convertTanluxDeviceStatus(devices[TanluxDeviceType.tv]!),
      DeviceType.sf: _convertTanluxDeviceStatus(devices[TanluxDeviceType.sf]!),
      DeviceType.vm: _convertTanluxDeviceStatus(devices[TanluxDeviceType.vm]!),
      DeviceType.rt: _convertTanluxDeviceStatus(devices[TanluxDeviceType.rt]!),
      DeviceType.cam: _convertTanluxDeviceStatus(devices[TanluxDeviceType.cam]!),
    };
  }

  static Map<DeviceType, DeviceStatus> _convertStoretechDevices(
    Map<StoretechDeviceType, StoretechDeviceStatus> devices,
  ) {
    return {
      DeviceType.dc: _convertStoretechDeviceStatus(devices[StoretechDeviceType.dc]!),
      DeviceType.sm: _convertStoretechDeviceStatus(devices[StoretechDeviceType.sm]!),
      DeviceType.pt: _convertStoretechDeviceStatus(devices[StoretechDeviceType.pt]!),
      DeviceType.tv: _convertStoretechDeviceStatus(devices[StoretechDeviceType.tv]!),
      DeviceType.sf: _convertStoretechDeviceStatus(devices[StoretechDeviceType.sf]!),
      DeviceType.vm: _convertStoretechDeviceStatus(devices[StoretechDeviceType.vm]!),
      DeviceType.rt: _convertStoretechDeviceStatus(devices[StoretechDeviceType.rt]!),
      DeviceType.cam: _convertStoretechDeviceStatus(devices[StoretechDeviceType.cam]!),
    };
  }

  static DeviceStatus _convertTanluxDeviceStatus(TanluxDeviceStatus status) {
    switch (status) {
      case TanluxDeviceStatus.active:
        return DeviceStatus.active;
      case TanluxDeviceStatus.inactive:
        return DeviceStatus.inactive;
      case TanluxDeviceStatus.disabled:
        return DeviceStatus.disabled;
    }
  }

  static DeviceStatus _convertStoretechDeviceStatus(StoretechDeviceStatus status) {
    switch (status) {
      case StoretechDeviceStatus.active:
        return DeviceStatus.active;
      case StoretechDeviceStatus.inactive:
        return DeviceStatus.inactive;
      case StoretechDeviceStatus.disabled:
        return DeviceStatus.disabled;
    }
  }

  // // Convert notifications
  // static StoreNotification tanluxNotificationToStore(TanluxNotification notif) {
  //   return StoreNotification(
  //     id: notif.id,
  //     title: notif.title,
  //     message: notif.message,
  //     timestamp: notif.timestamp,
  //     isRead: notif.isRead,
  //     severity: _convertTanluxSeverity(notif.severity),
  //   );
  // }

  // static StoreNotification storetechNotificationToStore(StoretechNotification notif) {
  //   return StoreNotification(
  //     id: notif.id,
  //     title: notif.title,
  //     message: notif.message,
  //     timestamp: notif.timestamp,
  //     isRead: notif.isRead,
  //     severity: _convertStoretechSeverity(notif.severity),
  //   );
  // }

  // static NotificationSeverity _convertTanluxSeverity(TanluxNotificationSeverity severity) {
  //   switch (severity) {
  //     case TanluxNotificationSeverity.info:
  //       return NotificationSeverity.info;
  //     case TanluxNotificationSeverity.warning:
  //       return NotificationSeverity.warning;
  //     case TanluxNotificationSeverity.critical:
  //       return NotificationSeverity.critical;
  //   }
  // }

  // static NotificationSeverity _convertStoretechSeverity(StoretechNotificationSeverity severity) {
  //   switch (severity) {
  //     case StoretechNotificationSeverity.info:
  //       return NotificationSeverity.info;
  //     case StoretechNotificationSeverity.warning:
  //       return NotificationSeverity.warning;
  //     case StoretechNotificationSeverity.critical:
  //       return NotificationSeverity.critical;
  //   }
  // }
}