import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../ai_chat/presentation/ai_chat_page.dart';
import '../../app_center/presentation/app_center_page.dart';
import '../../data_analysis/presentation/data_analysis_page.dart';
import '../../monitor/presentation/monitor_page.dart';
import '../../oa_office/presentation/oa_office_page.dart';
import '../models/tab_app_model.dart';

class TabBarApps {
  /// 获取所有可用的Tab应用
  static List<TabAppModel> getAllTabApps({
    GlobalKey<ScaffoldState>? aiChatScaffoldKey,
    GlobalKey<MonitorPageState>? monitorPageKey,
    GlobalKey<AppCenterPageState>? appCenterPageKey,
    VoidCallback? onSwitchToMonitor,
  }) {
    return [
      TabAppModel(
        id: 'tab_monitor',
        name: '监控',
        icon: Icons.videocam_outlined,
        page: MonitorPage(key: monitorPageKey),
      ),
      TabAppModel(
        id: 'tab_app_center',
        name: '应用中心',
        icon: Icons.apps_outlined,
        page: AppCenterPage(
          key: appCenterPageKey,
          onSwitchToMonitor: onSwitchToMonitor,
        ),
      ),
      TabAppModel(
        id: 'tab_data_analysis',
        name: '数据分析',
        icon: Icons.bar_chart_outlined,
        page: const DataAnalysisPage(),
      ),
      TabAppModel(
        id: 'tab_oa_office',
        name: 'OA办公',
        icon: Icons.work_outline,
        page: const OaOfficePage(),
      ),
    ];
  }

  /// 根据ID获取Tab应用
  static TabAppModel? getTabAppById(
    String id, {
    GlobalKey<ScaffoldState>? aiChatScaffoldKey,
    GlobalKey<MonitorPageState>? monitorPageKey,
    GlobalKey<AppCenterPageState>? appCenterPageKey,
    VoidCallback? onSwitchToMonitor,
  }) {
    final allApps = getAllTabApps(
      aiChatScaffoldKey: aiChatScaffoldKey,
      monitorPageKey: monitorPageKey,
      appCenterPageKey: appCenterPageKey,
      onSwitchToMonitor: onSwitchToMonitor,
    );
    try {
      return allApps.firstWhere((app) => app.id == id);
    } catch (e) {
      return null;
    }
  }
}