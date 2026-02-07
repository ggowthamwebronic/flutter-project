// screens/home_screen.dart - FIXED NOTIFICATIONS
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:supportapp/screens/login_screen.dart';
import 'package:supportapp/services/api_services.dart';
import 'package:supportapp/services/auth_service.dart';
import 'package:supportapp/services/tanlux_service.dart';
import 'package:supportapp/widgets/stats_header.dart';
import 'package:supportapp/widgets/store_list_item.dart';
import 'package:supportapp/widgets/floating_chat_widget.dart';
import 'package:supportapp/widgets/store_quick_view_item.dart';
import '../models/store_model.dart';
import '../utils/app_theme.dart';
import '../widgets/store_card.dart';
import 'notifications_screen.dart';

enum ViewMode { grid, list, quick }

enum FilterMode { all, open, openActive, openInactive, preparation, closed }

enum DeviceFilterMode { all, active, inactive }

enum SortMode { aToZ, zToA }
/// store type

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ApiService _apiService = ApiService();
  final AuthService _authService = AuthService();
  final MockCompanyService _mockCompanyService = MockCompanyService();
  final List<Store> _stores = [];
  final List<Store> _getTanluxStores = [];
  final List<Store> _getStoretechStores =[];
  List<Store> _filteredStores = [];
  ViewMode _viewMode = ViewMode.grid;
  FilterMode _filterMode = FilterMode.all;
  DeviceFilterMode _deviceFilterMode = DeviceFilterMode.all;
  SortMode _sortMode = SortMode.aToZ;
  bool _isLoading = true;
  String _searchQuery = '';
  bool _isOnline = true;
  late Animation<double> _rotationAnimation;
  late AnimationController _refreshController;
  StreamSubscription<List<Store>>? _storesSubscription;
  StoreType _currrentstoretype = StoreType.sju;
  /// storetech, tanlux
  StreamSubscription<List<Store>>? _tanluxSubscription;
  StreamSubscription<List<Store>>? _storetechSubscription;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
    int _currentStoreIndex = 0;
    //// storetypes
    final List<Map<String, dynamic>>_storestypes =[

     {'type': StoreType.sju, 'name': '24sju'},
    {'type': StoreType.tanlux, 'name': 'Tanlux'},
    {'type': StoreType.storetech, 'name': 'Storetech'} 
    ];
  @override
  void initState() {
    super.initState();
    _refreshController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );

    _rotationAnimation = CurvedAnimation(
      parent: _refreshController,
      curve: Curves.linear, // smooth continuous rotation
    );
    _checkConnectivity();
    _loadInitialData();
    _setupStoreListener();
    ///tanlux, storetech api setup
    
  }

  @override
  void dispose() {
    _refreshController.dispose();
    _storesSubscription?.cancel();
    _connectivitySubscription?.cancel();
    _apiService.stopRealTimeUpdates();
    _storetechSubscription?.cancel();
    _tanluxSubscription?.cancel();

    super.dispose();
  }

  void _checkConnectivity() {
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((
      results,
    ) {
      final isConnected =
          results.isNotEmpty && results.first != ConnectivityResult.none;

      if (_isOnline != isConnected) {
        setState(() => _isOnline = isConnected);

        if (!isConnected) {
          _showNoInternetDialog();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Row(
                children: [
                  Icon(Icons.wifi, color: Colors.white),
                  SizedBox(width: 12),
                  Text('Internet connection restored'),
                ],
              ),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
          // _apiService.startRealTimeUpdates();
          _startStoreupdates();
          
        }
      }
    });
  }

  void _showNoInternetDialog() {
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
              Icon(Icons.wifi_off, size: 64, color: Colors.red.shade400),
              const SizedBox(height: 16),
              const Text(
                'No Internet Connection',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Please check your internet connection',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[600]),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                final results = await Connectivity().checkConnectivity();
                final isConnected =
                    results.isNotEmpty &&
                    results.first != ConnectivityResult.none;

                if (isConnected && mounted) {
                  Navigator.pop(context);
                  // _apiService.startRealTimeUpdates();
                  _startStoreupdates();
                }
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

 
  Future<void> _loadInitialData() async {
    setState(() => _isLoading = true);

    // // FIXED: Await notification loading
    // await _apiService.loadAllNotifications();
    // print(" Notifications loaded: ${_apiService.totalNotificationCount}");

    // Start store updates
    // _startRealTimeUpdates();
    _startStoreupdates();
  }

      void _setupStoreListener(){
        // listen 24sju store
        _storesSubscription =_apiService.storesStream.listen(
          (stores){
            if(!mounted)return;
            setState(() {
              
              _stores.clear();
              _stores.addAll(stores);
              if(_currrentstoretype == StoreType.sju){
                _isLoading =false;
                _applyFilter();
              }
            });

            _refreshNotificationCounts();

          },
          onError: (error){
            if(mounted){
              setState(() =>_isLoading = false);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('error loading 24SJU stores: $error'),
                backgroundColor: Colors.red,)
              );
            }
          }
        );
         // Listen for Tanlux stores
    _tanluxSubscription = _mockCompanyService.tanluxStream.listen(
      (stores) {
        if (!mounted) return;

        setState(() {
          _getTanluxStores.clear();
          _getTanluxStores.addAll(stores);
          if (_currrentstoretype == StoreType.tanlux) {
            _isLoading = false;
            _applyFilter();
          }
        });
      },
      onError: (error) {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error loading Tanlux stores: $error'),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
    );

    // Listen for Storetech stores
    _storetechSubscription = _mockCompanyService.storetechStream.listen(
      (stores) {
        if (!mounted) return;

        setState(() {
          _getStoretechStores.clear();
          _getStoretechStores.addAll(stores);
          if (_currrentstoretype == StoreType.storetech) {
            _isLoading = false;
            _applyFilter();
          }
        });
      },
      onError: (error) {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error loading Storetech stores: $error'),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
    );
  }
   void _startStoreupdates() {
    switch (_currrentstoretype) {
      case StoreType.sju:
      _apiService.startRealTimeUpdates();
        break;
      case StoreType.tanlux:
        _mockCompanyService.startTanluxUpdates();
        break;
      case StoreType.storetech:
       _mockCompanyService.startStoretechUpdates();
       break;
    }
  }

  List<Store>_getCurrentStoretypes(){
   switch (_currrentstoretype){
    case StoreType.sju:
    return _stores;
    case StoreType.storetech:
    return _getStoretechStores;
    case StoreType.tanlux:
    return _getTanluxStores;
   }

  }

  void _switchStores(StoreType store){
    setState(() {
      _currrentstoretype = store;
      _isLoading = true;
      _filterMode = FilterMode.all;
      _deviceFilterMode = DeviceFilterMode.all;
      _searchQuery = '';
      _startStoreupdates();
    });
  }
  void _applyFilter() {
    List<Store> tempStores;
    final currentStores = _getCurrentStoretypes();
    // Step 1: Filter based on main filter mode
    switch (_filterMode) {
      case FilterMode.all:
        tempStores = currentStores;
        break;
      case FilterMode.open:
        tempStores = currentStores
            .where((s) => s.status == StoreStatus.open)
            .toList();
        break;
      case FilterMode.openActive:
        tempStores = currentStores
            .where(
              (s) => s.status == StoreStatus.open && _hasMainDevicesActive(s),
            )
            .toList();
        break;
      case FilterMode.openInactive:
        tempStores = currentStores
            .where(
              (s) => s.status == StoreStatus.open && _hasMainDevicesInactive(s),
            )
            .toList();
        break;
      case FilterMode.preparation:
        tempStores = currentStores
            .where((s) => s.status == StoreStatus.preparation)
            .toList();
        break;
      case FilterMode.closed:
        tempStores = currentStores
            .where((s) => s.status == StoreStatus.closed)
            .toList();
        break;
    }

    // Step 2: Apply device filter only for preparation/closed/all (openActive/openInactive already filtered)
    if (_filterMode == FilterMode.all ||
        _filterMode == FilterMode.preparation ||
        _filterMode == FilterMode.closed ||
        _filterMode == FilterMode.open) {
      switch (_deviceFilterMode) {
        case DeviceFilterMode.all:
          _filteredStores = tempStores;
          break;
        case DeviceFilterMode.active:
          _filteredStores = tempStores
              .where((s) => _hasMainDevicesActive(s))
              .toList();
          break;
        case DeviceFilterMode.inactive:
          _filteredStores = tempStores
              .where((s) => _hasMainDevicesInactive(s))
              .toList();
          break;
      }
    } else {
      _filteredStores = tempStores; // openActive/openInactive already correct
    }

    // Step 3: Apply search filter
    if (_searchQuery.isNotEmpty) {
      _filteredStores = _filteredStores
          .where(
            (s) =>
                s.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                s.address.toLowerCase().contains(_searchQuery.toLowerCase()),
          )
          .toList();
    }

    // Step 4: Sort
    _applySort();
  }

  bool _hasMainDevicesActive(Store store) {
    if (store.allDeviceStatus != null) {
      return store.allDeviceStatus!.toLowerCase() == 'active';
    }
    return (store.devices[DeviceType.dc] == DeviceStatus.active) ||
        (store.devices[DeviceType.sm] == DeviceStatus.active) ||
        (store.devices[DeviceType.tv] == DeviceStatus.active);
  }

  bool _hasMainDevicesInactive(Store store) {
    if (store.allDeviceStatus != null) {
      return store.allDeviceStatus!.toLowerCase() == 'inactive';
    }
    return (store.devices[DeviceType.dc] == DeviceStatus.inactive) ||
        (store.devices[DeviceType.sm] == DeviceStatus.inactive) ||
        (store.devices[DeviceType.tv] == DeviceStatus.inactive);
  }

  void _applySort() {
    if (_sortMode == SortMode.aToZ) {
      _filteredStores.sort((a, b) => a.name.compareTo(b.name));
    } else {
      _filteredStores.sort((a, b) => b.name.compareTo(a.name));
    }
  }

  void _changeFilter(FilterMode mode) {
    setState(() {
      _filterMode = mode;
      _deviceFilterMode = DeviceFilterMode.all;
      _applyFilter();
    });
    Navigator.pop(context);
  }

  void _toggleSort() {
    setState(() {
      _sortMode = _sortMode == SortMode.aToZ ? SortMode.zToA : SortMode.aToZ;
      _applySort();
    });
  }

  // Dynamic stats based on filtered stores
  String get _totalCardLabel {
    switch (_filterMode) {
      case FilterMode.all:
        print("select filter mode select all ${FilterMode.all}");
        return 'All Stores';
      case FilterMode.open:
      case FilterMode.openActive:
      case FilterMode.openInactive:
        return 'Open Stores';
      case FilterMode.preparation:
        return 'Preparation';
      case FilterMode.closed:
        return 'Closed Stores';
    }
  }

  String _getFilterTitle() {

   
    switch (_filterMode) {
      case FilterMode.all:
        if (_deviceFilterMode == DeviceFilterMode.active) {
          return 'All Stores - Active Devices';
        }
        if (_deviceFilterMode == DeviceFilterMode.inactive) {
          return 'All Stores - Inactive Devices';
        }
        return 'All Stores';
      case FilterMode.open:
        if (_deviceFilterMode == DeviceFilterMode.active) {
          return 'Open Stores - Active Devices';
        }
        if (_deviceFilterMode == DeviceFilterMode.inactive) {
          return 'Open Stores - Inactive Devices';
        }
        return 'Open Stores';
      case FilterMode.openActive:
        return 'Open Stores - Active Devices';
      case FilterMode.openInactive:
        return 'Open Stores - Inactive Devices';
      case FilterMode.preparation:
        if (_deviceFilterMode == DeviceFilterMode.active) {
          return 'Preparation Stores - Active Devices';
        }
        if (_deviceFilterMode == DeviceFilterMode.inactive) {
          return 'Preparation Stores - Inactive Devices';
        }
        return 'Preparation Stores';
      case FilterMode.closed:
        if (_deviceFilterMode == DeviceFilterMode.active) {
          return 'Closed Stores - Active Devices';
        }
        if (_deviceFilterMode == DeviceFilterMode.inactive) {
          return 'Closed Stores - Inactive Devices';
        }
        return 'Closed Stores';
    }
  }

  // Add these helper methods to calculate correct counts:
  int _getActiveCountForFilter() {
    final currentStores = _getCurrentStoretypes();
    switch (_filterMode) {
      case FilterMode.all:
        return currentStores.where((store) => _hasMainDevicesActive(store)).length;
      case FilterMode.open:
        return currentStores
            .where(
              (store) =>
                  store.status == StoreStatus.open &&
                  _hasMainDevicesActive(store),
            )
            .length;
      case FilterMode.openActive:
        return currentStores
            .where(
              (store) =>
                  store.status == StoreStatus.open &&
                  _hasMainDevicesActive(store),
            )
            .length;
      case FilterMode.openInactive:
        return currentStores
            .where(
              (store) =>
                  store.status == StoreStatus.open &&
                  _hasMainDevicesActive(store),
            )
            .length;
      case FilterMode.preparation:
        return currentStores
            .where(
              (store) =>
                  store.status == StoreStatus.preparation &&
                  _hasMainDevicesActive(store),
            )
            .length;
      case FilterMode.closed:
        return currentStores
            .where(
              (store) =>
                  store.status == StoreStatus.closed &&
                  _hasMainDevicesActive(store),
            )
            .length;
    }
  }

  int _getInactiveCountForFilter() {
     final currentStores = _getCurrentStoretypes();
    switch (_filterMode) {
      case FilterMode.all:
        return currentStores.where((store) => _hasMainDevicesInactive(store)).length;
      case FilterMode.open:
      case FilterMode.openActive:
      case FilterMode.openInactive:
        return currentStores
            .where(
              (store) =>
                  store.status == StoreStatus.open &&
                  _hasMainDevicesInactive(store),
            )
            .length;
      case FilterMode.preparation:
        return currentStores
            .where(
              (store) =>
                  store.status == StoreStatus.preparation &&
                  _hasMainDevicesInactive(store),
            )
            .length;
      case FilterMode.closed:
        return currentStores
            .where(
              (store) =>
                  store.status == StoreStatus.closed &&
                  _hasMainDevicesInactive(store),
            )
            .length;
    }
  }

  // Update _handleStatCardTap to handle all filter modes correctly:
  void _handleStatCardTap(String cardType) {
    setState(() {
      switch (cardType) {
        case 'total':
          _deviceFilterMode = DeviceFilterMode.all;

          // Reset filter mode if currently in openActive/openInactive
          if (_filterMode == FilterMode.openActive ||
              _filterMode == FilterMode.openInactive) {
            _filterMode = FilterMode.open;
          }
          break;

        case 'active':
          if (_filterMode == FilterMode.all) {
            _deviceFilterMode = DeviceFilterMode.active;
          } else if (_filterMode == FilterMode.open ||
              _filterMode == FilterMode.openInactive) {
            _filterMode = FilterMode.openActive;
          } else if (_filterMode == FilterMode.preparation ||
              _filterMode == FilterMode.closed) {
            _deviceFilterMode = DeviceFilterMode.active;
          }
          break;

        case 'inactive':
          if (_filterMode == FilterMode.all) {
            _deviceFilterMode = DeviceFilterMode.inactive;
          } else if (_filterMode == FilterMode.open ||
              _filterMode == FilterMode.openActive) {
            _filterMode = FilterMode.openInactive;
          } else if (_filterMode == FilterMode.preparation ||
              _filterMode == FilterMode.closed) {
            _deviceFilterMode = DeviceFilterMode.inactive;
          }
          break;
      }

      _applyFilter();
    });
  }

  int _getTotalCountForFilter() {
      final currentStores = _getCurrentStoretypes();
    switch (_filterMode) {
      case FilterMode.all:
        return currentStores.length;

      case FilterMode.open:
      case FilterMode.openActive:
      case FilterMode.openInactive:
        return currentStores.where((s) => s.status == StoreStatus.open).length;

      case FilterMode.preparation:
        return currentStores.where((s) => s.status == StoreStatus.preparation).length;

      case FilterMode.closed:
        return currentStores.where((s) => s.status == StoreStatus.closed).length;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.grey[100],
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                _buildAppBar(),
                StatsHeader(
                  title: _getFilterTitle(),
                  totalStores: _getTotalCountForFilter(),
                  activeStores: _getActiveCountForFilter(),
                  inactiveStores: _getInactiveCountForFilter(),
                  onSort: _showSortOptions,
                  isAtoZ: _sortMode == SortMode.aToZ,
                  onSortToggle: _toggleSort,
                  onFilterTap: _showFilterOptions,
                  onStatCardTap: _handleStatCardTap,
                  totalLabel: _totalCardLabel,
                ),

                Expanded(child: _buildContent()),
              ],
            ),
          ),
          const FloatingChatWidget(),
        ],
      ),
    );
  }

  void _showSortOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'View',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            _buildViewOption(ViewMode.grid, Icons.grid_view, 'Grid'),
            _buildViewOption(ViewMode.list, Icons.view_list, 'List'),
            _buildViewOption(ViewMode.quick, Icons.bolt, 'Quick'),
          ],
        ),
      ),
    );
  }

  Widget _buildViewOption(ViewMode mode, IconData icon, String label) {
    final isSelected = _viewMode == mode;
    return ListTile(
      leading: Icon(
        icon,
        color: isSelected ? AppTheme.activeGreen : Colors.grey,
      ),
      title: Text(
        label,
        style: TextStyle(
          color: isSelected ? AppTheme.activeGreen : Colors.black,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      onTap: () {
        setState(() => _viewMode = mode);
        Navigator.pop(context);
      },
    );
  }

  Widget _buildContent() {
    if (_isLoading) return _buildLoader();
    if (_filteredStores.isEmpty) return _buildEmptyState();

    switch (_viewMode) {
      case ViewMode.grid:
        return _buildResponsiveGridView();
      case ViewMode.list:
        return _buildAnimatedListView();
      case ViewMode.quick:
        return _buildAnimatedQuickView();
    }
  }

  Widget _buildResponsiveGridView() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        int crossAxisCount;
        double childAspectRatio;
        if (width > 1400) {
          crossAxisCount = 5;
          childAspectRatio = 1.4;
        } else if (width > 1200) {
          crossAxisCount = 5;
          childAspectRatio = 1.7; // Slightly adjusted
        } else if (width > 900) {
          crossAxisCount = 3;
          childAspectRatio = 1.5;
        } else if (width > 600) {
          crossAxisCount = 2;
          childAspectRatio = 1.9;
        } else if (width > 400) {
          crossAxisCount = 2;
          childAspectRatio = 1.2; // Better for mobile
        } else {
          crossAxisCount = 2; // Single column for very small screens
          childAspectRatio = 1.1;
        }

        return GridView.builder(
          padding: const EdgeInsets.all(8),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: childAspectRatio,
          ),
          itemCount: _filteredStores.length,
          itemBuilder: (context, index) {
            return TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: Duration(milliseconds: 300 + (index * 50)),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.scale(scale: value, child: child),
                );
              },
              child: StoreCard(store: _filteredStores[index]),
            );
          },
        );
      },
    );
  }

  Widget _buildAnimatedListView() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _filteredStores.length,
      itemBuilder: (context, index) {
        return StoreListItem(
          store: _filteredStores[index],
          delay: index * 0.05,
        );
      },
    );
  }

  // In HomeScreen class, add a listener method:

  void _refreshNotificationCounts() {
    for (final store in _stores) {
      final count = _apiService.getNotificationCountForStore(store.id);
      // Find store in filtered list and update if count changed
      final filteredIndex = _filteredStores.indexWhere((s) => s.id == store.id);
      if (filteredIndex != -1 &&
          _filteredStores[filteredIndex].notificationCount != count) {
        setState(() {
          _filteredStores[filteredIndex] = _filteredStores[filteredIndex]
              .copyWith(notificationCount: count);
        });
      }
    }
  }

  Widget _buildAnimatedQuickView() {
  return ListView.builder(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    itemCount: _filteredStores.length,
    itemBuilder: (context, index) {
      return StoreQuickViewItem(
        store: _filteredStores[index],
        index: index,
      );
    },
  );
  }

  Widget _buildLoader() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
          ),
          const SizedBox(height: 16),
          Text(
            'Loading stores...',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Text(
        'No Matching Store!!!',
        style: TextStyle(fontSize: 18, color: Colors.grey),
      ),
    );
  }

  Widget _buildAppBar() {
  final userEmail = _authService.userEmail ?? 'user@example.com';
  final currentStores = _storestypes.firstWhere((c)=> c['type']== _currrentstoretype);

  return Container(
    padding: const EdgeInsets.all(16),
    color: Colors.white,
    child: Column(
      children: [

        ///  TOP ROW (Profile + Store Switch + Notification)
        Row(
          children: [
            GestureDetector(
              onTap: () => _showProfileDialog(userEmail),
              child: Hero(
                tag: 'logo',
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: const BoxDecoration(shape: BoxShape.circle),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/image.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(width: 8),

            ///  Previous
            GestureDetector(
              onTap: () {
                setState(() {
                  _currentStoreIndex =_storestypes.indexWhere((c)=> c['type']== _currrentstoretype);
                   final newindex = (_currentStoreIndex -1 + _storestypes.length)%_storestypes.length;
                   _switchStores(_storestypes[newindex]['type']);   
                });
              },
              child: _arrowButton(Icons.arrow_back_ios_new),
            ),

            const SizedBox(width: 8),

            ///  Store Name
            Expanded(
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Text(
                  currentStores['name'],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),

            const SizedBox(width: 8),

            ///  Next
            GestureDetector(
              onTap: () {
                setState(() {
                  _currentStoreIndex =_storestypes.indexWhere((c)=> c['type']== _currrentstoretype);
                   final newindex = (_currentStoreIndex +1)%_storestypes.length;
                   _switchStores(_storestypes[newindex]['type']);   
                });
              },
              child: _arrowButton(Icons.arrow_forward_ios),
            ),

            const SizedBox(width: 8),

            ///  Notification
            _buildIconButton(
              Icons.notifications,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const NotificationsScreen(),
                  ),
                );
              },
            ),
          ],
        ),

        const SizedBox(height: 12),

        /// BOTTOM ROW (Search + Refresh)
        Row(
          children: [
            Expanded(
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(24),
                ),
                child: TextField(
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                      _applyFilter();
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Search',
                    hintStyle: TextStyle(color: Colors.grey[400]),
                    prefixIcon:
                        Icon(Icons.search, color: Colors.grey[400]),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(width: 12),

            _buildIconButton(
              Icons.refresh,
              () async {
                _refreshController.forward(from: 0);
                _apiService.startRealTimeUpdates();
                _refreshNotificationCounts();
                setState(() {});
              },
              animate: true,
            ),
          ],
        ),
      ],
    ),
  );
}

Widget _arrowButton(IconData icon) {
  return Container(
    width: 40,
    height: 40,
    decoration: BoxDecoration(
      color: Colors.grey[200],
      shape: BoxShape.circle,
    ),
    child: Icon(
      icon,
      size: 18,
      color: Colors.black87,
    ),
  );
}

  Widget _buildIconButton(
    IconData icon,
    VoidCallback onTap, {
    String? badge,
    bool animate = false,
  }) {
    Widget btn = GestureDetector(
      onTap: onTap,
      child: Container(
        width: 45,
        height: 45,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.black87),
      ),
    );

    // Apply rotation animation ONLY when needed
    if (animate) {
      btn = RotationTransition(turns: _rotationAnimation, child: btn);
    }

    return Stack(
      children: [
        btn,
        if (badge != null)
          Positioned(
            right: 0,
            top: 0,
            child: CircleAvatar(
              radius: 10,
              backgroundColor: Colors.red,
              child: Text(
                badge,
                style: const TextStyle(fontSize: 12, color: Colors.white),
              ),
            ),
          ),
      ],
    );
  }

  void _showProfileDialog(String email) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Profile',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              CircleAvatar(
                radius: 50,
                backgroundColor: Colors.grey[200],
                child: Icon(Icons.person, size: 50, color: Colors.grey[600]),
              ),
              const SizedBox(height: 16),
              Text(
                email.split('@')[0],
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                email,
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
              const SizedBox(height: 24),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text(
                  'Logout',
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                trailing: Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Colors.grey[400],
                ),
                onTap: _handleLogout,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleLogout() async {
    Navigator.pop(context);

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _authService.logout();

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    }
  }

  void _showFilterOptions() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Filter Stores',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              _buildFilterOption(FilterMode.all, Icons.store, 'All Stores'),
              _buildFilterOption(
                FilterMode.open,
                Icons.lock_open,
                'Open Stores',
              ),
              _buildFilterOption(
                FilterMode.openActive,
                Icons.sentiment_satisfied,
                'Open Stores - Active Devices',
              ),
              _buildFilterOption(
                FilterMode.openInactive,
                Icons.sentiment_dissatisfied,
                'Open Stores - Inactive Devices',
              ),
              _buildFilterOption(
                FilterMode.preparation,
                Icons.construction,
                'Preparation Stores',
              ),
              _buildFilterOption(
                FilterMode.closed,
                Icons.lock,
                'Closed Stores',
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterOption(FilterMode mode, IconData icon, String label) {
    final isSelected = _filterMode == mode;
    return ListTile(
      leading: Icon(
        icon,
        color: isSelected ? AppTheme.activeGreen : Colors.grey,
      ),
      title: Text(
        label,
        style: TextStyle(
          color: isSelected ? AppTheme.activeGreen : Colors.black,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check, color: AppTheme.activeGreen)
          : null,
      onTap: () => _changeFilter(mode),
    );
  }
}
