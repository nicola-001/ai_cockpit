import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../app_center/models/app_model.dart';
import '../data/tab_bar_apps_data.dart';
import '../data/tab_bar_preferences.dart';

class TabBarEditPage extends StatefulWidget {
  const TabBarEditPage({super.key});

  @override
  State<TabBarEditPage> createState() => _TabBarEditPageState();
}

class _TabBarEditPageState extends State<TabBarEditPage> {
  late List<AppModel> _allApps;
  late List<String> _selectedTabIds;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    _allApps = TabBarAppsData.getAllTabApps();
    _selectedTabIds = await TabBarPreferences.getCustomTabs();
    setState(() {
      _isLoading = false;
    });
  }

  void _replaceTab(int index) async {
    final selectedId = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildTabSelector(index),
    );

    if (selectedId != null) {
      setState(() {
        _selectedTabIds[index] = selectedId;
      });
    }
  }

  Widget _buildTabSelector(int replaceIndex) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              child: const Text(
                '选择要显示的应用',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                itemCount: _allApps.length,
                itemBuilder: (context, index) {
                  final app = _allApps[index];
                  final isSelected = _selectedTabIds.contains(app.id);
                  return ListTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: app.iconColor.backgroundColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        app.icon,
                        size: 20,
                        color: app.iconColor.color,
                      ),
                    ),
                    title: Text(app.name),
                    subtitle: Text(
                      app.description,
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: isSelected
                        ? const Icon(Icons.check, color: AppColors.primary)
                        : null,
                    onTap: () => Navigator.of(context).pop(app.id),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _saveAndClose() async {
    await TabBarPreferences.saveCustomTabs(_selectedTabIds);
    if (mounted) {
      Navigator.of(context).pop(true);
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
            '编辑Tab栏',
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
          '编辑Tab栏',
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
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: AppColors.surface,
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '自定义Tab栏',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'AI对话和更多固定，中间3个位置可从应用中心选择',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textHint,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildFixedTabItem('AI对话', Icons.smart_toy_outlined, true),
                const SizedBox(height: 12),
                ..._selectedTabIds.asMap().entries.map((entry) {
                  final index = entry.key;
                  final appId = entry.value;
                  final app = _allApps.firstWhere((a) => a.id == appId);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildCustomTabItem(app, index),
                  );
                }),
                const SizedBox(height: 12),
                _buildFixedTabItem('更多', Icons.menu, false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFixedTabItem(String name, IconData icon, bool isFirst) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEEEEEE), width: 1),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textSecondary, size: 24),
          const SizedBox(width: 12),
          Text(
            name,
            style: const TextStyle(
              fontSize: 15,
              color: AppColors.textSecondary,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text(
              '固定',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textHint,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomTabItem(AppModel app, int index) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary, width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: app.iconColor.backgroundColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              app.icon,
              size: 20,
              color: app.iconColor.color,
            ),
          ),
          const SizedBox(width: 12),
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
                    fontSize: 12,
                    color: AppColors.textHint,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: () => _replaceTab(index),
            child: const Text(
              '更换',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}