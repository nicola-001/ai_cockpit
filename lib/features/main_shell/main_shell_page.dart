import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../ai_chat/presentation/ai_chat_page.dart';
import '../app_center/models/app_model.dart';
import '../app_center/presentation/app_center_page.dart';
import '../data_analysis/presentation/data_analysis_page.dart';
import '../monitor/presentation/monitor_page.dart';
import '../more/presentation/more_overlay.dart';
import '../oa_office/presentation/oa_office_page.dart';
import '../webview/presentation/webview_page.dart';
import 'data/tab_bar_apps_data.dart';
import 'data/tab_bar_preferences.dart';
import 'models/tab_app_model.dart';
import 'widgets/dynamic_bottom_nav_bar.dart';
import 'widgets/main_app_bar.dart';

/// 主框架页面
/// - 顶部：MainAppBar（品牌标题 + 消息通知 + 用户头像）
/// - 底部：BottomNavBar（移动端，高度 56dp）
/// - 使用 IndexedStack 保持各 Tab 状态，避免切换时页面重建
class MainShellPage extends StatefulWidget {
  const MainShellPage({super.key});

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  int _currentIndex = 0;
  List<TabAppModel> _customTabs = [];
  bool _isLoading = true;

  /// 是否有新消息（后续可由推送服务更新）
  bool _hasNewMessage = true;

  /// AI对话页面的 Scaffold Key，用于打开历史记录抽屉
  final GlobalKey<ScaffoldState> _aiChatScaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _loadCustomTabs();
  }

  /// 加载自定义Tab配置
  Future<void> _loadCustomTabs() async {
    try {
      final customTabIds = await TabBarPreferences.getCustomTabs();
      final allApps = TabBarAppsData.getAllTabApps();

      final tabs = <TabAppModel>[];
      for (final id in customTabIds) {
        try {
          final app = allApps.firstWhere((a) => a.id == id);
          tabs.add(TabAppModel(
            id: app.id,
            name: app.name,
            icon: app.icon,
            page: _buildAppPage(app),
          ));
        } catch (e) {
          // 如果找不到应用，使用默认应用
          print('找不到应用ID: $id，使用默认应用');
          final defaultApp = allApps.first;
          tabs.add(TabAppModel(
            id: defaultApp.id,
            name: defaultApp.name,
            icon: defaultApp.icon,
            page: _buildAppPage(defaultApp),
          ));
        }
      }

      setState(() {
        _customTabs = tabs;
        _isLoading = false;
      });
    } catch (e) {
      print('加载Tab配置失败: $e');
      // 如果加载失败，使用默认配置
      final allApps = TabBarAppsData.getAllTabApps();
      setState(() {
        _customTabs = allApps.take(3).map((app) {
          return TabAppModel(
            id: app.id,
            name: app.name,
            icon: app.icon,
            page: _buildAppPage(app),
          );
        }).toList();
        _isLoading = false;
      });
    }
  }

  /// 根据应用构建对应的页面
  Widget _buildAppPage(AppModel app) {
    // 根据应用URL或ID判断显示哪个页面
    if (app.url == 'monitor') {
      return MonitorPage(key: GlobalKey<MonitorPageState>());
    } else if (app.url == 'app_center' || app.id == 'special_app_center') {
      return AppCenterPage(
        key: GlobalKey<AppCenterPageState>(),
        showAppBar: false, // 在Tab中不显示AppBar
        onSwitchToMonitor: () {
          setState(() => _currentIndex = 1);
        },
      );
    } else if (app.url == 'data_analysis' || app.id == 'special_data_analysis') {
      return const DataAnalysisPage();
    } else if (app.url == 'oa_office') {
      return const OaOfficePage();
    } else if (app.id == 'web_001') {
      // 只有网络页面应用使用WebViewPage
      return WebViewPage(
        url: app.url!,
        title: app.name,
        showAppBar: false, // 在Tab中不显示AppBar
      );
    } else {
      // 其他应用显示占位页面
      return _buildPlaceholderPage(app);
    }
  }

  /// 构建占位页面
  Widget _buildPlaceholderPage(AppModel app) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: app.iconColor.backgroundColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                app.icon,
                size: 40,
                color: app.iconColor.color,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              app.name,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              app.description,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 所有页面：AI对话 + 自定义3个Tab
  List<Widget> get _pages => [
        AiChatPage(scaffoldKey: _aiChatScaffoldKey),
        ..._customTabs.map((tab) => tab.page),
      ];

  void _onTabChanged(int index) async {
    // 如果点击的是"更多"（最后一个），显示右下角悬浮弹窗
    if (index == _customTabs.length + 1) {
      MoreOverlay.show(
        context,
        onSwitchToAppCenter: () {
          // 查找应用中心的索引
          final appCenterIndex = _customTabs.indexWhere(
            (tab) => tab.id == 'special_app_center',
          );
          if (appCenterIndex != -1) {
            // 如果应用中心在Tab栏中，切换到该Tab
            setState(() {
              _currentIndex = appCenterIndex + 1; // +1 因为AI对话在第0位
            });
          } else {
            // 如果应用中心不在Tab栏中，作为新页面打开
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => AppCenterPage(
                  showAppBar: true,
                  onSwitchToMonitor: () {
                    Navigator.of(context).pop();
                    // 查找监控的索引
                    final monitorIndex = _customTabs.indexWhere(
                      (tab) => tab.id == 'prod_001',
                    );
                    if (monitorIndex != -1) {
                      setState(() {
                        _currentIndex = monitorIndex + 1;
                      });
                    }
                  },
                ),
              ),
            );
          }
        },
        onEditTabBar: () async {
          final result = await Navigator.of(context).pushNamed('/tab-bar-edit');
          if (result == true) {
            // 重新加载Tab配置
            await _loadCustomTabs();
            // 如果当前索引超出范围，重置到第一个
            if (_currentIndex >= _pages.length) {
              setState(() => _currentIndex = 0);
            }
          }
        },
      );
      return;
    }

    if (_currentIndex != index) {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  void _onHistoryTap() {
    // 打开AI对话页面的历史记录抽屉
    _aiChatScaffoldKey.currentState?.openDrawer();
  }

  /// 点击通知图标：清除红点，后续可跳转消息中心
  void _onNotificationTap() {
    setState(() => _hasNewMessage = false);
    // TODO: 跳转到消息中心页面
  }

  /// 点击新建对话
  void _onNewChatTap() {
    // 切换到 AI 对话 Tab
    setState(() => _currentIndex = 0);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      // 全局顶部导航栏
      appBar: MainAppBar(
        hasNewMessage: _hasNewMessage,
        onHistoryTap: _onHistoryTap,
        onNotificationTap: _onNotificationTap,
        onNewChatTap: _onNewChatTap,
        showCategoryButton: false,
        showLeftButton: _currentIndex == 0,
        onCategoryTap: () {},
      ),
      // IndexedStack 保持各 Tab 的状态（不销毁）
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      // 底部导航栏
      bottomNavigationBar: DynamicBottomNavBar(
        currentIndex: _currentIndex,
        customTabs: _customTabs,
        onTabChanged: _onTabChanged,
      ),
    );
  }
}