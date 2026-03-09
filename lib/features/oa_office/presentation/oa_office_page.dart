import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../data/mock_oa_data.dart';
import '../models/oa_model.dart';

class OaOfficePage extends StatefulWidget {
  const OaOfficePage({super.key});

  @override
  State<OaOfficePage> createState() => _OaOfficePageState();
}

class _OaOfficePageState extends State<OaOfficePage> {
  late List<TodoItemModel> _todoList;
  late List<ProcessItemModel> _processList;

  @override
  void initState() {
    super.initState();
    _todoList = MockOAData.getTodoList();
    _processList = MockOAData.getMyProcessList();
  }

  @override
  Widget build(BuildContext context) {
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
          'OA办公',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 待办事项区域
            _buildTodoSection(),
            const SizedBox(height: 16),
            // 我发起的流程区域
            _buildMyProcessSection(),
          ],
        ),
      ),
    );
  }

  /// 待办事项区域
  Widget _buildTodoSection() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEEEEEE), width: 1),
      ),
      child: Column(
        children: [
          // 区域标题
          _buildSectionHeader(
            title: '待办事项',
            count: _todoList.length,
            onActionTap: () {
              // TODO: 查看全部待办
            },
          ),
          // 待办列表
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _todoList.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              return _buildTodoItem(_todoList[index]);
            },
          ),
        ],
      ),
    );
  }

  /// 我发起的流程区域
  Widget _buildMyProcessSection() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEEEEEE), width: 1),
      ),
      child: Column(
        children: [
          // 区域标题
          _buildSectionHeader(
            title: '我发起的',
            onActionTap: () {
              // TODO: 发起新流程
            },
            actionText: '发起',
          ),
          // 流程列表
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _processList.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              return _buildProcessItem(_processList[index]);
            },
          ),
        ],
      ),
    );
  }

  /// 区域标题
  Widget _buildSectionHeader({
    required String title,
    int? count,
    required VoidCallback onActionTap,
    String actionText = '全部',
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFEEEEEE), width: 1),
        ),
      ),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          if (count != null) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: AppColors.error,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
          const Spacer(),
          GestureDetector(
            onTap: onActionTap,
            child: Text(
              actionText,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 待办事项卡片
  Widget _buildTodoItem(TodoItemModel todo) {
    return InkWell(
      onTap: () {
        // TODO: 打开待办详情
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            // 图标
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: todo.priority == TodoPriority.urgent
                    ? AppColors.error.withOpacity(0.1)
                    : AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                todo.icon,
                size: 18,
                color: todo.priority == TodoPriority.urgent
                    ? AppColors.error
                    : AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            // 内容
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    todo.title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${todo.submitter}提交 · ${todo.time}',
                    style: TextStyle(
                      fontSize: 12,
                      color: todo.priority == TodoPriority.urgent
                          ? AppColors.warning
                          : AppColors.textHint,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 流程进度卡片
  Widget _buildProcessItem(ProcessItemModel process) {
    return InkWell(
      onTap: () {
        // TODO: 打开流程详情
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            // 图标
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                process.icon,
                size: 18,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            // 内容
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    process.title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${process.currentNode} · 进度${(process.progress * 100).toInt()}%',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textHint,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}