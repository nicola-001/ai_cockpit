import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_colors.dart';

/// AI 对话首页（元宝风格）
/// 布局：欢迎区 → 快捷指令卡片 → 底部固定输入栏
class AiChatPage extends StatefulWidget {
  const AiChatPage({super.key, this.scaffoldKey});

  final GlobalKey<ScaffoldState>? scaffoldKey;

  @override
  State<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends State<AiChatPage> {
  final TextEditingController _inputController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  bool _isInputFocused = false;
  final List<_ChatMessage> _messages = [];
  final List<_ChatHistory> _histories = [];
  String? _currentHistoryId;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    setState(() {
      _isInputFocused = _focusNode.hasFocus;
    });
  }

  void _sendMessage() {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      // 添加用户消息
      _messages.add(_ChatMessage(text: text, isUser: true));
      // 模拟AI回复
      _messages.add(_ChatMessage(
        text: '你好！我是AI驾驶舱助手，很高兴为你服务。你的问题是："$text"，我已经收到了。',
        isUser: false,
      ));
    });

    _inputController.clear();

    // 保存到历史记录（只在第一条消息时创建新历史）
    _saveToHistory();

    // 滚动到底部
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _saveToHistory() {
    if (_currentHistoryId == null && _messages.isNotEmpty) {
      // 创建新的历史记录
      final historyId = DateTime.now().millisecondsSinceEpoch.toString();
      final firstUserMessage = _messages.firstWhere((m) => m.isUser).text;
      final title = firstUserMessage.length > 20
          ? '${firstUserMessage.substring(0, 20)}...'
          : firstUserMessage;

      setState(() {
        _currentHistoryId = historyId;
        _histories.insert(
          0,
          _ChatHistory(
            id: historyId,
            title: title,
            messages: List.from(_messages),
            timestamp: DateTime.now(),
          ),
        );
      });
    } else if (_currentHistoryId != null) {
      // 更新现有历史记录
      final index = _histories.indexWhere((h) => h.id == _currentHistoryId);
      if (index != -1) {
        setState(() {
          _histories[index] = _ChatHistory(
            id: _currentHistoryId!,
            title: _histories[index].title,
            messages: List.from(_messages),
            timestamp: _histories[index].timestamp,
          );
        });
      }
    }
  }

  void _loadHistory(_ChatHistory history) {
    setState(() {
      _messages.clear();
      _messages.addAll(history.messages);
      _currentHistoryId = history.id;
    });
    Navigator.pop(context); // 关闭抽屉
  }

  void _startNewChat() {
    setState(() {
      _messages.clear();
      _currentHistoryId = null;
    });
    if (_focusNode.hasFocus) {
      _focusNode.unfocus();
    }
    Navigator.pop(context); // 关闭抽屉
  }

  void _deleteHistory(String historyId) {
    setState(() {
      _histories.removeWhere((h) => h.id == historyId);
      if (_currentHistoryId == historyId) {
        _messages.clear();
        _currentHistoryId = null;
      }
    });
  }

  void _clearMessages() {
    setState(() {
      _messages.clear();
      _currentHistoryId = null;
    });
    // 清空消息后，自动让输入框失去焦点
    if (_focusNode.hasFocus) {
      _focusNode.unfocus();
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // ── 快捷指令数据 ──────────────────────────────────────
  static const List<_QuickAction> _quickActions = [
    _QuickAction(
      icon: Icons.videocam_outlined,
      color: Color(0xFF1890FF),
      bgColor: Color(0xFFE6F4FF),
      title: '监控快查',
      subtitle: '查看泊位/堆场实时画面',
    ),
    _QuickAction(
      icon: Icons.bar_chart_outlined,
      color: Color(0xFF722ED1),
      bgColor: Color(0xFFF5EEFF),
      title: '数据报表',
      subtitle: '今日吞吐量、设备状态',
    ),
    _QuickAction(
      icon: Icons.task_alt_outlined,
      color: Color(0xFF13C2C2),
      bgColor: Color(0xFFE6FFFB),
      title: '待办审批',
      subtitle: '查看我的待处理事项',
    ),
    _QuickAction(
      icon: Icons.apps_outlined,
      color: Color(0xFFFA8C16),
      bgColor: Color(0xFFFFF7E6),
      title: '应用导航',
      subtitle: '快速打开业务小程序',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    // 判断是否显示欢迎区：没有焦点且没有消息
    final showWelcome = !_isInputFocused && _messages.isEmpty;

    return Scaffold(
      key: widget.scaffoldKey,
      backgroundColor: AppColors.surface,
      // 添加左侧抽屉
      drawer: _HistoryDrawer(
        histories: _histories,
        currentHistoryId: _currentHistoryId,
        onLoadHistory: _loadHistory,
        onStartNewChat: _startNewChat,
        onDeleteHistory: _deleteHistory,
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        // 点击空白区域时，如果输入框为空则让输入框失去焦点
        onTap: () {
          if (_focusNode.hasFocus && _inputController.text.isEmpty) {
            _focusNode.unfocus();
          }
        },
        child: Column(
          children: [
            // ── 可滚动内容区 ───────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // 欢迎区（根据状态显示/隐藏）
                    if (showWelcome) ...[
                      _WelcomeSection(),
                      const SizedBox(height: 28),
                      // 快捷指令标题
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          '快捷指令',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // 快捷指令卡片（横向滚动）

                      _QuickActionRow(actions: _quickActions),
                      const SizedBox(height: 24),
                    ],

                    // 对话消息列表
                    if (_messages.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 20,
                        ),
                        child: Column(
                          children: [
                            // 清空按钮
                            Align(
                              alignment: Alignment.centerRight,
                              child: GestureDetector(
                                onTap: _clearMessages,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF5F7FA),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: const [
                                      Icon(
                                        Icons.delete_outline,
                                        size: 16,
                                        color: AppColors.textSecondary,
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        '清空对话',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            // 消息列表
                            ..._messages
                                .map((msg) => _ChatBubble(message: msg)),
                          ],
                        ),
                      ),

                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),

            // ── 底部固定输入栏 ─────────────────────────────
            _ChatInputBar(
              controller: _inputController,
              focusNode: _focusNode,
              onSend: _sendMessage,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── 欢迎区 ──────────────────────────────────────────────
class _WelcomeSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 40, 20, 40),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFEAF4FF), Color(0xFFF0F9FF), Color(0xFFFFFFFF)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        children: [
          // AI Logo
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1890FF), Color(0xFF096DD9)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1890FF).withValues(alpha: 0.35),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(
              Icons.anchor,
              color: Colors.white,
              size: 36,
            ),
          ),
          const SizedBox(height: 20),
          // 问候语
          const Text(
            '你好，我是 AI 驾驶舱助手',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '港口业务、监控调度、数据分析，一问即答',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ─── 快捷指令横向卡片行 ───────────────────────────────────
class _QuickActionRow extends StatelessWidget {
  const _QuickActionRow({required this.actions});

  final List<_QuickAction> actions;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 108,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        physics: const BouncingScrollPhysics(),
        itemCount: actions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) =>
            _QuickActionCard(action: actions[index]),
      ),
    );
  }
}

// ─── 单个快捷指令卡片 ─────────────────────────────────────
class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({required this.action});

  final _QuickAction action;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => HapticFeedback.lightImpact(),
      child: Container(
        width: 140,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFF0F0F0), width: 1),
          boxShadow: const [
            BoxShadow(
              color: Color(0x08000000),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // 图标
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: action.bgColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(action.icon, size: 20, color: action.color),
            ),
            // 文字
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  action.title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  action.subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textHint,
                    height: 1.3,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── 对话气泡 ─────────────────────────────────────────────
class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.message});

  final _ChatMessage message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment:
            message.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!message.isUser) ...[
            // AI头像
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1890FF), Color(0xFF096DD9)],
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.anchor,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 8),
          ],
          // 消息内容
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: message.isUser
                    ? AppColors.primary
                    : const Color(0xFFF5F7FA),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                message.text,
                style: TextStyle(
                  fontSize: 15,
                  color: message.isUser
                      ? Colors.white
                      : AppColors.textPrimary,
                  height: 1.5,
                ),
              ),
            ),
          ),
          if (message.isUser) ...[
            const SizedBox(width: 8),
            // 用户头像
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: const Color(0xFFE6F4FF),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.person_outline,
                color: AppColors.primary,
                size: 18,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─── 底部输入栏 ───────────────────────────────────────────
class _ChatInputBar extends StatefulWidget {
  const _ChatInputBar({
    required this.controller,
    required this.focusNode,
    required this.onSend,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSend;

  @override
  State<_ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<_ChatInputBar> {
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    final hasText = widget.controller.text.isNotEmpty;
    if (hasText != _hasText) {
      setState(() => _hasText = hasText);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(12, 10, 12, 10 + bottomPadding),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(color: Color(0xFFF0F0F0), width: 0.5),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // 附件按钮
          _InputActionBtn(
            icon: Icons.add_circle_outline_rounded,
            onTap: () {},
          ),
          const SizedBox(width: 8),

          // 输入框
          Expanded(
            child: Container(
              constraints: const BoxConstraints(maxHeight: 120),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F7FA),
                borderRadius: BorderRadius.circular(22),
              ),
              child: TextField(
                controller: widget.controller,
                focusNode: widget.focusNode,
                maxLines: null,
                textInputAction: TextInputAction.newline,
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.textPrimary,
                  height: 1.4,
                ),
                decoration: const InputDecoration(
                  hintText: '输入你的问题…',
                  hintStyle: TextStyle(
                    fontSize: 15,
                    color: AppColors.textHint,
                  ),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  border: InputBorder.none,
                  isDense: true,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),

          // 语音 / 发送按钮（有文字时变发送）
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            transitionBuilder: (child, animation) => ScaleTransition(
              scale: animation,
              child: child,
            ),
            child: _hasText
                ? _SendButton(
                    key: const ValueKey('send'),
                    onTap: () {
                      widget.onSend();
                      HapticFeedback.lightImpact();
                    },
                  )
                : _InputActionBtn(
                    key: const ValueKey('mic'),
                    icon: Icons.mic_none_rounded,
                    onTap: () {},
                  ),
          ),
        ],
      ),
    );
  }
}

// ─── 输入栏功能小图标 ─────────────────────────────────────
class _InputActionBtn extends StatelessWidget {
  const _InputActionBtn({super.key, required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 36,
        height: 36,
        child: Center(
          child: Icon(icon, size: 26, color: AppColors.textSecondary),
        ),
      ),
    );
  }
}

// ─── 发送按钮 ─────────────────────────────────────────────
class _SendButton extends StatelessWidget {
  const _SendButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: const BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.arrow_upward_rounded,
          color: Colors.white,
          size: 20,
        ),
      ),
    );
  }
}

// ─── 快捷指令数据模型 ─────────────────────────────────────
class _QuickAction {
  const _QuickAction({
    required this.icon,
    required this.color,
    required this.bgColor,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color color;
  final Color bgColor;
  final String title;
  final String subtitle;
}

// ─── 对话消息数据模型 ─────────────────────────────────────
class _ChatMessage {
  const _ChatMessage({
    required this.text,
    required this.isUser,
  });

  final String text;
  final bool isUser;
}

// ─── 历史记录数据模型 ─────────────────────────────────────
class _ChatHistory {
  const _ChatHistory({
    required this.id,
    required this.title,
    required this.messages,
    required this.timestamp,
  });

  final String id;
  final String title;
  final List<_ChatMessage> messages;
  final DateTime timestamp;
}

// ─── 历史记录抽屉 ─────────────────────────────────────────
class _HistoryDrawer extends StatelessWidget {
  const _HistoryDrawer({
    required this.histories,
    required this.currentHistoryId,
    required this.onLoadHistory,
    required this.onStartNewChat,
    required this.onDeleteHistory,
  });

  final List<_ChatHistory> histories;
  final String? currentHistoryId;
  final Function(_ChatHistory) onLoadHistory;
  final VoidCallback onStartNewChat;
  final Function(String) onDeleteHistory;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.surface,
      child: SafeArea(
        child: Column(
          children: [
            // 抽屉头部
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1890FF), Color(0xFF096DD9)],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.anchor,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    '对话历史',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  // 新建对话按钮
                  GestureDetector(
                    onTap: onStartNewChat,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.add,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFF0F0F0)),
            // 历史记录列表
            Expanded(
              child: histories.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(
                            Icons.chat_bubble_outline,
                            size: 48,
                            color: AppColors.textHint,
                          ),
                          SizedBox(height: 12),
                          Text(
                            '暂无历史记录',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.textHint,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: histories.length,
                      itemBuilder: (context, index) {
                        final history = histories[index];
                        final isActive = history.id == currentHistoryId;
                        return _HistoryItem(
                          history: history,
                          isActive: isActive,
                          onTap: () => onLoadHistory(history),
                          onDelete: () => onDeleteHistory(history.id),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── 历史记录项 ───────────────────────────────────────────
class _HistoryItem extends StatelessWidget {
  const _HistoryItem({
    required this.history,
    required this.isActive,
    required this.onTap,
    required this.onDelete,
  });

  final _ChatHistory history;
  final bool isActive;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);

    if (diff.inMinutes < 1) {
      return '刚刚';
    } else if (diff.inHours < 1) {
      return '${diff.inMinutes}分钟前';
    } else if (diff.inDays < 1) {
      return '${diff.inHours}小时前';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}天前';
    } else {
      return '${time.month}月${time.day}日';
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFE6F4FF) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            // 图标
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: isActive
                    ? AppColors.primary.withValues(alpha: 0.1)
                    : const Color(0xFFF5F7FA),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.chat_bubble_outline,
                size: 18,
                color: isActive ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 12),
            // 标题和时间
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    history.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                      color: isActive
                          ? AppColors.primary
                          : AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatTime(history.timestamp),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textHint,
                    ),
                  ),
                ],
              ),
            ),
            // 删除按钮
            GestureDetector(
              onTap: onDelete,
              child: Container(
                padding: const EdgeInsets.all(6),
                child: const Icon(
                  Icons.delete_outline,
                  size: 18,
                  color: AppColors.textHint,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}