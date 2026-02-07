
class Storetechstore {
  final String id;
  final String name;
  final String address;
  final StoretechstoreStatus status;
 Map<StoretechDeviceType, StoretechDeviceStatus> devices;
  final int notificationCount;
    final String? allDeviceStatus;

  Storetechstore({
    required this.id,
    required this.name,
    required this.address,
    required this.status,
    required this.devices,
    this.notificationCount = 0,
    this.allDeviceStatus,
  });

  
}

enum StoretechstoreStatus{
    open,
    preparation,
    closed
    
  }
  enum StoretechDeviceStatus {
  active,
  inactive,
  disabled,
}


enum StoretechDeviceType {
      dc,  // Door Controller
      sm,  // Shopping Machine
      pt,  // Printer
      tv,  // TV
      sf,  // Self Service
      vm,  // Vending Machine
      rt,  // Router
      cam, // Camera
}
