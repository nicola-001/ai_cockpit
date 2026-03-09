import 'package:flutter/material.dart';

/// 待办事项优先级
enum TodoPriority {
  urgent('紧急', Color(0xFFFF4D4F)),
  normal('普通', Color(0xFF1890FF));

  const TodoPriority(this.label, this.color);
  final String label;
  final Color color;
}

/// 待办事项模型
class TodoItemModel {
  final String id;
  final String title;
  final String submitter;
  final String time;
  final TodoPriority priority;
  final IconData icon;

  const TodoItemModel({
    required this.id,
    required this.title,
    required this.submitter,
    required this.time,
    required this.priority,
    required this.icon,
  });
}

/// 流程状态
enum ProcessStatus {
  pending('待审批'),
  approved('已通过'),
  rejected('已驳回');

  const ProcessStatus(this.label);
  final String label;
}

/// 我发起的流程模型
class ProcessItemModel {
  final String id;
  final String title;
  final String currentNode;
  final double progress;
  final ProcessStatus status;
  final IconData icon;

  const ProcessItemModel({
    required this.id,
    required this.title,
    required this.currentNode,
    required this.progress,
    required this.status,
    required this.icon,
  });
}