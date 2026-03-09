import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// 应用分类
enum AppCategory {
  production('生产作业'),
  equipment('设备管理'),
  safety('安全环保'),
  service('综合服务');

  const AppCategory(this.name);
  final String name;
}

/// 应用图标颜色
enum AppIconColor {
  blue(Color(0xFF1890FF), Color(0xFFE6F7FF)),
  green(Color(0xFF52C41A), Color(0xFFF6FFED)),
  orange(Color(0xFFFAAD14), Color(0xFFFFFBE6)),
  purple(Color(0xFF722ED1), Color(0xFFF9F0FF)),
  red(Color(0xFFFF4D4F), Color(0xFFFFF1F0)),
  cyan(Color(0xFF13C2C2), Color(0xFFE6FFFB));

  const AppIconColor(this.color, this.backgroundColor);
  final Color color;
  final Color backgroundColor;
}

/// 应用模型
class AppModel {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final AppCategory category;
  final AppIconColor iconColor;
  final String? url;
  final int unreadCount;
  final bool isFavorite;
  final DateTime? lastUsedTime;

  const AppModel({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.category,
    this.iconColor = AppIconColor.blue,
    this.url,
    this.unreadCount = 0,
    this.isFavorite = false,
    this.lastUsedTime,
  });

  AppModel copyWith({
    String? id,
    String? name,
    String? description,
    IconData? icon,
    AppCategory? category,
    AppIconColor? iconColor,
    String? url,
    int? unreadCount,
    bool? isFavorite,
    DateTime? lastUsedTime,
  }) {
    return AppModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      category: category ?? this.category,
      iconColor: iconColor ?? this.iconColor,
      url: url ?? this.url,
      unreadCount: unreadCount ?? this.unreadCount,
      isFavorite: isFavorite ?? this.isFavorite,
      lastUsedTime: lastUsedTime ?? this.lastUsedTime,
    );
  }
}

/// 应用分类信息
class AppCategoryInfo {
  final AppCategory category;
  final String name;
  final IconData icon;

  const AppCategoryInfo({
    required this.category,
    required this.name,
    required this.icon,
  });

  static const List<AppCategoryInfo> all = [
    AppCategoryInfo(
      category: AppCategory.production,
      name: '生产作业',
      icon: Icons.precision_manufacturing_outlined,
    ),
    AppCategoryInfo(
      category: AppCategory.equipment,
      name: '设备管理',
      icon: Icons.settings_outlined,
    ),
    AppCategoryInfo(
      category: AppCategory.safety,
      name: '安全环保',
      icon: Icons.security_outlined,
    ),
    AppCategoryInfo(
      category: AppCategory.service,
      name: '综合服务',
      icon: Icons.business_center_outlined,
    ),
  ];
}