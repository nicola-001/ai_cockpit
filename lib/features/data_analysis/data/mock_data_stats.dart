import 'package:flutter/material.dart';
import '../models/data_stat_model.dart';

class MockDataStats {
  /// 获取主要数据统计
  static List<DataStatModel> getMainStats() {
    return [
      DataStatModel(
        title: '集装箱吞吐量',
        value: '185.6万',
        change: '+8.3% 环比',
        isIncrease: true,
        icon: Icons.inventory_2_outlined,
        color: const Color(0xFF1890FF),
      ),
      DataStatModel(
        title: '船舶靠泊艘次',
        value: '1,256',
        change: '+5.2% 环比',
        isIncrease: true,
        icon: Icons.directions_boat_outlined,
        color: const Color(0xFF52C41A),
      ),
      DataStatModel(
        title: '设备利用率',
        value: '87.5%',
        change: '+2.1% 环比',
        isIncrease: true,
        icon: Icons.settings_outlined,
        color: const Color(0xFFFAAD14),
      ),
      DataStatModel(
        title: '安全运营天数',
        value: '365天',
        change: '连续安全',
        isIncrease: true,
        icon: Icons.security_outlined,
        color: const Color(0xFF722ED1),
      ),
    ];
  }

  /// 获取生产数据指标
  static List<DataMetric> getProductionMetrics() {
    return [
      const DataMetric(
        name: '日均吞吐量',
        value: '6.2',
        unit: '万TEU',
        category: DataCategory.production,
      ),
      const DataMetric(
        name: '作业效率',
        value: '92.3',
        unit: '%',
        category: DataCategory.production,
      ),
      const DataMetric(
        name: '船舶在港时间',
        value: '18.5',
        unit: '小时',
        category: DataCategory.production,
      ),
    ];
  }

  /// 获取设备数据指标
  static List<DataMetric> getEquipmentMetrics() {
    return [
      const DataMetric(
        name: '岸桥利用率',
        value: '85.2',
        unit: '%',
        category: DataCategory.equipment,
      ),
      const DataMetric(
        name: '场桥利用率',
        value: '78.6',
        unit: '%',
        category: DataCategory.equipment,
      ),
      const DataMetric(
        name: '设备故障率',
        value: '2.1',
        unit: '%',
        category: DataCategory.equipment,
      ),
    ];
  }

  /// 获取安全数据指标
  static List<DataMetric> getSafetyMetrics() {
    return [
      const DataMetric(
        name: '安全事故',
        value: '0',
        unit: '起',
        category: DataCategory.safety,
      ),
      const DataMetric(
        name: '隐患排查',
        value: '156',
        unit: '项',
        category: DataCategory.safety,
      ),
      const DataMetric(
        name: '整改完成率',
        value: '98.5',
        unit: '%',
        category: DataCategory.safety,
      ),
    ];
  }

  /// 获取所有指标
  static List<DataMetric> getAllMetrics() {
    return [
      ...getProductionMetrics(),
      ...getEquipmentMetrics(),
      ...getSafetyMetrics(),
    ];
  }
}