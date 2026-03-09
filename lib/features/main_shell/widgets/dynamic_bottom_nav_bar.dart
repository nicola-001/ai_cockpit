import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_colors.dart';
import '../models/tab_app_model.dart';

/// 动态底部导航栏
class DynamicBottomNavBar extends StatelessWidget {
  const DynamicBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.customTabs,
    required this.onTabChanged,
  });

  final int currentIndex;
  final List<TabAppModel> customTabs;
  final ValueChanged<int> onTabChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(color: Color(0xFFEEEEEE), width: 0.5),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 56,
          child: Row(
            children: [
              // AI对话（固定）
              _buildNavItem(
                icon: Icons.smart_toy_outlined,
                label: 'AI对话',
                index: 0,
                isSelected: currentIndex == 0,
              ),
              // 自定义的3个Tab
              ...customTabs.asMap().entries.map((entry) {
                final index = entry.key + 1; // +1 因为AI对话在第0位
                final tab = entry.value;
                return _buildNavItem(
                  icon: tab.icon,
                  label: tab.name,
                  index: index,
                  isSelected: currentIndex == index,
                );
              }),
              // 更多（固定）
              _buildNavItem(
                icon: Icons.menu,
                label: '更多',
                index: customTabs.length + 1,
                isSelected: false,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
    required bool isSelected,
  }) {
    final color = isSelected ? AppColors.primary : AppColors.navBarUnselected;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          onTabChanged(index);
        },
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: color,
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }
}