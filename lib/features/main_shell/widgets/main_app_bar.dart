import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_colors.dart';

/// 全局顶部导航栏（元宝风格）
/// - 左：历史记录按钮 / 摄像头分类按钮（监控页面）/ 不显示（其他页面）
/// - 中：「AI驾驶舱」标题居中
/// - 右：消息通知（带红点）
class MainAppBar extends StatelessWidget implements PreferredSizeWidget {
  const MainAppBar({
    super.key,
    this.hasNewMessage = false,
    this.onHistoryTap,
    this.onNotificationTap,
    this.onNewChatTap,
    this.showCategoryButton = false,
    this.showLeftButton = true,
    this.onCategoryTap,
  });

  final bool hasNewMessage;
  final VoidCallback? onHistoryTap;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onNewChatTap;
  final bool showCategoryButton;
  final bool showLeftButton;
  final VoidCallback? onCategoryTap;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Container(
        height: preferredSize.height + topPadding,
        padding: EdgeInsets.only(top: topPadding),
        color: AppColors.surface,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // ── 中央：标题 ──────────────────────────────
              const _CenterTitle(),

              // ── 左：历史记录 / 摄像头分类 ────────────────
              if (showLeftButton)
                Positioned(
                  left: 0,
                  child: _AppBarIconButton(
                    icon: showCategoryButton ? Icons.category_outlined : Icons.history,
                    onTap: showCategoryButton ? onCategoryTap : onHistoryTap,
                  ),
                ),

              // ── 右：铃铛 + 用户头像 ──────────────────────────
              Positioned(
                right: 0,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _NotificationButton(
                      hasNewMessage: hasNewMessage,
                      onTap: onNotificationTap,
                    ),
                    const SizedBox(width: 8),
                    const _UserAvatar(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── 居中标题 ──────────────────────────────────────────
class _CenterTitle extends StatelessWidget {
  const _CenterTitle();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 小 Logo
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1890FF), Color(0xFF096DD9)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(6),
          ),
          child: const Icon(Icons.anchor, color: Colors.white, size: 14),
        ),
        const SizedBox(width: 6),
        const Text(
          'AI驾驶舱',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }
}

// ─── 通用图标按钮 ──────────────────────────────────────
class _AppBarIconButton extends StatelessWidget {
  const _AppBarIconButton({required this.icon, this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap?.call();
      },
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 44,
        height: 56,
        child: Center(
          child: Icon(icon, size: 22, color: AppColors.textPrimary),
        ),
      ),
    );
  }
}

// ─── 消息通知按钮（带红点） ────────────────────────────
class _NotificationButton extends StatelessWidget {
  const _NotificationButton({required this.hasNewMessage, this.onTap});

  final bool hasNewMessage;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap?.call();
      },
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 44,
        height: 56,
        child: Center(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(
                Icons.notifications_outlined,
                size: 22,
                color: AppColors.textPrimary,
              ),
              if (hasNewMessage)
                Positioned(
                  top: -3,
                  right: -3,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: AppColors.error,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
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

// ─── 用户头像 ──────────────────────────────────────────
class _UserAvatar extends StatelessWidget {
  const _UserAvatar();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        Navigator.of(context).pushNamed('/user-profile');
      },
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 32,
        height: 32,
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1890FF), Color(0xFF096DD9)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: Text(
            '张',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}