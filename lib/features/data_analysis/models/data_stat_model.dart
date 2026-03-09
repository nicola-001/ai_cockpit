import 'package:flutter/material.dart';

/// 数据统计卡片模型
class DataStatModel {
  final String title;
  final String value;
  final String change;
  final bool isIncrease;
  final IconData icon;
  final Color color;

  const DataStatModel({
    required this.title,
    required this.value,
    required this.change,
    required this.isIncrease,
    required this.icon,
    required this.color,
  });
}

/// 数据类别
enum DataCategory {
  production('生产数据'),
  equipment('设备数据'),
  safety('安全数据'),
  business('经营数据'),
  personnel('人员数据');

  const DataCategory(this.name);
  final String name;
}

/// 数据指标模型
class DataMetric {
  final String name;
  final String value;
  final String unit;
  final DataCategory category;

  const DataMetric({
    required this.name,
    required this.value,
    required this.unit,
    required this.category,
  });
}