import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

/// Tab栏应用模型
class TabAppModel {
  final String id;
  final String name;
  final IconData icon;
  final Widget page;

  const TabAppModel({
    required this.id,
    required this.name,
    required this.icon,
    required this.page,
  });
}