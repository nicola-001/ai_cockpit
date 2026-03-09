import 'package:flutter/material.dart';
import '../models/app_model.dart';

class MockApps {
  static List<AppModel> getApps() {
    final now = DateTime.now();

    return [
      // 生产作业
      AppModel(
        id: 'prod_001',
        name: '监控',
        description: '实时监控管理系统',
        icon: Icons.videocam_outlined,
        category: AppCategory.production,
        iconColor: AppIconColor.blue,
        url: 'monitor',
        unreadCount: 3,
        isFavorite: true,
        lastUsedTime: now.subtract(const Duration(hours: 2)),
      ),
      AppModel(
        id: 'prod_002',
        name: '堆场管理',
        description: '集装箱堆场管理系统',
        icon: Icons.warehouse_outlined,
        category: AppCategory.production,
        iconColor: AppIconColor.green,
        url: 'yard_management',
        unreadCount: 0,
        isFavorite: true,
        lastUsedTime: now.subtract(const Duration(hours: 5)),
      ),
      AppModel(
        id: 'prod_003',
        name: '闸口管理',
        description: '港口闸口车辆管理',
        icon: Icons.local_shipping_outlined,
        category: AppCategory.production,
        iconColor: AppIconColor.orange,
        url: 'gate_management',
        unreadCount: 1,
        isFavorite: false,
        lastUsedTime: now.subtract(const Duration(days: 1)),
      ),
      AppModel(
        id: 'prod_004',
        name: '调度中心',
        description: '港口作业调度中心',
        icon: Icons.dashboard_outlined,
        category: AppCategory.production,
        iconColor: AppIconColor.purple,
        url: 'dispatch_center',
        unreadCount: 5,
        isFavorite: true,
        lastUsedTime: now.subtract(const Duration(hours: 1)),
      ),

      // 设备管理
      AppModel(
        id: 'equip_001',
        name: '岸桥管理',
        description: '岸桥设备运行管理',
        icon: Icons.construction_outlined,
        category: AppCategory.equipment,
        iconColor: AppIconColor.cyan,
        url: 'https://example.com/quay-crane',
        unreadCount: 0,
        isFavorite: false,
      ),
      AppModel(
        id: 'equip_002',
        name: '场桥管理',
        description: '场桥设备运行管理',
        icon: Icons.engineering_outlined,
        category: AppCategory.equipment,
        iconColor: AppIconColor.green,
        url: 'https://example.com/yard-crane',
        unreadCount: 2,
        isFavorite: false,
      ),
      AppModel(
        id: 'equip_003',
        name: '车辆管理',
        description: '港口车辆管理系统',
        icon: Icons.local_shipping_outlined,
        category: AppCategory.equipment,
        iconColor: AppIconColor.blue,
        url: 'https://example.com/vehicle',
        unreadCount: 0,
        isFavorite: false,
      ),
      AppModel(
        id: 'equip_004',
        name: '维修工单',
        description: '设备维修工单管理',
        icon: Icons.build_outlined,
        category: AppCategory.equipment,
        iconColor: AppIconColor.red,
        url: 'https://example.com/maintenance',
        unreadCount: 7,
        isFavorite: true,
        lastUsedTime: now.subtract(const Duration(hours: 3)),
      ),

      // 安全环保
      AppModel(
        id: 'safe_001',
        name: '安全巡检',
        description: '港口安全巡检系统',
        icon: Icons.security_outlined,
        category: AppCategory.safety,
        iconColor: AppIconColor.orange,
        url: 'https://example.com/safety-patrol',
        unreadCount: 0,
        isFavorite: false,
      ),
      AppModel(
        id: 'safe_002',
        name: '环境监测',
        description: '港口环境监测系统',
        icon: Icons.eco_outlined,
        category: AppCategory.safety,
        iconColor: AppIconColor.green,
        url: 'https://example.com/environment',
        unreadCount: 0,
        isFavorite: false,
      ),
      AppModel(
        id: 'safe_003',
        name: '应急预案',
        description: '应急预案管理系统',
        icon: Icons.emergency_outlined,
        category: AppCategory.safety,
        iconColor: AppIconColor.red,
        url: 'https://example.com/emergency',
        unreadCount: 0,
        isFavorite: false,
      ),
      AppModel(
        id: 'safe_004',
        name: '隐患排查',
        description: '安全隐患排查系统',
        icon: Icons.warning_outlined,
        category: AppCategory.safety,
        iconColor: AppIconColor.orange,
        url: 'https://example.com/hazard',
        unreadCount: 4,
        isFavorite: false,
      ),

      // 综合服务
      AppModel(
        id: 'serv_001',
        name: '人事管理',
        description: '人力资源管理系统',
        icon: Icons.people_outlined,
        category: AppCategory.service,
        iconColor: AppIconColor.purple,
        url: 'https://example.com/hr',
        unreadCount: 0,
        isFavorite: false,
      ),
      AppModel(
        id: 'serv_002',
        name: '财务报销',
        description: '费用报销管理系统',
        icon: Icons.account_balance_wallet_outlined,
        category: AppCategory.service,
        iconColor: AppIconColor.orange,
        url: 'https://example.com/expense',
        unreadCount: 2,
        isFavorite: true,
        lastUsedTime: now.subtract(const Duration(days: 2)),
      ),
      AppModel(
        id: 'serv_003',
        name: '采购申请',
        description: '物资采购申请系统',
        icon: Icons.shopping_cart_outlined,
        category: AppCategory.service,
        iconColor: AppIconColor.cyan,
        url: 'https://example.com/purchase',
        unreadCount: 0,
        isFavorite: false,
      ),
      AppModel(
        id: 'serv_004',
        name: '会议预约',
        description: '会议室预约管理',
        icon: Icons.meeting_room_outlined,
        category: AppCategory.service,
        iconColor: AppIconColor.red,
        url: 'https://example.com/meeting',
        unreadCount: 1,
        isFavorite: false,
      ),

      // 网络应用
      AppModel(
        id: 'web_001',
        name: '网络',
        description: '在线网页浏览',
        icon: Icons.language_outlined,
        category: AppCategory.service,
        iconColor: AppIconColor.blue,
        url: 'https://www.baidu.com',
        unreadCount: 0,
        isFavorite: false,
      ),

      // OA办公应用
      AppModel(
        id: 'oa_001',
        name: 'OA办公',
        description: '办公自动化系统',
        icon: Icons.work_outline,
        category: AppCategory.service,
        iconColor: AppIconColor.purple,
        url: 'oa_office',
        unreadCount: 5,
        isFavorite: true,
        lastUsedTime: now.subtract(const Duration(hours: 4)),
      ),
    ];
  }

  /// 获取常用应用（最近使用的应用）
  static List<AppModel> getRecentApps() {
    final apps = getApps();
    final recentApps = apps.where((app) => app.lastUsedTime != null).toList();
    recentApps.sort((a, b) => b.lastUsedTime!.compareTo(a.lastUsedTime!));
    return recentApps.take(4).toList();
  }

  /// 获取收藏应用
  static List<AppModel> getFavoriteApps() {
    return getApps().where((app) => app.isFavorite).toList();
  }

  /// 获取各分类的应用数量统计
  static Map<AppCategory, int> getAppStats() {
    final apps = getApps();
    final stats = <AppCategory, int>{};

    for (final category in AppCategory.values) {
      stats[category] = apps.where((app) => app.category == category).length;
    }

    return stats;
  }

  /// 获取未读消息总数
  static int getTotalUnreadCount() {
    return getApps().fold(0, (sum, app) => sum + app.unreadCount);
  }
}