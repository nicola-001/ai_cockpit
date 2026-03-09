import 'dart:async';

/// 认证服务
/// 负责管理用户登录状态、发送验证码、登录/注册等功能
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  bool _isLoggedIn = false;
  String? _phoneNumber;
  String? _token;

  /// 是否已登录
  bool get isLoggedIn => _isLoggedIn;

  /// 当前登录的手机号
  String? get phoneNumber => _phoneNumber;

  /// 发送验证码
  /// 返回是否发送成功
  Future<bool> sendVerificationCode(String phone) async {
    // 验证手机号格式
    if (!RegExp(r'^1[3-9]\d{9}$').hasMatch(phone)) {
      return false;
    }

    // 模拟网络请求
    await Future.delayed(const Duration(seconds: 1));

    // TODO: 实际项目中应该调用后端API发送验证码
    // final response = await http.post(
    //   Uri.parse('https://api.example.com/auth/send-code'),
    //   body: {'phone': phone},
    // );

    return true;
  }

  /// 验证码登录/注册
  /// 返回是否登录成功
  Future<bool> loginWithCode(String phone, String code) async {
    // 验证手机号和验证码格式
    if (!RegExp(r'^1[3-9]\d{9}$').hasMatch(phone)) {
      return false;
    }
    if (code.length != 6) {
      return false;
    }

    // 模拟网络请求
    await Future.delayed(const Duration(seconds: 2));

    // TODO: 实际项目中应该调用后端API验证验证码并登录
    // final response = await http.post(
    //   Uri.parse('https://api.example.com/auth/login'),
    //   body: {'phone': phone, 'code': code},
    // );
    //
    // if (response.statusCode == 200) {
    //   final data = json.decode(response.body);
    //   _token = data['token'];
    //   _phoneNumber = phone;
    //   _isLoggedIn = true;
    //
    //   // 保存token到本地存储
    //   await _saveToken(_token!);
    //
    //   return true;
    // }

    // 模拟登录成功
    _phoneNumber = phone;
    _isLoggedIn = true;
    _token = 'mock_token_${DateTime.now().millisecondsSinceEpoch}';

    return true;
  }

  /// 退出登录
  Future<void> logout() async {
    _isLoggedIn = false;
    _phoneNumber = null;
    _token = null;

    // TODO: 清除本地存储的token
    // await _clearToken();
  }

  /// 检查登录状态
  /// 应用启动时调用，从本地存储恢复登录状态
  Future<bool> checkLoginStatus() async {
    // TODO: 从本地存储读取token
    // final token = await _loadToken();
    // if (token != null) {
    //   // 验证token是否有效
    //   final isValid = await _verifyToken(token);
    //   if (isValid) {
    //     _token = token;
    //     _isLoggedIn = true;
    //     return true;
    //   }
    // }

    return false;
  }
}