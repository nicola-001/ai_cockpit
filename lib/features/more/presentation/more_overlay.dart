import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../app_center/data/mock_apps.dart';
import '../../app_center/models/app_model.dart';
import '../data/more_apps_preferences.dart';

class MoreOverlay {
  static OverlayEntry? _overlayEntry;
  static List<String>? _selectedAppIds;
  static bool _isInitialized = false;

  /// 初始化，从本地存储加载选中的应用
  static Future<void> _initialize() async {
    if (!_isInitialized) {
      _selectedAppIds = await MoreAppsPreferences.getSelectedAppIds();
      _isInitialized = true;
    }
  }

  static Future<void> show(
    BuildContext context, {
    VoidCallback? onSwitchToAppCenter,
    VoidCallback? onEditTabBar,
  }) async {
    if (_overlayEntry != null) {
      return;
    }

    // 先初始化，加载保存的选择
    await _initialize();

    _overlayEntry = OverlayEntry(
      builder: (context) => _MoreOverlayWidget(
        onClose: () => hide(),
        onAppTap: (app) => _onAppTap(context, app),
        onEdit: () => _onEdit(context),
        onSwitchToAppCenter: () {
          hide();
          onSwitchToAppCenter?.call();
        },
        onEditTabBar: () {
          hide();
          onEditTabBar?.call();
        },
        selectedAppIds: _selectedAppIds,
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  static void hide() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  static void _onEdit(BuildContext context) async {
    hide();
    final result = await Navigator.of(context).pushNamed('/more-edit');
    if (result != null && result is List<String>) {
      _selectedAppIds = result;
      // 保存到本地存储
      await MoreAppsPreferences.saveSelectedAppIds(result);
    }
  }

  static void _onAppTap(BuildContext context, AppModel app) {
    // 先关闭弹窗
    hide();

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
}

class _MoreOverlayWidget extends StatefulWidget {
  const _MoreOverlayWidget({
    required this.onClose,
    required this.onAppTap,
    required this.onEdit,
    required this.onSwitchToAppCenter,
    required this.onEditTabBar,
    this.selectedAppIds,
  });

  final VoidCallback onClose;
  final Function(AppModel) onAppTap;
  final VoidCallback onEdit;
  final VoidCallback onSwitchToAppCenter;
  final VoidCallback onEditTabBar;
  final List<String>? selectedAppIds;

  @override
  State<_MoreOverlayWidget> createState() => _MoreOverlayWidgetState();
}

class _MoreOverlayWidgetState extends State<_MoreOverlayWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _close() async {
    await _controller.reverse();
    widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    final allApps = MockApps.getApps();

    // 根据选中的应用ID过滤显示的应用
    List<AppModel> displayApps;
    if (widget.selectedAppIds != null && widget.selectedAppIds!.isNotEmpty) {
      displayApps = allApps
          .where((app) => widget.selectedAppIds!.contains(app.id))
          .toList();
    } else {
      displayApps = allApps.take(5).toList();
    }

    return GestureDetector(
      onTap: _close,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Container(
            color: Colors.black.withOpacity(0.2 * _fadeAnimation.value),
            child: Stack(
              children: [
                Positioned(
                  right: 16,
                  bottom: 80,
                  child: GestureDetector(
                    onTap: () {}, // 阻止点击穿透
                    child: Transform.scale(
                      scale: _scaleAnimation.value,
                      alignment: Alignment.bottomRight,
                      child: Opacity(
                        opacity: _fadeAnimation.value,
                        child: Material(
                          color: Colors.transparent,
                          child: Container(
                            width: 160,
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.15),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // 标题栏
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 6,
                                  ),
                                  decoration: const BoxDecoration(
                                    border: Border(
                                      bottom: BorderSide(
                                        color: Color(0xFFEEEEEE),
                                        width: 1,
                                      ),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Text(
                                        '更多',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      const Spacer(),
                                      GestureDetector(
                                        onTap: _close,
                                        child: const Icon(
                                          Icons.close,
                                          size: 14,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                // 应用列表
                                ...displayApps.asMap().entries.map((entry) {
                                  final index = entry.key;
                                  final app = entry.value;
                                  return Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (index > 0)
                                        const Divider(
                                          height: 1,
                                          indent: 36,
                                        ),
                                      _buildAppItem(app),
                                    ],
                                  );
                                }),
                                // 应用中心
                                const Divider(height: 1, indent: 36),
                                InkWell(
                                  onTap: widget.onSwitchToAppCenter,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 5,
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 28,
                                          height: 28,
                                          decoration: BoxDecoration(
                                            color: AppColors.primary.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: const Icon(
                                            Icons.apps,
                                            size: 14,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        const Expanded(
                                          child: Text(
                                            '应用中心',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                // 编辑Tab栏
                                const Divider(height: 1, indent: 36),
                                InkWell(
                                  onTap: widget.onEditTabBar,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 5,
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 28,
                                          height: 28,
                                          decoration: BoxDecoration(
                                            color: AppColors.warning.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: const Icon(
                                            Icons.edit_outlined,
                                            size: 14,
                                            color: AppColors.warning,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        const Expanded(
                                          child: Text(
                                            '编辑Tab栏',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                // 编辑按钮
                                Container(
                                  decoration: const BoxDecoration(
                                    border: Border(
                                      top: BorderSide(
                                        color: Color(0xFFEEEEEE),
                                        width: 1,
                                      ),
                                    ),
                                  ),
                                  child: InkWell(
                                    onTap: widget.onEdit,
                                    borderRadius: const BorderRadius.only(
                                      bottomLeft: Radius.circular(8),
                                      bottomRight: Radius.circular(8),
                                    ),
                                    child: Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 6,
                                      ),
                                      child: const Center(
                                        child: Text(
                                          '编辑',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: AppColors.primary,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAppItem(AppModel app) {
    return InkWell(
      onTap: () => widget.onAppTap(app),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
        child: Row(
          children: [
            // 应用图标
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: app.iconColor.backgroundColor,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    app.icon,
                    size: 14,
                    color: app.iconColor.color,
                  ),
                ),
                // 未读角标
                if (app.unreadCount > 0)
                  Positioned(
                    top: -2,
                    right: -2,
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: AppColors.error,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.surface,
                          width: 1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 6),
            // 应用名称
            Expanded(
              child: Text(
                app.name,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}