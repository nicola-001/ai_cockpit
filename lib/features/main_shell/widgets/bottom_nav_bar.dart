import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_colors.dart';

/// Tab 枚举，与 MainShellPage 的 IndexedStack 顺序对应
enum AppTab {
  aiChat,       // 0 - AI 对话（默认首页）
  monitor,      // 1 - 监控管理
  appCenter,    // 2 - 应用中心
  dataAnalysis, // 3 - 数据分析
  more,         // 4 - 更多
}

class _NavItem {
  const _NavItem({
    required this.tab,
    required this.label,
    required this.icon,
  });

  final AppTab tab;
  final String label;
  final IconData icon;
}

/// 移动端底部导航栏（元宝风格）
/// 选中态：顶部蓝色小圆点 + 图标/文字变主色
class BottomNavBar extends StatelessWidget {
  const BottomNavBar({
    super.key,
    required this.currentTab,
    required this.onTabChanged,
  });

  final AppTab currentTab;
  final ValueChanged<AppTab> onTabChanged;

  static const List<_NavItem> _items = [
    _NavItem(
      tab: AppTab.aiChat,
      label: 'AI 对话',
      icon: Icons.smart_toy_outlined,
    ),
    _NavItem(
      tab: AppTab.monitor,
      label: '监控',
      icon: Icons.videocam_outlined,
    ),
    _NavItem(
      tab: AppTab.appCenter,
      label: '应用中心',
      icon: Icons.apps_outlined,
    ),
    _NavItem(
      tab: AppTab.dataAnalysis,
      label: '数据分析',
      icon: Icons.bar_chart_outlined,
    ),
    _NavItem(
      tab: AppTab.more,
      label: '更多',
      icon: Icons.menu,
    ),
  ];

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
            children: _items.map((item) {
              final isSelected = currentTab == item.tab;
              return _NavBarItem(
                item: item,
                isSelected: isSelected,
                onTap: () {
                  HapticFeedback.lightImpact();
                  onTabChanged(item.tab);
                },
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

/// 单个底部导航项
class _NavBarItem extends StatelessWidget {
  const _NavBarItem({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  final _NavItem item;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color =
        isSelected ? AppColors.primary : AppColors.navBarUnselected;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 图标
            Icon(item.icon, size: 22, color: color),

            const SizedBox(height: 4),

            // 文字
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontSize: 10,
                fontWeight:
                    isSelected ? FontWeight.w600 : FontWeight.w400,
                color: color,
              ),
              child: Text(item.label),
            ),
          ],
        ),
      ),
    );
  }
}