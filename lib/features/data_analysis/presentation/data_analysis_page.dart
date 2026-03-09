import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../data/mock_data_stats.dart';
import '../models/data_stat_model.dart';

class DataAnalysisPage extends StatefulWidget {
  const DataAnalysisPage({super.key});

  @override
  State<DataAnalysisPage> createState() => _DataAnalysisPageState();
}

class _DataAnalysisPageState extends State<DataAnalysisPage> {
  late List<DataStatModel> _mainStats;

  @override
  void initState() {
    super.initState();
    _mainStats = MockDataStats.getMainStats();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 页面标题
            _buildHeader(),
            const SizedBox(height: 20),
            // 数据统计卡片网格
            _buildStatsGrid(),
            const SizedBox(height: 20),
            // 图表卡片
            _buildChartCard(),
          ],
        ),
      ),
    );
  }

  /// 页面标题
  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '数据分析',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '2026年1月数据概览',
          style: TextStyle(
            fontSize: 12,
            color: AppColors.textHint,
          ),
        ),
      ],
    );
  }

  /// 数据统计卡片网格
  Widget _buildStatsGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.5,
      ),
      itemCount: _mainStats.length,
      itemBuilder: (context, index) {
        return _buildStatCard(_mainStats[index]);
      },
    );
  }

  /// 单个数据统计卡片
  Widget _buildStatCard(DataStatModel stat) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEEEEEE), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 标题
          Text(
            stat.title,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          // 数值
          Text(
            stat.value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          // 变化趋势
          Row(
            children: [
              if (stat.isIncrease && stat.change.contains('%'))
                Icon(
                  Icons.arrow_upward,
                  size: 12,
                  color: AppColors.success,
                ),
              if (!stat.isIncrease && stat.change.contains('%'))
                Icon(
                  Icons.arrow_downward,
                  size: 12,
                  color: AppColors.error,
                ),
              const SizedBox(width: 4),
              Text(
                stat.change,
                style: TextStyle(
                  fontSize: 10,
                  color: stat.change.contains('%')
                      ? (stat.isIncrease ? AppColors.success : AppColors.error)
                      : AppColors.textHint,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 图表卡片
  Widget _buildChartCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEEEEEE), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '每日吞吐量趋势',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          // 图表占位符
          Container(
            height: 150,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.bar_chart_outlined,
                    size: 40,
                    color: AppColors.textHint.withOpacity(0.5),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '图表展示区域',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textHint,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}