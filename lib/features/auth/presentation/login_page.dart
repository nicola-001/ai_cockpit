import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_colors.dart';
import '../data/auth_service.dart';

/// 手机号验证码登录/注册页面（飞书风格）
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  final FocusNode _phoneFocusNode = FocusNode();
  final FocusNode _codeFocusNode = FocusNode();

  bool _isPhoneValid = false;
  bool _agreedToTerms = false;
  int _countdown = 0;
  Timer? _timer;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _phoneController.addListener(_validatePhone);
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _codeController.dispose();
    _phoneFocusNode.dispose();
    _codeFocusNode.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _validatePhone() {
    final phone = _phoneController.text;
    final isValid = RegExp(r'^1[3-9]\d{9}$').hasMatch(phone);
    if (isValid != _isPhoneValid) {
      setState(() => _isPhoneValid = isValid);
    }
  }

  Future<void> _sendCode() async {
    if (!_isPhoneValid || _countdown > 0) return;

    if (!_agreedToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('请先阅读并同意用户协议和隐私政策'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    HapticFeedback.lightImpact();

    setState(() => _isLoading = true);

    final success = await AuthService.instance.sendVerificationCode(
      _phoneController.text,
    );

    setState(() => _isLoading = false);

    if (!success) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('发送验证码失败，请稍后重试'),
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return;
    }

    setState(() => _countdown = 60);

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown > 0) {
        setState(() => _countdown--);
      } else {
        timer.cancel();
      }
    });

    _codeFocusNode.requestFocus();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('验证码已发送'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _login() async {
    if (!_isPhoneValid || _codeController.text.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('请输入正确的手机号和验证码'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (!_agreedToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('请先阅读并同意用户协议和隐私政策'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    HapticFeedback.lightImpact();

    setState(() => _isLoading = true);

    final success = await AuthService.instance.loginWithCode(
      _phoneController.text,
      _codeController.text,
    );

    setState(() => _isLoading = false);

    if (!success) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('验证码错误或已过期'),
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return;
    }

    if (mounted) {
      Navigator.of(context).pushReplacementNamed('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 80),

                    // Logo（居中显示）
                    _buildLogo(),
                    const SizedBox(height: 80),

                    // 手机号输入
                    _buildPhoneInput(),
                    const SizedBox(height: 16),

                    // 验证码输入
                    _buildCodeInput(),
                    const SizedBox(height: 24),

                    // 用户协议
                    _buildAgreement(),
                    const SizedBox(height: 32),

                    // 登录按钮
                    _buildLoginButton(),
                    SizedBox(height: 24 + bottomPadding),
                  ],
                ),
              ),
            ),

            // 加载遮罩
            if (_isLoading)
              Container(
                color: Colors.black12,
                child: const Center(
                  child: CircularProgressIndicator(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Center(
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1890FF), Color(0xFF096DD9)],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1890FF).withValues(alpha: 0.25),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(
              Icons.anchor,
              color: Colors.white,
              size: 40,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'AI驾驶舱',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1F2329),
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhoneInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '手机号',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF1F2329),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0xFFF7F8FA),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              const SizedBox(width: 16),
              const Text(
                '+86',
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF1F2329),
                  fontWeight: FontWeight.w500,
                ),
              ),
              Container(
                width: 1,
                height: 20,
                margin: const EdgeInsets.symmetric(horizontal: 12),
                color: const Color(0xFFE3E5E8),
              ),
              Expanded(
                child: TextField(
                  controller: _phoneController,
                  focusNode: _phoneFocusNode,
                  keyboardType: TextInputType.phone,
                  maxLength: 11,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF1F2329),
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    hintText: '请输入手机号',
                    hintStyle: const TextStyle(
                      fontSize: 16,
                      color: Color(0xFFBBBFC4),
                    ),
                    border: InputBorder.none,
                    counterText: '',
                    suffixIcon: _phoneController.text.isNotEmpty
                        ? GestureDetector(
                            onTap: () {
                              _phoneController.clear();
                              setState(() => _isPhoneValid = false);
                            },
                            child: const Icon(
                              Icons.cancel,
                              color: Color(0xFFBBBFC4),
                              size: 20,
                            ),
                          )
                        : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCodeInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '验证码',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF1F2329),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0xFFF7F8FA),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: TextField(
                    controller: _codeController,
                    focusNode: _codeFocusNode,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Color(0xFF1F2329),
                      fontWeight: FontWeight.w500,
                      letterSpacing: 4,
                    ),
                    decoration: const InputDecoration(
                      hintText: '请输入验证码',
                      hintStyle: TextStyle(
                        fontSize: 16,
                        color: Color(0xFFBBBFC4),
                        letterSpacing: 0,
                      ),
                      border: InputBorder.none,
                      counterText: '',
                    ),
                  ),
                ),
              ),
              Container(
                width: 1,
                height: 20,
                color: const Color(0xFFE3E5E8),
              ),
              GestureDetector(
                onTap: _countdown > 0 || !_isPhoneValid ? null : _sendCode,
                child: Container(
                  width: 100,
                  height: 48,
                  alignment: Alignment.center,
                  child: Text(
                    _countdown > 0 ? '${_countdown}s' : '获取验证码',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: _countdown > 0 || !_isPhoneValid
                          ? const Color(0xFFBBBFC4)
                          : AppColors.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAgreement() {
    return GestureDetector(
      onTap: () {
        setState(() => _agreedToTerms = !_agreedToTerms);
      },
      behavior: HitTestBehavior.opaque,
      child: Row(
        children: [
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: _agreedToTerms ? AppColors.primary : Colors.white,
              border: Border.all(
                color: _agreedToTerms
                    ? AppColors.primary
                    : const Color(0xFFE3E5E8),
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(3),
            ),
            child: _agreedToTerms
                ? const Icon(
                    Icons.check,
                    size: 12,
                    color: Colors.white,
                  )
                : null,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Wrap(
              children: [
                const Text(
                  '我已阅读并同意',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF8F959E),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    // TODO: 打开用户协议
                  },
                  child: const Text(
                    '《用户协议》',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const Text(
                  '和',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF8F959E),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    // TODO: 打开隐私政策
                  },
                  child: const Text(
                    '《隐私政策》',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginButton() {
    final canLogin = _isPhoneValid &&
        _codeController.text.length == 6 &&
        _agreedToTerms;

    return GestureDetector(
      onTap: canLogin ? _login : null,
      child: Container(
        width: double.infinity,
        height: 48,
        decoration: BoxDecoration(
          color: canLogin ? AppColors.primary : const Color(0xFFE3E5E8),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(
            '登录',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: canLogin ? Colors.white : const Color(0xFFBBBFC4),
            ),
          ),
        ),
      ),
    );
  }
}