import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../data/mock_cameras.dart';
import '../models/camera_model.dart';

/// 画面布局模式
enum LayoutMode {
  single(1, '单画面'),
  four(4, '4画面'),
  nine(9, '9画面'),
  sixteen(16, '16画面');

  const LayoutMode(this.count, this.label);
  final int count;
  final String label;
}

class MonitorPage extends StatefulWidget {
  const MonitorPage({super.key, this.showAppBar = false});

  final bool showAppBar;

  @override
  State<MonitorPage> createState() => MonitorPageState();
}

class MonitorPageState extends State<MonitorPage> {
  late List<CameraModel> _allCameras;
  late List<CameraModel> _filteredCameras;
  CameraCategory? _selectedCategory;
  LayoutMode _layoutMode = LayoutMode.nine;
  final TextEditingController _searchController = TextEditingController();
  List<CameraModel> _displayedCameras = [];
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _allCameras = MockCameras.getCameras();
    _filteredCameras = _allCameras;
    _updateDisplayedCameras();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _updateDisplayedCameras() {
    setState(() {
      _displayedCameras = _filteredCameras.take(_layoutMode.count).toList();
    });
  }

  void _onCategorySelected(CameraCategory? category) {
    // 移除焦点，防止输入法弹出
    FocusScope.of(context).unfocus();

    setState(() {
      _selectedCategory = category;
      if (category == null) {
        _filteredCameras = _allCameras;
      } else {
        _filteredCameras = _allCameras
            .where((camera) => camera.category == category)
            .toList();
      }
      _updateDisplayedCameras();
    });
  }

  /// 打开左侧抽屉
  void showCategoryDrawer() {
    // 移除焦点，防止输入法弹出
    FocusScope.of(context).unfocus();
    _scaffoldKey.currentState?.openDrawer();
  }

  void _onSearchChanged(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredCameras = _selectedCategory == null
            ? _allCameras
            : _allCameras
                .where((c) => c.category == _selectedCategory)
                .toList();
      } else {
        final baseList = _selectedCategory == null
            ? _allCameras
            : _allCameras
                .where((c) => c.category == _selectedCategory)
                .toList();
        _filteredCameras = baseList
            .where((camera) =>
                camera.name.toLowerCase().contains(query.toLowerCase()) ||
                camera.location.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
      _updateDisplayedCameras();
    });
  }

  void _onLayoutModeChanged(LayoutMode mode) {
    setState(() {
      _layoutMode = mode;
      _updateDisplayedCameras();
    });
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
                onPressed: () => Navigator.pop(context),
              ),
              title: const Text(
                '监控',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              centerTitle: true,
            )
          : null,
      drawer: _buildCategoryDrawer(),
      body: Column(
        children: [
          // 顶部工具栏
          _buildToolbar(),
          // 监控画面网格
          Expanded(
            child: _buildCameraGrid(),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 搜索框
          Center(
            child: SizedBox(
              width: 400,
              height: 36,
              child: TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                decoration: InputDecoration(
                  hintText: '搜索摄像头名称或位置',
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
          const SizedBox(height: 12),
          // 布局切换按钮
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ...LayoutMode.values.map((mode) {
                  final isSelected = _layoutMode == mode;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _buildLayoutButton(
                      label: mode.label,
                      isSelected: isSelected,
                      onTap: () => _onLayoutModeChanged(mode),
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLayoutButton({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: isSelected ? AppColors.primary : AppColors.background,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              color: isSelected ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }

  /// 监控画面网格
  Widget _buildCameraGrid() {
    if (_displayedCameras.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.videocam_off_outlined,
              size: 64,
              color: AppColors.textHint,
            ),
            const SizedBox(height: 16),
            Text(
              '暂无摄像头',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    final crossAxisCount = _layoutMode == LayoutMode.single
        ? 1
        : _layoutMode == LayoutMode.four
            ? 2
            : _layoutMode == LayoutMode.nine
                ? 3
                : 4;

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 16 / 9,
      ),
      itemCount: _displayedCameras.length,
      itemBuilder: (context, index) {
        return _buildCameraPreview(_displayedCameras[index]);
      },
    );
  }

  /// 单个摄像头预览
  Widget _buildCameraPreview(CameraModel camera) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFEEEEEE), width: 1),
      ),
      child: Stack(
        children: [
          // 模拟视频画面
          Center(
            child: Icon(
              Icons.videocam_outlined,
              size: 48,
              color: Colors.white.withOpacity(0.3),
            ),
          ),
          // 顶部信息栏
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.6),
                    Colors.transparent,
                  ],
                ),
              ),
              child: Row(
                children: [
                  // 状态指示器
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: _getStatusColor(camera.status),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  // 摄像头名称
                  Expanded(
                    child: Text(
                      camera.name,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  // PTZ标识
                  if (camera.supportPTZ)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: const Text(
                        'PTZ',
                        style: TextStyle(
                          fontSize: 9,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          // 底部位置信息
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withOpacity(0.6),
                    Colors.transparent,
                  ],
                ),
              ),
              child: Text(
                camera.location,
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.white70,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(CameraStatus status) {
    switch (status) {
      case CameraStatus.online:
        return AppColors.success;
      case CameraStatus.offline:
        return AppColors.textSecondary;
      case CameraStatus.error:
        return AppColors.error;
    }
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
                      '摄像头分类',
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
                    // 全部摄像头选项
                    _buildDrawerCategoryOption(
                      icon: Icons.grid_view_rounded,
                      label: '全部摄像头',
                      count: MockCameras.getCameras().length,
                      isSelected: _selectedCategory == null,
                      onTap: () {
                        _onCategorySelected(null);
                        Navigator.of(context).pop();
                      },
                    ),
                    const SizedBox(height: 8),
                    // 分类列表
                    ...CameraCategoryInfo.all.map((info) {
                      final count = MockCameras.getCameraStats()[info.category] ?? 0;
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: _buildDrawerCategoryOption(
                          icon: Icons.videocam_outlined,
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