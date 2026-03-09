import 'package:shared_preferences/shared_preferences.dart';

class TabBarPreferences {
  static const String _keyCustomTabs = 'custom_tab_bar_apps';

  /// 保存自定义的Tab应用ID列表（中间3个位置）
  static Future<void> saveCustomTabs(List<String> appIds) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keyCustomTabs, appIds);
  }

  /// 获取自定义的Tab应用ID列表
  /// 默认返回：监控、应用中心、数据分析
  static Future<List<String>> getCustomTabs() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_keyCustomTabs);
    if (saved != null && saved.length == 3) {
      return saved;
    }
    // 默认的三个应用：监控、应用中心、数据分析
    return ['prod_001', 'special_app_center', 'special_data_analysis'];
  }

  /// 清除自定义Tab配置
  static Future<void> clearCustomTabs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyCustomTabs);
  }
}