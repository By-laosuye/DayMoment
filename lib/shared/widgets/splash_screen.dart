import 'dart:async';

import 'package:flutter/material.dart';

/// 启动页：展示用户设计的启动背景图，短暂延时后进入主界面。
/// 用于覆盖 Android 12+ 系统接管原生 splash 的情况，
/// 保证冷启动时一定能看到完整的品牌启动图。
class SplashScreen extends StatefulWidget {
  final Widget child;
  const SplashScreen({super.key, required this.child});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _show = true;

  @override
  void initState() {
    super.initState();
    Timer(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _show = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_show) return widget.child;
    return Material(
      color: const Color(0xFFFCF7F0),
      child: SizedBox.expand(
        child: Image.asset(
          'assets/images/splash.png',
          fit: BoxFit.cover,
          gaplessPlayback: true,
        ),
      ),
    );
  }
}
