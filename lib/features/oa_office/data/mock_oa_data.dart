import 'package:flutter/material.dart';
import '../models/oa_model.dart';

class MockOAData {
  /// 获取待办事项列表
  static List<TodoItemModel> getTodoList() {
    return [
      const TodoItemModel(
        id: 'todo_001',
        title: '采购申请审批',
        submitter: '张三',
        time: '2小时前',
        priority: TodoPriority.urgent,
        icon: Icons.description_outlined,
      ),
      const TodoItemModel(
        id: 'todo_002',
        title: '请假申请审批',
        submitter: '李四',
        time: '3小时前',
        priority: TodoPriority.urgent,
        icon: Icons.person_outline,
      ),
      const TodoItemModel(
        id: 'todo_003',
        title: '设备维修申请',
        submitter: '王五',
        time: '1天前',
        priority: TodoPriority.normal,
        icon: Icons.build_outlined,
      ),
      const TodoItemModel(
        id: 'todo_004',
        title: '费用报销审批',
        submitter: '赵六',
        time: '2天前',
        priority: TodoPriority.normal,
        icon: Icons.account_balance_wallet_outlined,
      ),
      const TodoItemModel(
        id: 'todo_005',
        title: '会议室预约确认',
        submitter: '系统',
        time: '3天前',
        priority: TodoPriority.normal,
        icon: Icons.meeting_room_outlined,
      ),
    ];
  }

  /// 获取我发起的流程列表
  static List<ProcessItemModel> getMyProcessList() {
    return [
      const ProcessItemModel(
        id: 'process_001',
        title: '出差申请 - 上海港考察',
        currentNode: '部门经理审批',
        progress: 0.8,
        status: ProcessStatus.pending,
        icon: Icons.flight_takeoff_outlined,
      ),
      const ProcessItemModel(
        id: 'process_002',
        title: '物资采购 - 办公设备',
        currentNode: '财务审核',
        progress: 0.6,
        status: ProcessStatus.pending,
        icon: Icons.shopping_cart_outlined,
      ),
    ];
  }

  /// 获取待办事项数量
  static int getTodoCount() {
    return getTodoList().length;
  }
}