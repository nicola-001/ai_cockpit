import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../app_center/data/mock_apps.dart';
import '../../app_center/models/app_model.dart';

class MoreBottomSheet extends StatelessWidget {
  const MoreBottomSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => const MoreBottomSheet(),
    );
  }

  void _onAppTap(BuildContext context, AppModel app) {
    // 先关闭弹窗
    Navigator.of(context).pop();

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
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      height: screenHeight / 3,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // 顶部拖动条
            Container(
              margin: const EdgeInsets.only(top: 8, bottom: 4),
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.textHint.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // 标题栏
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const Text(
                    '更多应用',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: const Icon(
                      Icons.close,
                      size: 22,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            // 应用网格
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.85,
                ),
                itemCount: displayApps.length + 1,
                itemBuilder: (context, index) {
                  if (index == displayApps.length) {
                    // 最后一个显示"全部"按钮
                    return _buildAllAppsButton(context, allApps.length);
                  }
                  return _buildAppItem(context, displayApps[index]);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppItem(BuildContext context, AppModel app) {
    return InkWell(
      onTap: () => _onAppTap(context, app),
      borderRadius: BorderRadius.circular(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 应用图标
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: app.iconColor.backgroundColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  app.icon,
                  size: 24,
                  color: app.iconColor.color,
                ),
              ),
              if (app.unreadCount > 0)
                Positioned(
                  top: -4,
                  right: -4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.error,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      app.unreadCount > 99 ? '99+' : '${app.unreadCount}',
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          // 应用名称
          Text(
            app.name,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAllAppsButton(BuildContext context, int totalCount) {
    return InkWell(
      onTap: () {
        Navigator.of(context).pop();
        // TODO: 切换到应用中心Tab
      },
      borderRadius: BorderRadius.circular(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFFEEEEEE),
                width: 1,
              ),
            ),
            child: const Icon(
              Icons.apps,
              size: 24,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '全部($totalCount)',
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}