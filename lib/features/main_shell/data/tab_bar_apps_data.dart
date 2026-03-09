import 'package:flutter/material.dart';

import '../../app_center/data/mock_apps.dart';
import '../../app_center/models/app_model.dart';

class TabBarAppsData {
  /// 获取所有可以添加到Tab栏的应用
  /// 包括：应用中心的所有应用 + 特殊页面（应用中心、数据分析等）
  static List<AppModel> getAllTabApps() {
    final now = DateTime.now();
    final regularApps = MockApps.getApps();

    // 添加特殊页面
    final specialApps = [
      AppModel(
        id: 'special_app_center',
        name: '应用中心',
        description: '查看和管理所有应用',
        icon: Icons.apps_outlined,
        category: AppCategory.service,
        iconColor: AppIconColor.blue,
        url: 'app_center',
        unreadCount: 0,
        isFavorite: false,
      ),
      AppModel(
        id: 'special_data_analysis',
        name: '数据分析',
        description: '数据统计与分析',
        icon: Icons.bar_chart_outlined,
        category: AppCategory.service,
        iconColor: AppIconColor.purple,
        url: 'data_analysis',
        unreadCount: 0,
        isFavorite: false,
      ),
    ];

    return [...specialApps, ...regularApps];
  }
}