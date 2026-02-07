
import 'dart:async';
import 'dart:math';
import 'package:supportapp/models/taluxstoremodel.dart';

import '../models/store_model.dart';

enum StoreType { sju, tanlux, storetech }

class MockCompanyService {
  static final MockCompanyService _instance = MockCompanyService._internal();
  factory MockCompanyService() => _instance;
  MockCompanyService._internal();

  final _tanluxController = StreamController<List<Store>>.broadcast();
  final _storetechController = StreamController<List<Store>>.broadcast();

  Stream<List<Store>> get tanluxStream => _tanluxController.stream;
  Stream<List<Store>> get storetechStream => _storetechController.stream;
Timer? _tanluxTimer;
Timer? _storetechTimer;
final _random = Random();

void startTanluxUpdates() {
  _tanluxTimer?.cancel();

  _tanluxTimer = Timer.periodic(const Duration(seconds: 5), (_) {
    final updatedStores = _getTanluxStores().map((store) {
      return CompanyModelConverter.tanluxToStore(
        store.copyWith(
          notificationCount: _random.nextInt(6), // 0–5
          status: TanluxStoreStatus
              .values[_random.nextInt(TanluxStoreStatus.values.length)],
        ),
      );
    }).toList();

    _tanluxController.add(updatedStores);
  });
}

  
 void startStoretechUpdates() {
  _storetechTimer?.cancel();

  _storetechTimer = Timer.periodic(const Duration(seconds: 5), (_) {
    final updatedStores = _getStoretechStores().map((store) {
      return CompanyModelConverter.storetechToStore(
        store.copyWith(
          notificationCount: _random.nextInt(8), // 0–7
          status: StoretechStoreStatus
              .values[_random.nextInt(StoretechStoreStatus.values.length)],
        ),
      );
    }).toList();

    _storetechController.add(updatedStores);
  });
}

  
  
  // Get stores for specific company (converted to Store for UI)
  List<Store> getStoresForCompany(StoreType company) {
    switch (company) {
      case StoreType.tanlux:
        return _getTanluxStores().map((store) => 
          CompanyModelConverter.tanluxToStore(store)
        ).toList();
      case StoreType.storetech:
        return _getStoretechStores().map((store) => 
          CompanyModelConverter.storetechToStore(store)
        ).toList();
      default:
        return [];
    }
  }

  // ========================================
  // TANLUX DATA
  // ========================================
  
  List<TanluxStore> _getTanluxStores() {
    return [
      TanluxStore(
        id: 'tanlux_001',
        name: 'Tanlux Downtown',
        address: '123 Main Street, Chennai',
        status: TanluxStoreStatus.open,
        devices: {
          TanluxDeviceType.dc: TanluxDeviceStatus.active,
          TanluxDeviceType.sm: TanluxDeviceStatus.active,
          TanluxDeviceType.pt: TanluxDeviceStatus.inactive,
          TanluxDeviceType.tv: TanluxDeviceStatus.active,
          TanluxDeviceType.sf: TanluxDeviceStatus.active,
          TanluxDeviceType.vm: TanluxDeviceStatus.disabled,
          TanluxDeviceType.rt: TanluxDeviceStatus.active,
          TanluxDeviceType.cam: TanluxDeviceStatus.active,
        },
        notificationCount: 3,
        allDeviceStatus: 'active',
      ),
      TanluxStore(
        id: 'tanlux_002',
        name: 'Tanlux Nungambakkam',
        address: '456 Second Street, Chennai',
        status: TanluxStoreStatus.open,
        devices: {
          TanluxDeviceType.dc: TanluxDeviceStatus.active,
          TanluxDeviceType.sm: TanluxDeviceStatus.inactive,
          TanluxDeviceType.pt: TanluxDeviceStatus.active,
          TanluxDeviceType.tv: TanluxDeviceStatus.active,
          TanluxDeviceType.sf: TanluxDeviceStatus.active,
          TanluxDeviceType.vm: TanluxDeviceStatus.active,
          TanluxDeviceType.rt: TanluxDeviceStatus.inactive,
          TanluxDeviceType.cam: TanluxDeviceStatus.active,
        },
        notificationCount: 1,
        allDeviceStatus: 'active',
      ),
      TanluxStore(
        id: 'tanlux_003',
        name: 'Tanlux T Nagar',
        address: '789 Third Avenue, Chennai',
        status: TanluxStoreStatus.preparation,
        devices: {
          TanluxDeviceType.dc: TanluxDeviceStatus.inactive,
          TanluxDeviceType.sm: TanluxDeviceStatus.inactive,
          TanluxDeviceType.pt: TanluxDeviceStatus.inactive,
          TanluxDeviceType.tv: TanluxDeviceStatus.active,
          TanluxDeviceType.sf: TanluxDeviceStatus.active,
          TanluxDeviceType.vm: TanluxDeviceStatus.disabled,
          TanluxDeviceType.rt: TanluxDeviceStatus.disabled,
          TanluxDeviceType.cam: TanluxDeviceStatus.active,
        },
        notificationCount: 0,
        allDeviceStatus: 'inactive',
      ),
      TanluxStore(
        id: 'tanlux_004',
        name: 'Tanlux Anna Nagar',
        address: '321 Fourth Road, Chennai',
        status: TanluxStoreStatus.closed,
        devices: {
          TanluxDeviceType.dc: TanluxDeviceStatus.inactive,
          TanluxDeviceType.sm: TanluxDeviceStatus.inactive,
          TanluxDeviceType.pt: TanluxDeviceStatus.inactive,
          TanluxDeviceType.tv: TanluxDeviceStatus.inactive,
          TanluxDeviceType.sf: TanluxDeviceStatus.inactive,
          TanluxDeviceType.vm: TanluxDeviceStatus.inactive,
          TanluxDeviceType.rt: TanluxDeviceStatus.inactive,
          TanluxDeviceType.cam: TanluxDeviceStatus.inactive,
        },
        notificationCount: 5,
        allDeviceStatus: 'inactive',
      ),
      TanluxStore(
        id: 'tanlux_005',
        name: 'Tanlux Velachery',
        address: '555 Fifth Street, Chennai',
        status: TanluxStoreStatus.open,
        devices: {
          TanluxDeviceType.dc: TanluxDeviceStatus.active,
          TanluxDeviceType.sm: TanluxDeviceStatus.active,
          TanluxDeviceType.pt: TanluxDeviceStatus.active,
          TanluxDeviceType.tv: TanluxDeviceStatus.active,
          TanluxDeviceType.sf: TanluxDeviceStatus.active,
          TanluxDeviceType.vm: TanluxDeviceStatus.active,
          TanluxDeviceType.rt: TanluxDeviceStatus.active,
          TanluxDeviceType.cam: TanluxDeviceStatus.active,
        },
        notificationCount: 0,
        allDeviceStatus: 'active',
      ),
    ];
  }

  // ========================================
  // STORETECH DATA
  // ========================================
  
  List<StoretechStore> _getStoretechStores() {
    return [
      StoretechStore(
        id: 'storetech_001',
        name: 'Storetech Central',
        address: '100 Tech Park, Bangalore',
        status: StoretechStoreStatus.open,
        devices: {
          StoretechDeviceType.dc: StoretechDeviceStatus.active,
          StoretechDeviceType.sm: StoretechDeviceStatus.active,
          StoretechDeviceType.pt: StoretechDeviceStatus.active,
          StoretechDeviceType.tv: StoretechDeviceStatus.active,
          StoretechDeviceType.sf: StoretechDeviceStatus.active,
          StoretechDeviceType.vm: StoretechDeviceStatus.active,
          StoretechDeviceType.rt: StoretechDeviceStatus.active,
          StoretechDeviceType.cam: StoretechDeviceStatus.active,
        },
        notificationCount: 2,
        allDeviceStatus: 'active',
      ),
      StoretechStore(
        id: 'storetech_002',
        name: 'Storetech Whitefield',
        address: '200 IT Corridor, Bangalore',
        status: StoretechStoreStatus.open,
        devices: {
          StoretechDeviceType.dc: StoretechDeviceStatus.active,
          StoretechDeviceType.sm: StoretechDeviceStatus.active,
          StoretechDeviceType.pt: StoretechDeviceStatus.inactive,
          StoretechDeviceType.tv: StoretechDeviceStatus.active,
          StoretechDeviceType.sf: StoretechDeviceStatus.inactive,
          StoretechDeviceType.vm: StoretechDeviceStatus.active,
          StoretechDeviceType.rt: StoretechDeviceStatus.active,
          StoretechDeviceType.cam: StoretechDeviceStatus.active,
        },
        notificationCount: 0,
        allDeviceStatus: 'active',
      ),
      StoretechStore(
        id: 'storetech_003',
        name: 'Storetech Koramangala',
        address: '300 Startup Hub, Bangalore',
        status: StoretechStoreStatus.inactive,
        devices: {
          StoretechDeviceType.dc: StoretechDeviceStatus.inactive,
          StoretechDeviceType.sm: StoretechDeviceStatus.inactive,
          StoretechDeviceType.pt: StoretechDeviceStatus.inactive,
          StoretechDeviceType.tv: StoretechDeviceStatus.inactive,
          StoretechDeviceType.sf: StoretechDeviceStatus.active,
          StoretechDeviceType.vm: StoretechDeviceStatus.disabled,
          StoretechDeviceType.rt: StoretechDeviceStatus.inactive,
          StoretechDeviceType.cam: StoretechDeviceStatus.active,
        },
        notificationCount: 7,
        allDeviceStatus: 'inactive',
      ),
      StoretechStore(
        id: 'storetech_004',
        name: 'Storetech Electronic City',
        address: '400 Export Zone, Bangalore',
        status: StoretechStoreStatus.open,
        devices: {
          StoretechDeviceType.dc: StoretechDeviceStatus.active,
          StoretechDeviceType.sm: StoretechDeviceStatus.active,
          StoretechDeviceType.pt: StoretechDeviceStatus.active,
          StoretechDeviceType.tv: StoretechDeviceStatus.active,
          StoretechDeviceType.sf: StoretechDeviceStatus.active,
          StoretechDeviceType.vm: StoretechDeviceStatus.active,
          StoretechDeviceType.rt: StoretechDeviceStatus.active,
          StoretechDeviceType.cam: StoretechDeviceStatus.active,
        },
        notificationCount: 1,
        allDeviceStatus: 'active',
      ),
      StoretechStore(
        id: 'storetech_005',
        name: 'Storetech Indiranagar',
        address: '500 Business District, Bangalore',
        status: StoretechStoreStatus.preparation,
        devices: {
          StoretechDeviceType.dc: StoretechDeviceStatus.active,
          StoretechDeviceType.sm: StoretechDeviceStatus.inactive,
          StoretechDeviceType.pt: StoretechDeviceStatus.active,
          StoretechDeviceType.tv: StoretechDeviceStatus.active,
          StoretechDeviceType.sf: StoretechDeviceStatus.active,
          StoretechDeviceType.vm: StoretechDeviceStatus.disabled,
          StoretechDeviceType.rt: StoretechDeviceStatus.inactive,
          StoretechDeviceType.cam: StoretechDeviceStatus.active,
        },
        notificationCount: 4,
        allDeviceStatus: 'active',
      ),
      StoretechStore(
        id: 'storetech_006',
        name: 'Storetech JP Nagar',
        address: '600 Residential Area, Bangalore',
        status: StoretechStoreStatus.closed,
        devices: {
          StoretechDeviceType.dc: StoretechDeviceStatus.inactive,
          StoretechDeviceType.sm: StoretechDeviceStatus.inactive,
          StoretechDeviceType.pt: StoretechDeviceStatus.inactive,
          StoretechDeviceType.tv: StoretechDeviceStatus.inactive,
          StoretechDeviceType.sf: StoretechDeviceStatus.inactive,
          StoretechDeviceType.vm: StoretechDeviceStatus.inactive,
          StoretechDeviceType.rt: StoretechDeviceStatus.inactive,
          StoretechDeviceType.cam: StoretechDeviceStatus.inactive,
        },
        notificationCount: 3,
        allDeviceStatus: 'inactive',
      ),
    ];
  }

  
  

 

  

  // Mock device restart
  Future<Map<String, dynamic>> restartDevice({
    required String storeId,
    required DeviceType deviceType,
    required String enteredPasscode,
  }) async {
    print('🎭 Mock restart: Store=$storeId, Device=$deviceType');

    if (enteredPasscode != "2814") {
      throw Exception('Invalid passcode. Please enter correct 4-digit code.');
    }

    await Future.delayed(const Duration(seconds: 2));

    return {
      'success': true,
      'message': 'Device restarted successfully (Mock)',
      'data': {'storeId': storeId, 'device': deviceType.toString()},
    };
  }

  void dispose() {
   
    _tanluxController.close();
    _storetechController.close();
  }
}