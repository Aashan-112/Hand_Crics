import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../constants/app_theme.dart';

class BottomNavigation extends StatelessWidget {
  final int currentIndex;

  const BottomNavigation({
    super.key,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, -10),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            _buildNavItem(
              context: context,
              index: 0,
              icon: Icons.home,
              label: 'Home',
              route: '/',
            ),
            _buildNavItem(
              context: context,
              index: 1,
              icon: Icons.emoji_events,
              label: 'Tournament',
              route: '/tournament',
            ),
            _buildNavItem(
              context: context,
              index: 2,
              icon: Icons.leaderboard,
              label: 'Leaderboard',
              route: '/leaderboard',
            ),
            _buildNavItem(
              context: context,
              index: 3,
              icon: Icons.military_tech,
              label: 'Achievements',
              route: '/achievements',
            ),
            _buildNavItem(
              context: context,
              index: 4,
              icon: Icons.person,
              label: 'Profile',
              route: '/profile',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required BuildContext context,
    required int index,
    required IconData icon,
    required String label,
    required String route,
  }) {
    final isSelected = currentIndex == index;
    
    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (!isSelected) {
            context.push(route);
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: isSelected ? AppTheme.primaryGradient : null,
                  color: isSelected ? null : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: isSelected ? Colors.white : Colors.grey[600],
                  size: 24,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  color: isSelected ? AppTheme.primary : Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}