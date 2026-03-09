import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../app_center/data/mock_apps.dart';
import '../../app_center/models/app_model.dart';
import '../data/more_apps_preferences.dart';

class MoreEditPage extends StatefulWidget {
  const MoreEditPage({super.key});

  @override
  State<MoreEditPage> createState() => _MoreEditPageState();
}

class _MoreEditPageState extends State<MoreEditPage> {
  late List<AppModel> _allApps;
  late Set<String> _selectedAppIds;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _allApps = MockApps.getApps();
    _loadSelectedApps();
  }

  /// 从本地存储加载已选择的应用
  Future<void> _loadSelectedApps() async {
    final savedAppIds = await MoreAppsPreferences.getSelectedAppIds();
    setState(() {
      if (savedAppIds != null && savedAppIds.isNotEmpty) {
        _selectedAppIds = savedAppIds.toSet();
      } else {
        // 默认选中前5个应用
        _selectedAppIds = _allApps.take(5).map((app) => app.id).toSet();
      }
      _isLoading = false;
    });
  }

  void _toggleApp(String appId) {
    setState(() {
      if (_selectedAppIds.contains(appId)) {
        if (_selectedAppIds.length > 1) {
          // 至少保留一个应用
          _selectedAppIds.remove(appId);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('至少需要保留一个应用'),
              duration: Duration(seconds: 1),
            ),
          );
        }
      } else {
        if (_selectedAppIds.length < 8) {
          // 最多选择8个应用
          _selectedAppIds.add(appId);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('最多只能选择8个应用'),
              duration: Duration(seconds: 1),
            ),
          );
        }
      }
    });
  }

  void _saveAndClose() async {
    // 保存选中的应用ID到本地存储
    await MoreAppsPreferences.saveSelectedAppIds(_selectedAppIds.toList());
    if (mounted) {
      Navigator.of(context).pop(_selectedAppIds.toList());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: const Text(
            '编辑更多应用',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        body: const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
        ),
      );
    }
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          '编辑更多应用',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _saveAndClose,
            child: const Text(
              '完成',
              style: TextStyle(
                fontSize: 15,
                color: AppColors.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // 提示信息
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: AppColors.surface,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '已选择 ${_selectedAppIds.length} 个应用',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  '点击应用图标可添加或移除，最多选择8个',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textHint,
                  ),
                ),
              ],
            ),
          ),
          // 应用列表
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _allApps.length,
              itemBuilder: (context, index) {
                final app = _allApps[index];
                final isSelected = _selectedAppIds.contains(app.id);
                return _buildAppItem(app, isSelected);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppItem(AppModel app, bool isSelected) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? AppColors.primary : const Color(0xFFEEEEEE),
          width: isSelected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: () => _toggleApp(app.id),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // 应用图标
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: app.iconColor.backgroundColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  app.icon,
                  size: 24,
                  color: app.iconColor.color,
                ),
              ),
              const SizedBox(width: 12),
              // 应用信息
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      app.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      app.description,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textHint,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // 选中状态
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.textHint,
                    width: 2,
                  ),
                ),
                child: isSelected
                    ? const Icon(
                        Icons.check,
                        size: 16,
                        color: Colors.white,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}