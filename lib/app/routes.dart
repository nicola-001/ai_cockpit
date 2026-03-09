import 'package:flutter/material.dart';

import '../features/auth/presentation/login_page.dart';
import '../features/auth/presentation/splash_page.dart';
import '../features/dispatch_center/presentation/dispatch_center_page.dart';
import '../features/gate_management/presentation/gate_management_page.dart';
import '../features/main_shell/main_shell_page.dart';
import '../features/main_shell/presentation/tab_bar_edit_page.dart';
import '../features/monitor/presentation/monitor_page.dart';
import '../features/more/presentation/more_edit_page.dart';
import '../features/oa_office/presentation/oa_office_page.dart';
import '../features/user/presentation/user_profile_page.dart';
import '../features/webview/presentation/webview_page.dart';
import '../features/yard_management/presentation/yard_management_page.dart';

class AppRoutes {
  AppRoutes._();

  static const String splash = '/splash';
  static const String login = '/login';
  static const String home = '/';
  static const String userProfile = '/user-profile';
  static const String webview = '/webview';
  static const String oaOffice = '/oa-office';
  static const String monitor = '/monitor';
  static const String yardManagement = '/yard-management';
  static const String gateManagement = '/gate-management';
  static const String dispatchCenter = '/dispatch-center';
  static const String moreEdit = '/more-edit';
  static const String tabBarEdit = '/tab-bar-edit';

  static final Map<String, WidgetBuilder> routes = {
    splash: (_) => const SplashPage(),
    login: (_) => const LoginPage(),
    home: (_) => const MainShellPage(),
    userProfile: (_) => const UserProfilePage(),
    oaOffice: (_) => const OaOfficePage(),
    monitor: (_) => const MonitorPage(showAppBar: true),
    yardManagement: (_) => const YardManagementPage(),
    gateManagement: (_) => const GateManagementPage(),
    dispatchCenter: (_) => const DispatchCenterPage(),
    moreEdit: (_) => const MoreEditPage(),
    tabBarEdit: (_) => const TabBarEditPage(),
  };

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    if (settings.name == webview) {
      final args = settings.arguments as Map<String, String>?;
      if (args != null) {
        return MaterialPageRoute(
          builder: (_) => WebViewPage(
            url: args['url'] ?? '',
            title: args['title'] ?? '网页',
          ),
        );
      }
    }
    return null;
  }
}