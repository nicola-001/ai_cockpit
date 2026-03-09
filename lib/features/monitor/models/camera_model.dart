/// 摄像头状态
enum CameraStatus {
  online,  // 在线
  offline, // 离线
  error,   // 异常
}

/// 摄像头类型分类
enum CameraCategory {
  berth,      // 泊位监控
  yard,       // 堆场监控
  road,       // 道路监控
  equipment,  // 设备监控
  security,   // 安防监控
}

/// 摄像头模型
class CameraModel {
  final String id;
  final String name;
  final CameraCategory category;
  final String location;
  final CameraStatus status;
  final String? streamUrl;
  final bool supportPTZ; // 是否支持云台控制

  const CameraModel({
    required this.id,
    required this.name,
    required this.category,
    required this.location,
    required this.status,
    this.streamUrl,
    this.supportPTZ = false,
  });
}

/// 摄像头分类信息
class CameraCategoryInfo {
  final CameraCategory category;
  final String name;
  final String icon;

  const CameraCategoryInfo({
    required this.category,
    required this.name,
    required this.icon,
  });

  static const List<CameraCategoryInfo> all = [
    CameraCategoryInfo(
      category: CameraCategory.berth,
      name: '泊位监控',
      icon: '🚢',
    ),
    CameraCategoryInfo(
      category: CameraCategory.yard,
      name: '堆场监控',
      icon: '📦',
    ),
    CameraCategoryInfo(
      category: CameraCategory.road,
      name: '道路监控',
      icon: '🛣️',
    ),
    CameraCategoryInfo(
      category: CameraCategory.equipment,
      name: '设备监控',
      icon: '🏗️',
    ),
    CameraCategoryInfo(
      category: CameraCategory.security,
      name: '安防监控',
      icon: '🔒',
    ),
  ];
}