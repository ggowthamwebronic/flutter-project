// screens/store_restart_screen.dart - INTEGRATED WITH RESTART APIs
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/store_model.dart';
import '../utils/app_theme.dart';
import '../services/api_services.dart';

class StoreRestartScreen extends StatefulWidget {
  final Store store;

  const StoreRestartScreen({super.key, required this.store});

  @override
  State<StoreRestartScreen> createState() => _StoreRestartScreenState();
}

class _StoreRestartScreenState extends State<StoreRestartScreen> {
  final TextEditingController _passcodeController = TextEditingController();
  final ApiService _apiService = ApiService();

  @override
  void dispose() {
    _passcodeController.dispose();
    super.dispose();
  }

  void _showRestartDialog(DeviceType deviceType) {
    _passcodeController.clear();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.lock_outline, color: AppTheme.primaryRed, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Restart ${deviceType.name.toUpperCase()}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter 4-digit passcode to restart ${deviceType.name.toUpperCase()} device',
              style: TextStyle(color: Colors.grey[700], fontSize: 14),
            ),

            const SizedBox(height: 12),
            TextField(
              controller: _passcodeController,
              keyboardType: TextInputType.number,
              maxLength: 4,
              obscureText: true,
              textAlign: TextAlign.center,
              autofocus: true,
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                letterSpacing: 16,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(4),
              ],
              decoration: InputDecoration(
                counterText: '',
                hintText: '....',
                hintStyle: TextStyle(
                  color: Colors.grey[300],
                  fontSize: 32,
                  letterSpacing: 16,
                ),
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppTheme.primaryRed, width: 2),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 20,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text(
              'Cancel',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              if (_passcodeController.text.length == 4) {
                Navigator.pop(context);
                _handleRestart(deviceType, _passcodeController.text);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Row(
                      children: [
                        Icon(Icons.error_outline, color: Colors.white),
                        SizedBox(width: 12),
                        Text('Please enter 4-digit passcode'),
                      ],
                    ),
                    backgroundColor: Colors.red,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryRed,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              elevation: 2,
            ),
            child: const Text(
              'Restart',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleRestart(DeviceType deviceType, String passcode) async {
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 50,
                height: 50,
                child: CircularProgressIndicator(strokeWidth: 4),
              ),
              const SizedBox(height: 24),
              Text(
                'Restarting ${deviceType.name.toUpperCase()}...',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Please wait',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ),
    );

    try {
      print(' Calling restart API for ${deviceType.name}');
      print(' Passcode entered: $passcode');
      print(' Device Type: ${deviceType.name}');
      print(' Store ID: ${widget.store.id}');

      // Call API with passcode validation
      final result = await _apiService.restartDevice(
        storeId: widget.store.id,
        deviceType: deviceType,
        enteredPasscode: passcode, // This will be validated against 2814
      );

      if (mounted) {
        Navigator.pop(context); // Close loading dialog

        if (result['success'] == true) {
          print(' Device restart successful');
          _showSuccessDialog(deviceType);
        } else {
          final errorMessage = result['message'] ?? 'Failed to restart device';
          print(' Device restart failed: $errorMessage');
          _showFailureDialog(deviceType, errorMessage);
        }
      }
    } catch (e) {
      print(' Error restarting device: $e');

      if (mounted) {
        Navigator.pop(context); // Close loading dialog

        String errorMessage = e.toString();

        // More user-friendly error messages
        if (errorMessage.contains('Invalid passcode')) {
          errorMessage = 'Incorrect passcode.';
        } else if (errorMessage.contains('401')) {
          errorMessage = 'Session expired. Please login again.';
        } else if (errorMessage.contains('Network is unreachable')) {
          errorMessage = 'No internet connection. Please check your network.';
        }

        _showFailureDialog(deviceType, errorMessage);
      }
    }
  }

  void _showSuccessDialog(DeviceType deviceType) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_circle,
                color: Colors.green.shade600,
                size: 60,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Success!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '${deviceType.name.toUpperCase()} device restarted successfully',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey[700]),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text(
                'OK',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showFailureDialog(DeviceType deviceType, String errorMessage) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.error, color: Colors.red.shade600, size: 60),
            ),
            const SizedBox(height: 24),
            const Text(
              'Failed!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Failed to restart ${deviceType.name.toUpperCase()}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              errorMessage,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
          ],
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _showRestartDialog(deviceType);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryRed,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text(
                    'Retry',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final restartableDevices = [
      DeviceType.sm,
      DeviceType.dc,
      DeviceType.tv,
      DeviceType.sf,
    ];

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.store.name,
              style: TextStyle(
                color: Colors.black,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),

            Text(
              widget.store.address,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStoreInfo(),
            const SizedBox(height: 24),
            _buildDevicesStatus(restartableDevices),
            const SizedBox(height: 24),
            _buildRestartSection(restartableDevices),
          ],
        ),
      ),
    );
  }

  Widget _buildStoreInfo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primaryRed, AppTheme.primaryRed.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryRed.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.store, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Store Information',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildInfoChip(
                'Status',
                widget.store.status.name.toUpperCase(),
                _getStatusColor(widget.store.status),
              ),
              const SizedBox(width: 12),
              _buildInfoChip(
                'Active',
                '${widget.store.activeDevicesCount}',
                Colors.green,
              ),
              const SizedBox(width: 12),
              _buildInfoChip(
                'Inactive',
                '${widget.store.inactiveDevicesCount}',
                Colors.orange,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey[600],
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(StoreStatus status) {
    switch (status) {
      case StoreStatus.open:
        return Colors.green;
      case StoreStatus.preparation:
        return Colors.orange;
      case StoreStatus.closed:
        return Colors.red;
      case StoreStatus.active:
      case StoreStatus.inactive:
        throw UnimplementedError();
    }
  }

  Widget _buildDevicesStatus(List<DeviceType> devices) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.devices, color: AppTheme.primaryRed),
              const SizedBox(width: 8),
              const Text(
                'Devices Status',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...devices.map((type) {
            final status = widget.store.devices[type] ?? DeviceStatus.disabled;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildDeviceStatusRow(type, status),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildDeviceStatusRow(DeviceType type, DeviceStatus status) {
    Color statusColor;
    String statusText;
    IconData statusIcon;

    if (status == DeviceStatus.active) {
      statusColor = Colors.green;
      statusText = 'Active';
      statusIcon = Icons.check_circle;
    } else if (status == DeviceStatus.inactive) {
      statusColor = Colors.red;
      statusText = 'Inactive';
      statusIcon = Icons.cancel;
    } else {
      statusColor = Colors.grey;
      statusText = 'Disabled';
      statusIcon = Icons.block;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor.withOpacity(0.2), width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(_getDeviceIcon(type), color: statusColor, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  type.name.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  statusText,
                  style: TextStyle(
                    fontSize: 13,
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Icon(statusIcon, color: statusColor, size: 24),
        ],
      ),
    );
  }

  Widget _buildRestartSection(List<DeviceType> devices) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Responsive grid settings
        int crossAxisCount;
        double childAspectRatio;

        final width = constraints.maxWidth;
        if (width > 900) {
          crossAxisCount = 4;
          childAspectRatio = 1.5;
        } else if (width > 600) {
          crossAxisCount = 3;
          childAspectRatio = 1.15;
        } else if (width > 400) {
          crossAxisCount = 2;
          childAspectRatio = 1.2;
        } else {
          crossAxisCount = 2;
          childAspectRatio = 1.0;
        }

        return Container(
          padding: const EdgeInsets.all(25),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.restart_alt, color: AppTheme.primaryRed),
                  const SizedBox(width: 8),
                  const Text(
                    'Restart Devices',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Click on a device to restart it',
                style: TextStyle(fontSize: 13, color: Colors.grey[600]),
              ),
              const SizedBox(height: 16),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: crossAxisCount,
                mainAxisSpacing: 35,
                crossAxisSpacing: 35,
                childAspectRatio: childAspectRatio,
                children: devices.map((type) {
                  final status =
                      widget.store.devices[type] ?? DeviceStatus.disabled;
                  final isDisabled = status == DeviceStatus.disabled;

                  return _buildRestartButton(type, isDisabled);
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }

  // Future<void> _openZohoPage() async {
  //   final String zohoUrl =
  //       // 'https://assist.zoho.in/org/60030713313/app/home';
  //       'https://assist.zoho.in/org/60030713313/app/unattended/devices?search={$Store(name: name)}';

  //   final Uri uri = Uri.parse(zohoUrl);

  //   if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
  //     ScaffoldMessenger.of(
  //       context,
  //     ).showSnackBar(const SnackBar(content: Text('Could not open Zoho page')));
  //   }
  // }

  Future<void> _openZohoPage() async {
  String storeName = widget.store.name.trim();
    storeName = storeName.substring(6).trim();
  
  //  Take first 4 letters (safe check)
  String searchKey =
      storeName.length >= 4 ? storeName.substring(0, 4) : storeName;

  //  URL encode the search text
  final encodedSearch = Uri.encodeComponent(searchKey);

  // Zoho unattended devices search URL
  final String zohoUrl =
      'https://assist.zoho.in/org/60030713313/app/unattended/devices?search=$encodedSearch';

  final Uri uri = Uri.parse(zohoUrl);

  if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not open Zoho page')),
    );
  }
}

Future<void> _paxurl() async {

  final String paxurl = 'https://auth.whatspos.com/passport/login?client_id=admin&market=lds';

  final Uri uri =Uri.parse(paxurl);

  if(!await launchUrl(uri,mode: LaunchMode.externalApplication)){
    ScaffoldMessenger.of(
      // ignore: use_build_context_synchronously
      context,
    ).showSnackBar(const SnackBar(content: Text('Could not open pax page')));
  }
    
  }

 
  Widget _buildRestartButton(DeviceType type, bool isDisabled) {
    final status = widget.store.devices[type] ?? DeviceStatus.disabled;

    Color statusColor;
    if (status == DeviceStatus.active) {
      statusColor = Colors.green;
    } else if (status == DeviceStatus.inactive) {
      statusColor = Colors.red;
    } else {
      statusColor = Colors.grey;
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showRestartDialog(type),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
          decoration: BoxDecoration(
            gradient: isDisabled
                ? null
                : LinearGradient(
                    colors: [statusColor, statusColor.withOpacity(0.8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
            color: isDisabled ? Colors.grey[300] : null,
            borderRadius: BorderRadius.circular(12),
            boxShadow: isDisabled
                ? null
                : [
                    BoxShadow(
                      color: statusColor.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _getDeviceIcon(type),
                size: 28,
                color: isDisabled ? Colors.grey[500] : Colors.white,
              ),
              const SizedBox(height: 6),
              Text(
                type.name.toUpperCase(),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: isDisabled ? Colors.grey[600] : Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: isDisabled ? Colors.grey[400] : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Restart',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              if (type == DeviceType.dc) ...[
  const SizedBox(height: 4),
  GestureDetector(
    onTap: isDisabled ? null : _openZohoPage,
    child: Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: isDisabled ? Colors.grey[400] : Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Text(
        'Zoho Page',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      ),
    ),
  ),
]

 else if (type == DeviceType.sm) ...[
  const SizedBox(height: 4),
  GestureDetector(
    onTap: isDisabled ? null : _paxurl,
    child: Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: isDisabled ? Colors.grey[400] : Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Text(
        'Pax Page',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      ),
    ),
  ),
]

            ],
          ),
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
}
