// widgets/stats_header.dart - RESPONSIVE VERSION

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class StatsHeader extends StatelessWidget {
  final String title;
  final int totalStores;
  final int activeStores;
  final int inactiveStores;
  final VoidCallback onSort;
  final String totalLabel;
  final bool isAtoZ;
  final VoidCallback onSortToggle;
  final VoidCallback onFilterTap;
  final Function(String) onStatCardTap;

  const StatsHeader({
    super.key,
    required this.title,
    required this.totalStores,
    required this.activeStores,
    required this.inactiveStores,
    required this.totalLabel,
    required this.onSort,
    required this.isAtoZ,
    required this.onSortToggle,
    required this.onFilterTap,
    required this.onStatCardTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 600;
    final bool isTablet = MediaQuery.of(context).size.width >= 600 && 
                         MediaQuery.of(context).size.width < 1024;

    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(isMobile ? 12 : 16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: isMobile ? 12 : 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Stats Cards Row - Responsive Layout
          isMobile
              ? _buildMobileStatsRow()
              : _buildDesktopStatsRow(isTablet),
          
          SizedBox(height: isMobile ? 16 : 20),
          
          // Header with Title and Controls
          Container(
            padding: EdgeInsets.symmetric(horizontal: isMobile ? 0 : 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: isMobile ? 16 : 18,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF111827),
                    ),
                  ),
                ),
                
                // A-Z Sort Toggle
                GestureDetector(
                  onTap: onSortToggle,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: isMobile ? 10 : 12, 
                      vertical: isMobile ? 6 : 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(isMobile ? 10 : 12),
                      border: Border.all(
                        color: Colors.grey[200]!,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        Text(
                          'A',
                          style: GoogleFonts.inter(
                            fontSize: isMobile ? 14 : 15,
                            fontWeight: FontWeight.w700,
                            color: isAtoZ 
                              ? const Color(0xFF6366F1) 
                              : const Color(0xFF9CA3AF),
                          ),
                        ),
                        SizedBox(width: isMobile ? 2 : 4),
                        Text(
                          'Z',
                          style: GoogleFonts.inter(
                            fontSize: isMobile ? 12 : 13,
                            fontWeight: FontWeight.w700,
                            color: !isAtoZ 
                              ? const Color(0xFF6366F1) 
                              : const Color(0xFF9CA3AF),
                          ),
                        ),
                        SizedBox(width: isMobile ? 4 : 6),
                        Icon(
                          isAtoZ 
                            ? Icons.arrow_downward_rounded 
                            : Icons.arrow_upward_rounded,
                          size: isMobile ? 14 : 16,
                          color: const Color(0xFF6366F1),
                        ),
                      ],
                    ),
                  ),
                ),
                
                SizedBox(width: isMobile ? 8 : 12),
                
                // Filter Button
                GestureDetector(
                  onTap: onFilterTap,
                  child: Container(
                    width: isMobile ? 40 : 44,
                    height: isMobile ? 40 : 44,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(isMobile ? 10 : 12),
                      border: Border.all(
                        color: Colors.grey[200]!,
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: isMobile ? 6 : 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.filter_list_rounded,
                      size: isMobile ? 18 : 20,
                      color: const Color(0xFF6366F1),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopStatsRow(bool isTablet) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(totalLabel, totalStores.toString(), 
            const Color(0xFF6366F1), Icons.store, 'total', isTablet),
        ),
        SizedBox(width: isTablet ? 8 : 12),
        Expanded(
          child: _buildStatCard('Active', activeStores.toString(), 
            const Color(0xFF10B981), Icons.check_circle, 'active', isTablet),
        ),
        SizedBox(width: isTablet ? 8 : 12),
        Expanded(
          child: _buildStatCard('Inactive', inactiveStores.toString(), 
            const Color(0xFFEF4444), Icons.pause_circle, 'inactive', isTablet),
        ),
        SizedBox(width: isTablet ? 8 : 12),
        // View Button
        GestureDetector(
          onTap: onSort,
          child: Container(
            width: isTablet ? 56 : 64,
            height: isTablet ? 84 : 96,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF6366F1).withOpacity(0.1),
                  const Color(0xFF8B5CF6).withOpacity(0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(isTablet ? 14 : 16),
              border: Border.all(
                color: Colors.grey[300]!,
                width: 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: isTablet ? 28 : 32,
                  height: isTablet ? 28 : 32,
                  decoration: BoxDecoration(
                    color: const Color(0xFF6366F1),
                    borderRadius: BorderRadius.circular(isTablet ? 6 : 8),
                  ),
                  child: Icon(Icons.grid_view, 
                    color: Colors.white, 
                    size: isTablet ? 16 : 18),
                ),
                SizedBox(height: isTablet ? 6 : 8),
                Text(
                  'View',
                  style: GoogleFonts.inter(
                    fontSize: isTablet ? 10 : 11,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF374151),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileStatsRow() {
    return Column(
      children: [
        // Stats Cards Row for Mobile
        Row(
          children: [
            Expanded(
              child: _buildStatCard(totalLabel, totalStores.toString(), 
                const Color(0xFF6366F1), Icons.store, 'total', true),
                
            ),
            SizedBox(width: 8),
            Expanded(
              child: _buildStatCard('Active', activeStores.toString(), 
                const Color(0xFF10B981), Icons.check_circle, 'active', true),
            ),
            SizedBox(width: 8),
            Expanded(
              child: _buildStatCard('Inactive', inactiveStores.toString(), 
                const Color(0xFFEF4444), Icons.pause_circle, 'inactive', true),
            ),
          ],
        ),
        SizedBox(height: 12),
        // View Button for Mobile
        GestureDetector(
          onTap: onSort,
          child: Container(
            width: double.infinity,
            height: 60,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF6366F1).withOpacity(0.1),
                  const Color(0xFF8B5CF6).withOpacity(0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.grey[300]!,
                width: 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: const Color(0xFF6366F1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(Icons.grid_view, 
                    color: Colors.white, 
                    size: 16),
                ),
                SizedBox(width: 8),
                Text(
                  'View Stores Grid',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF374151),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String count, Color color, 
                        IconData icon, String cardType, bool isSmall) {
    return GestureDetector(
      onTap: () => onStatCardTap(cardType),
      child: Container(
        height: isSmall ? 120 : 140,
        padding: EdgeInsets.symmetric(
          horizontal: isSmall ? 10 : 12, 
          vertical: isSmall ? 10 : 12,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withOpacity(0.95),
              color.withOpacity(0.85),
            ],
          ),
          borderRadius: BorderRadius.circular(isSmall ? 14 : 16),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.2),
              blurRadius: isSmall ? 8 : 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
  width: isSmall ? 28 : 32,
  height: isSmall ? 28 : 32,
  decoration: BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Colors.white.withOpacity(0.35),
        Colors.white.withOpacity(0.15),
      ],
    ),
    borderRadius: BorderRadius.circular(isSmall ? 8 : 10),
  ),
  child: Icon(
    icon,
    color: Colors.white,
    size: isSmall ? 16 : 18,
  ),
),

            SizedBox(height: isSmall ? 6 : 8),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: isSmall ? 10 : 12,
                color: Colors.white,   
                fontWeight: FontWeight.w500,
                letterSpacing: 0.1,
              ),
            ),
            SizedBox(height: isSmall ? 2 : 4),
            Text(
              count,
              style: GoogleFonts.inter(
                fontSize: isSmall ? 20 : 24,
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}