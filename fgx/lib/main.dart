import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'providers/logging_observer.dart';

/// 应用入口
/// ProviderScope 是整个 Riverpod 的根，必须包裹在最外层
/// observers 用于监听所有 Provider 的状态变化，方便调试
void main() {
  runApp(
    ProviderScope(
      observers: [LoggingObserver()],
      child: const MyApp(),
    ),
  );
}
