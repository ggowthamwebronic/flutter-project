// services/api_service.dart - UPDATED: Load notifications on-demand per shop

import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/store_model.dart';
import 'auth_service.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();
 
final Map<String, List<StoreNotification>> _storeNotificationsCache = {};
final Map<String, int> _storeNotificationCounts = {};
  final AuthService _authService = AuthService();
  static const String _baseUrl = "https://tawapi.obemannadbutik.se/v1"; // Your base URL
  static const String _environment = "demo";
  // ignore: constant_identifier_names
  static const String LOCAL_PASSCODE = "2814";
  Timer? _pollingTimer;
  final _storesController = StreamController<List<Store>>.broadcast();
  List<Store> _cachedStores = [];

  Stream<List<Store>> get storesStream => _storesController.stream;

  Future<http.Response> _makeAuthenticatedRequest({
    required String endpoint,
    required String method,
    Map<String, dynamic>? body,
    Map<String, String>? additionalHeaders,
  }) async {
    String? token = _authService.accessToken;
    
    if (token == null) {
      throw Exception('No access token available');
    }

    final headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'env': _environment,
      'Authorization': 'Bearer $token',
      ...?additionalHeaders,
    };

    http.Response response;
    final url = Uri.parse('$_baseUrl$endpoint');

    try {
      if (method == 'GET') {
        response = await http.get(url, headers: headers);
      } else if (method == 'POST') {
        response = await http.post(
          url,
          headers: headers,
          body: body != null ? json.encode(body) : null,
        );
      } else {
        throw Exception('Unsupported HTTP method: $method');
      }

      if (response.statusCode == 401) {
        print('🔄 Token expired, refreshing...');
        final refreshSuccess = await _authService.refreshAccessToken();
        
        if (!refreshSuccess) {
          throw Exception('Failed to refresh token');
        }

        token = _authService.accessToken;
        headers['Authorization'] = 'Bearer $token';

        if (method == 'GET') {
          response = await http.get(url, headers: headers);
        } else if (method == 'POST') {
          response = await http.post(
            url,
            headers: headers,
            body: body != null ? json.encode(body) : null,
          );
        }
        print('✅ Request successful after token refresh');
      }

      return response;
    } catch (e) {
      print('❌ API request error: $e');
      rethrow;
    }
  }

  // Start real-time polling every 10 seconds
  void startRealTimeUpdates() {
    print(' Starting real-time device status updates (10s interval)');
    
    // Initial fetch
    _fetchDeviceStatus();
  
    // Poll every 10 seconds
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      _fetchDeviceStatus();
    });
  }

  // Stop polling
  void stopRealTimeUpdates() {
    print('⏸ Stopping real-time updates');
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  // Fetch device status from API
  Future<void> _fetchDeviceStatus() async {
    try {
      print(' Fetching device status...');
      
      final response = await _makeAuthenticatedRequest(
        endpoint: '/app/dev/getDeviceStatus',
        method: 'GET',
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        
        // Handle different response structures
        List<dynamic> storesData = [];
        
        if (responseData is List) {
          storesData = responseData;
        } else if (responseData is Map && responseData.containsKey('data')) {
          final dataField = responseData['data'];
          if (dataField is List) {
            storesData = dataField;
          } else if (dataField is Map) {
            storesData = [dataField];
          }
        } else if (responseData is Map) {
          storesData = [responseData];
        }

        print(' Fetched ${storesData.length} stores');
        
        // Parse stores (WITHOUT notification count - will load on-demand)
        final stores = storesData.map((storeJson) => _parseStore(storeJson)).toList();
        
        // Update cache and emit
        _cachedStores = stores;
        _storesController.add(stores);
        
        print(' Emitted ${stores.length} stores to stream');
      } else {
        print(' Failed to fetch device status: ${response.statusCode}');
      }
    } catch (e) {
      print(' Error fetching device status: $e');
      // Keep existing cached data if available
      if (_cachedStores.isNotEmpty) {
        _storesController.add(_cachedStores);
      }
    }
  }

  // Parse store from device status response
  Store _parseStore(Map<String, dynamic> json) {
    final storeId = json['id']?.toString() ?? '';
    final storeName = json['name']?.toString().trim() ?? 'Unknown Store';
    final storeAddress = json['address']?.toString().trim() ?? '';
    final storeStatus = _parseStoreStatus(json['status']);
    final allDeviceStatus = json['allDeviceStatus']?.toString();

    // Parse device statuses
    final devices = _parseDeviceStatus(json);

    return Store(
      id: storeId,
      name: storeName,
      address: storeAddress,
      status: storeStatus,
      devices: devices,
      notificationCount: 0, // Default 0, will be loaded on-demand
      allDeviceStatus: allDeviceStatus,
    );
  }

  Map<DeviceType, DeviceStatus> _parseDeviceStatus(Map<String, dynamic> data) {
    DeviceStatus parseStatus(dynamic value) {
      if (value == null) return DeviceStatus.disabled;
      final s = value.toString().toLowerCase();

      if (['active', 'on', 'connected', '1', 'true', 'yes', 'running'].contains(s)) {
        return DeviceStatus.active;
      } 
      if (['inactive', 'off', 'disconnected', '0', 'false', 'no', 'stopped'].contains(s)) {
        return DeviceStatus.inactive;
      }
      return DeviceStatus.disabled;
    }

    final deviceStatuses = <DeviceType, DeviceStatus>{
      DeviceType.dc: parseStatus(
        data['dcStatus'] ?? data['dc'] ?? data['dcstatus'] ?? data['DC']
      ),
      DeviceType.sm: parseStatus(
        data['smStatus'] ?? data['sm'] ?? data['smstatus'] ?? data['SM']
      ),
      DeviceType.pt: parseStatus(
        data['bsStatus'] ?? data['bs'] ?? data['bsstatus'] ?? 
        data['ptStatus'] ?? data['pt'] ?? data['ptstatus']
      ),
      DeviceType.tv: parseStatus(
        data['tvStatus'] ?? data['tv'] ?? data['tvstatus'] ?? data['TV']
      ),
      DeviceType.sf: parseStatus(
        data['sfstatus'] ?? data['sfStatus'] ?? data['sf'] ?? data['SF']
      ),
      DeviceType.vm: parseStatus(
        data['vmStatus'] ?? data['vm'] ?? data['vmstatus'] ?? data['VM']
      ),
      DeviceType.rt: parseStatus(
        data['rtStatus'] ?? data['rt'] ?? data['rtstatus'] ?? data['RT']
      ),
      DeviceType.cam: parseStatus(
        data['camStatus'] ?? data['cam'] ?? data['camstatus'] ?? data['CAM']
      ),
    };

    final hasValidStatuses = deviceStatuses.values.any(
      (status) => status != DeviceStatus.disabled
    );
    
    if (hasValidStatuses) {
      return deviceStatuses;
    }

    // Fallback to allDeviceStatus if no individual statuses
    final allStatus = data['allDeviceStatus']?.toString();
    if (allStatus != null && allStatus.isNotEmpty) {
      final fallbackStatus = parseStatus(allStatus);
      
      return {
        DeviceType.dc: fallbackStatus,
        DeviceType.sm: fallbackStatus,
        DeviceType.pt: fallbackStatus,
        DeviceType.tv: fallbackStatus,
        DeviceType.sf: fallbackStatus,
        DeviceType.vm: fallbackStatus,
        DeviceType.rt: fallbackStatus,
        DeviceType.cam: fallbackStatus,
      };
    }

    return deviceStatuses;
  }

  StoreStatus _parseStoreStatus(dynamic status) {
    if (status == null) return StoreStatus.closed;
    switch (status.toString().toLowerCase()) {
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

  Future<List<StoreNotification>> fetchStoreNotifications(String storeId) async {
  try {
    // Check cache first
    if (_storeNotificationsCache.containsKey(storeId)) {
      return _storeNotificationsCache[storeId]!;
    }
    
    print(' Loading ALL notifications for store: $storeId');
    
    List<StoreNotification> allNotifications = [];
    String? nextCursor;
    int pageCount = 0;

    do {
      pageCount++;
      print(' Fetching page $pageCount for store $storeId');
      
      // Build endpoint with cursor if available
      String endpoint = '/app/notification?shop_id=$storeId';
      if (nextCursor != null && nextCursor.isNotEmpty) {
        endpoint += '&next=$nextCursor';
      }

      final response = await _makeAuthenticatedRequest(
        endpoint: endpoint,
        method: 'GET',
      );

      if (response.statusCode != 200) {
        print(' Notification API failed: ${response.statusCode}');
        break;
      }

      final decoded = json.decode(response.body);
      
      List<dynamic> data = [];
      
      if (decoded is Map && decoded['data'] is List) {
        data = decoded['data'];
        nextCursor = decoded['next']?.toString();
      } else if (decoded is Map && decoded['data'] == null) {
        data = [];
        nextCursor = null;
      } else if (decoded is List) {
        data = decoded;
        nextCursor = null;
      }

      final pageNotifications = data
          .map((json) => StoreNotification.fromJson(json))
          .toList();

      allNotifications.addAll(pageNotifications);
      
      if (nextCursor == null || nextCursor.isEmpty) {
        break;
      }
      
      await Future.delayed(const Duration(milliseconds: 100));
      
    } while (nextCursor != null && nextCursor.isNotEmpty);

    print(' FINAL: Store $storeId has ${allNotifications.length} total notifications');
    
    // Cache the notifications and update count
    _storeNotificationsCache[storeId] = allNotifications;
    _storeNotificationCounts[storeId] = allNotifications.length;
    
    // Update the cached store's notification count
    _updateStoreNotificationCount(storeId, allNotifications.length);
    
    return allNotifications;
  } catch (e, stack) {
    print(' Error fetching store notifications: $e');
    print(stack);
    return [];
  }
}


void _updateStoreNotificationCount(String storeId, int count) {
  final index = _cachedStores.indexWhere((store) => store.id == storeId);
  if (index != -1) {
    final updatedStore = _cachedStores[index].copyWith(notificationCount: count);
    _cachedStores[index] = updatedStore;
    
    // Only add to stream if there are active listeners
    if (_storesController.hasListener && !_storesController.isClosed) {
      _storesController.add(List<Store>.from(_cachedStores));
    }
  }
}

// Add a method to get notification count for a store
int getNotificationCountForStore(String storeId) {
  return _storeNotificationCounts[storeId] ?? 0;
}
  // Get current cached stores
  List<Store> get cachedStores => _cachedStores;

  Future<Map<String, dynamic>> restartDevice({
  required String storeId,
  required DeviceType deviceType,
  required String enteredPasscode,
}) async {
  try {
    print(' Validating passcode: Entered=$enteredPasscode');
    
    // Local passcode validation
    if (enteredPasscode != LOCAL_PASSCODE) {
      throw Exception('Invalid passcode. Please enter correct 4-digit code.');
    }

    print(' Passcode validated successfully');

    // Pick device-specific API endpoint
    String endpoint;
    switch (deviceType) {
      case DeviceType.dc:
        endpoint = '/app/device/restartDeviceDC';
        break;
      case DeviceType.sm:
        endpoint = '/app/device/restartDeviceSM';
        break;
      case DeviceType.tv:
        endpoint = '/app/device/restartDeviceTV';
        break;
      case DeviceType.sf:
        endpoint = '/app/device/restartDeviceFridge';
        break;
      default:
        endpoint = '/app/device/restartDevice';
    }

    // CRITICAL: Match iOS format - Add shopId as query parameter
    final String fullEndpoint = '$endpoint?shopId=$storeId';
    
    print(' Restarting device: $fullEndpoint');
    print(' Store ID: $storeId (as query param)');
    print(' Passcode NOT sent to API (validated locally)');

    // CRITICAL: iOS sends parameters: [:] (empty array)
    // So we should send EMPTY body
    final response = await _makeAuthenticatedRequest(
      endpoint: fullEndpoint,  // Use the full URL with query param
      method: 'POST',
      body: {},  // EMPTY - like iOS parameters: [:]
    );

    print(' Restart API Response: ${response.statusCode}');
    print(' Response Body: ${response.body}');

    // Decode response
    final raw = response.body.isNotEmpty ? json.decode(response.body) : {};

    // STOP POLLING immediately after API call
    print(' Stopping all real-time polling after restart call');
    stopRealTimeUpdates();

    // Handle status 200
    if (response.statusCode == 200) {
      // Check if response indicates success
      if (raw is Map) {
        // Try different success indicators
        if (raw['status'] == true || 
            raw['success'] == true ||
            raw['message']?.toString().toLowerCase().contains('success') == true) {
          return {
            'success': true,
            'message': raw['message'] ?? 'Device restarted successfully',
            'data': raw,
          };
        } else if (raw['status'] == false) {
          // Server explicitly says false
          final errMsg = raw['message'] ?? 
                        raw['error'] ?? 
                        raw['description'] ??
                        'Device restart failed on server';
          
          throw Exception(errMsg);
        }
      }
      
      // If we get 200 but no clear status, assume success (like iOS)
      return {
        'success': true,
        'message': 'Device restart command sent',
        'data': raw,
      };
    } else {
      // Non-200 status code
      final errMsg = raw['message'] ?? 
                    raw['error'] ?? 
                    'HTTP Error ${response.statusCode}';
      throw Exception(errMsg);
    }

  } catch (e, stack) {
    print(' Error restarting device: $e');
    print(stack);

    // Stop polling even on exception
    print(' Stopping real-time polling due to error');
    stopRealTimeUpdates();

    rethrow; // Let UI handle the exception
  }
}

  // Clean up
  void dispose() {
    stopRealTimeUpdates();
    _storesController.close();
  }

  Future<List<StoreNotification>> loadAllNotifications() async {
    return [];
  }

  List<StoreNotification> getNotificationsForStore(String id) {
    return [];
  }

  List<StoreNotification> getAllNotifications() {
    return[];
  }
}