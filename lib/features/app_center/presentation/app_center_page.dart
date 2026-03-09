import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../data/mock_apps.dart';
import '../models/app_model.dart';

class AppCenterPage extends StatefulWidget {
  const AppCenterPage({super.key, this.onSwitchToMonitor, this.showAppBar = false});

  final VoidCallback? onSwitchToMonitor;
  final bool showAppBar;

  @override
  State<AppCenterPage> createState() => AppCenterPageState();
}

class AppCenterPageState extends State<AppCenterPage> {
  late List<AppModel> _allApps;
  late List<AppModel> _filteredApps;
  AppCategory? _selectedCategory;
  final TextEditingController _searchController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _allApps = MockApps.getApps();
    _filteredApps = _allApps;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onCategorySelected(AppCategory? category) {
    FocusScope.of(context).unfocus();

    setState(() {
      _selectedCategory = category;
      if (category == null) {
        _filteredApps = _allApps;
      } else {
        _filteredApps = _allApps
            .where((app) => app.category == category)
            .toList();
      }
    });
  }

  void showCategoryDrawer() {
    FocusScope.of(context).unfocus();
    _scaffoldKey.currentState?.openDrawer();
  }

  void _onSearchChanged(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredApps = _selectedCategory == null
            ? _allApps
            : _allApps
                .where((app) => app.category == _selectedCategory)
                .toList();
      } else {
        final baseList = _selectedCategory == null
            ? _allApps
            : _allApps
                .where((app) => app.category == _selectedCategory)
                .toList();
        _filteredApps = baseList
            .where((app) =>
                app.name.toLowerCase().contains(query.toLowerCase()) ||
                app.description.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  void _onAppTap(AppModel app) async {
    // 如果是监控应用，切换到监控Tab
    if (app.url == 'monitor') {
      setState(() => _isLoading = true);

      // 短暂延迟，显示加载效果
      await Future.delayed(const Duration(milliseconds: 300));

      if (mounted) {
        setState(() => _isLoading = false);
        widget.onSwitchToMonitor?.call();
      }
      return;
    }

    // 如果是OA办公应用，打开OA办公页面
    if (app.url == 'oa_office') {
      Navigator.of(context).pushNamed('/oa-office');
      return;
    }

    // 如果是外部URL，打开WebView页面
    if (app.url != null && app.url!.startsWith('http')) {
      Navigator.of(context).pushNamed(
        '/webview',
        arguments: {
          'url': app.url!,
          'title': app.name,
        },
      );
      return;
    }

    // 其他应用显示提示
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('打开应用: ${app.name}'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      appBar: widget.showAppBar
          ? AppBar(
              backgroundColor: AppColors.surface,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
                onPressed: () => Navigator.of(context).pop(),
              ),
              title: const Text(
                '应用中心',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            )
          : null,
      drawer: _buildCategoryDrawer(),
      body: Stack(
        children: [
          Column(
            children: [
              _buildToolbar(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionTitle(
                        _selectedCategory == null ? '全部应用' : _selectedCategory!.name,
                      ),
                      const SizedBox(height: 12),
                      _buildAppGrid(),
                    ],
                  ),
                ),
              ),
            ],
          ),
          // 加载遮罩
          if (_isLoading)
            Container(
              color: Colors.black26,
              child: const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// 顶部工具栏
  Widget _buildToolbar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: Color(0xFFEEEEEE), width: 1),
        ),
      ),
      child: Center(
        child: SizedBox(
          width: 400,
          height: 36,
          child: TextField(
            controller: _searchController,
            onChanged: _onSearchChanged,
            decoration: InputDecoration(
              hintText: '搜索应用名称或描述',
              hintStyle: const TextStyle(
                fontSize: 13,
                color: AppColors.textHint,
              ),
              prefixIcon: const Icon(Icons.search, size: 18),
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }

  /// 区域标题
  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    );
  }

  /// 应用网格
  Widget _buildAppGrid() {
    if (_filteredApps.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(48),
          child: Column(
            children: [
              Icon(
                Icons.apps_outlined,
                size: 64,
                color: AppColors.textHint,
              ),
              const SizedBox(height: 16),
              Text(
                '暂无应用',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 16,
        mainAxisSpacing: 20,
        childAspectRatio: 0.85,
      ),
      itemCount: _filteredApps.length,
      itemBuilder: (context, index) {
        return _buildAppCard(_filteredApps[index]);
      },
    );
  }

  /// 应用卡片
  Widget _buildAppCard(AppModel app) {
    return InkWell(
      onTap: () => _onAppTap(app),
      borderRadius: BorderRadius.circular(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 应用图标
          Stack(
            clipBehavior: Clip.none,
            children: [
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
              if (app.unreadCount > 0)
                Positioned(
                  top: -4,
                  right: -4,
                  child: _buildBadge(app.unreadCount),
                ),
            ],
          ),
          const SizedBox(height: 8),
          // 应用名称
          Text(
            app.name,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// 未读消息角标
  Widget _buildBadge(int count) {
    final displayCount = count > 99 ? '99+' : count.toString();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.error,
        borderRadius: BorderRadius.circular(10),
      ),
      constraints: const BoxConstraints(
        minWidth: 18,
        minHeight: 18,
      ),
      child: Text(
        displayCount,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  /// 左侧分类抽屉
  Widget _buildCategoryDrawer() {
    return Drawer(
      child: Container(
        color: AppColors.surface,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 抽屉标题
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Color(0xFFEEEEEE), width: 1),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.category_outlined,
                      size: 20,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      '应用分类',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              // 分类列表
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // 全部应用选项
                    _buildDrawerCategoryOption(
                      icon: Icons.apps_outlined,
                      label: '全部应用',
                      count: MockApps.getApps().length,
                      isSelected: _selectedCategory == null,
                      onTap: () {
                        _onCategorySelected(null);
                        Navigator.of(context).pop();
                      },
                    ),
                    const SizedBox(height: 8),
                    // 分类列表
                    ...AppCategoryInfo.all.map((info) {
                      final count = MockApps.getAppStats()[info.category] ?? 0;
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: _buildDrawerCategoryOption(
                          icon: info.icon,
                          label: info.name,
                          count: count,
                          isSelected: _selectedCategory == info.category,
                          onTap: () {
                            _onCategorySelected(info.category);
                            Navigator.of(context).pop();
                          },
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawerCategoryOption({
    required IconData icon,
    required String label,
    required int count,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary.withOpacity(0.1) : null,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? AppColors.primary : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    color: isSelected ? AppColors.primary : AppColors.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.background,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}