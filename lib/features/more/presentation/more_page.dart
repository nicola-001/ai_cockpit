import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../app_center/data/mock_apps.dart';
import '../../app_center/models/app_model.dart';

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  void _onAppTap(BuildContext context, AppModel app) {
    // 如果是监控应用，直接打开监控页面
    if (app.url == 'monitor') {
      Navigator.of(context).pushNamed('/monitor');
      return;
    }

    // 如果是OA办公应用，打开OA办公页面
    if (app.url == 'oa_office') {
      Navigator.of(context).pushNamed('/oa-office');
      return;
    }

    // 如果是堆场管理应用
    if (app.url == 'yard_management') {
      Navigator.of(context).pushNamed('/yard-management');
      return;
    }

    // 如果是闸口管理应用
    if (app.url == 'gate_management') {
      Navigator.of(context).pushNamed('/gate-management');
      return;
    }

    // 如果是调度中心应用
    if (app.url == 'dispatch_center') {
      Navigator.of(context).pushNamed('/dispatch-center');
      return;
    }

    // 如果是外部URL，打开WebView页面
    if (app.url != null && app.url!.startsWith('http')) {
      Navigator.of(context).pushNamed(
        '/webview',
        arguments: {
          'url': app.url!,
          'title': app.name,
        },
      );
      return;
    }

    // 其他应用显示提示
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('打开应用: ${app.name}'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allApps = MockApps.getApps();
    final displayApps = allApps.take(5).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildAppsSection(context, displayApps, allApps.length),
          const SizedBox(height: 16),
          _buildSection(
            title: '常用功能',
            items: [
              _MenuItem(
                icon: Icons.settings_outlined,
                title: '设置',
                onTap: () {},
              ),
              _MenuItem(
                icon: Icons.notifications_outlined,
                title: '消息通知',
                onTap: () {},
              ),
              _MenuItem(
                icon: Icons.help_outline,
                title: '帮助与反馈',
                onTap: () {},
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSection(
            title: '其他',
            items: [
              _MenuItem(
                icon: Icons.info_outline,
                title: '关于',
                onTap: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAppsSection(BuildContext context, List<AppModel> apps, int totalCount) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEEEEEE), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const Text(
                  '应用',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () {
                    // TODO: 切换到应用中心Tab
                  },
                  child: Text(
                    '全部 $totalCount',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ...apps.asMap().entries.map((entry) {
            final index = entry.key;
            final app = entry.value;
            return Column(
              children: [
                _buildAppItem(context, app),
                if (index < apps.length - 1) const Divider(height: 1),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildAppItem(BuildContext context, AppModel app) {
    return InkWell(
      onTap: () => _onAppTap(context, app),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            // 应用图标
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: app.iconColor.backgroundColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                app.icon,
                size: 22,
                color: app.iconColor.color,
              ),
            ),
            const SizedBox(width: 12),
            // 应用名称和描述
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    app.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    app.description,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textHint,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            // 未读角标
            if (app.unreadCount > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.error,
                  borderRadius: BorderRadius.circular(10),
                ),
                constraints: const BoxConstraints(
                  minWidth: 18,
                  minHeight: 18,
                ),
                child: Text(
                  app.unreadCount > 99 ? '99+' : '${app.unreadCount}',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
            const SizedBox(width: 8),
            const Icon(
              Icons.chevron_right,
              size: 20,
              color: AppColors.textHint,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required List<_MenuItem> items,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEEEEEE), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const Divider(height: 1),
          ...items.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            return Column(
              children: [
                _buildMenuItem(item),
                if (index < items.length - 1) const Divider(height: 1),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildMenuItem(_MenuItem item) {
    return InkWell(
      onTap: item.onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Row(
          children: [
            Icon(
              item.icon,
              size: 22,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                item.title,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right,
              size: 20,
              color: AppColors.textHint,
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  _MenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
  });
}