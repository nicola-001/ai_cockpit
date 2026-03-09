import '../models/camera_model.dart';

/// 模拟摄像头数据
class MockCameras {
  static List<CameraModel> getCameras() {
    return [
      // 泊位监控 (24个摄像头)
      ...List.generate(3, (i) {
        final berthNum = i + 1;
        return List.generate(8, (j) {
          return CameraModel(
            id: 'berth_${berthNum}_${j + 1}',
            name: '${berthNum}号泊位-${j + 1}号机位',
            category: CameraCategory.berth,
            location: '${berthNum}号泊位',
            status: j == 7 ? CameraStatus.offline : CameraStatus.online,
            supportPTZ: j % 2 == 0,
          );
        });
      }).expand((x) => x),

      // 堆场监控 (24个摄像头)
      ...List.generate(2, (i) {
        final yardName = String.fromCharCode(65 + i); // A, B
        return List.generate(12, (j) {
          return CameraModel(
            id: 'yard_${yardName}_${j + 1}',
            name: '${yardName}区堆场-${j + 1}号',
            category: CameraCategory.yard,
            location: '${yardName}区堆场',
            status: CameraStatus.online,
            supportPTZ: true,
          );
        });
      }).expand((x) => x),

      // 道路监控 (30个摄像头)
      ...List.generate(20, (i) {
        return CameraModel(
          id: 'road_main_${i + 1}',
          name: '主干道-${i + 1}号',
          category: CameraCategory.road,
          location: '主干道',
          status: i == 5 ? CameraStatus.error : CameraStatus.online,
        );
      }),
      ...List.generate(10, (i) {
        return CameraModel(
          id: 'road_gate_${i + 1}',
          name: '出入口-${i + 1}号',
          category: CameraCategory.road,
          location: '出入口',
          status: CameraStatus.online,
        );
      }),

      // 设备监控 (35个摄像头)
      ...List.generate(15, (i) {
        return CameraModel(
          id: 'equip_crane_${i + 1}',
          name: '岸桥-${i + 1}号',
          category: CameraCategory.equipment,
          location: '岸桥作业区',
          status: CameraStatus.online,
          supportPTZ: true,
        );
      }),
      ...List.generate(20, (i) {
        return CameraModel(
          id: 'equip_rtg_${i + 1}',
          name: '场桥-${i + 1}号',
          category: CameraCategory.equipment,
          location: '堆场作业区',
          status: CameraStatus.online,
          supportPTZ: true,
        );
      }),

      // 安防监控 (55个摄像头)
      ...List.generate(30, (i) {
        return CameraModel(
          id: 'security_office_${i + 1}',
          name: '办公区-${i + 1}号',
          category: CameraCategory.security,
          location: '办公区',
          status: CameraStatus.online,
        );
      }),
      ...List.generate(25, (i) {
        return CameraModel(
          id: 'security_warehouse_${i + 1}',
          name: '仓库区-${i + 1}号',
          category: CameraCategory.security,
          location: '仓库区',
          status: CameraStatus.online,
        );
      }),
    ];
  }

  /// 获取摄像头统计信息
  static Map<CameraCategory, int> getCameraStats() {
    final cameras = getCameras();
    final stats = <CameraCategory, int>{};

    for (final category in CameraCategory.values) {
      stats[category] = cameras.where((c) => c.category == category).length;
    }

    return stats;
  }

  /// 获取在线摄像头数量
  static int getOnlineCount() {
    return getCameras().where((c) => c.status == CameraStatus.online).length;
  }

  /// 获取离线摄像头数量
  static int getOfflineCount() {
    return getCameras().where((c) => c.status == CameraStatus.offline).length;
  }

  /// 获取异常摄像头数量
  static int getErrorCount() {
    return getCameras().where((c) => c.status == CameraStatus.error).length;
  }
}