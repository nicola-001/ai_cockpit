import 'package:shared_preferences/shared_preferences.dart';

class MoreAppsPreferences {
  static const String _keySelectedAppIds = 'more_selected_app_ids';

  /// 保存选中的应用ID列表
  static Future<void> saveSelectedAppIds(List<String> appIds) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keySelectedAppIds, appIds);
  }

  /// 获取选中的应用ID列表
  static Future<List<String>?> getSelectedAppIds() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_keySelectedAppIds);
  }

  /// 清除选中的应用ID列表
  static Future<void> clearSelectedAppIds() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keySelectedAppIds);
  }
}