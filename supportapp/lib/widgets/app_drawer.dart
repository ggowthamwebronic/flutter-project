// widgets/app_drawer.dart
import 'package:flutter/material.dart';
import '../screens/home_screen.dart';

class AppDrawer extends StatelessWidget {
  final Function(FilterMode) onFilterChanged;
  final FilterMode currentFilter;

  const AppDrawer({
    super.key,
    required this.onFilterChanged,
    required this.currentFilter,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.red.shade700, Colors.red.shade900],
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  '24 SJU',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Store Monitoring',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          _buildDrawerItem(
            'All Stores',
            Icons.store,
            FilterMode.all,
            context,
          ),
          _buildDrawerItem(
            'Open Stores',
            Icons.store_outlined,
            FilterMode.open,
            context,
          ),
          _buildDrawerItem(
            'Active Devices',
            Icons.check_circle,
            FilterMode.open,
            context,
          ),
          _buildDrawerItem(
            'Inactive Devices',
            Icons.error,
            FilterMode.closed,
            context,
          ),
          _buildDrawerItem(
            'Preparation',
            Icons.construction,
            FilterMode.preparation,
            context,
          ),
          _buildDrawerItem(
            'Closed Stores',
            Icons.close,
            FilterMode.closed,
            context,
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(
    String title,
    IconData icon,
    FilterMode mode,
    BuildContext context,
  ) {
    final isSelected = currentFilter == mode;
    return ListTile(
      leading: Icon(
        icon,
        color: isSelected ? Colors.green : Colors.grey,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isSelected ? Colors.green : Colors.black,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      onTap: () {
        onFilterChanged(mode);
        Navigator.pop(context);
      },
    );
  }
}

