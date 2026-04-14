import 'package:flutter_riverpod/flutter_riverpod.dart';

/// ProviderObserver 实现
/// 监听所有 Provider 的生命周期事件，打印调试日志
/// 在学习阶段非常有用，可以清晰看到状态何时变化
class LoggingObserver extends ProviderObserver {
  /// Provider 被创建时调用
  @override
  void didAddProvider(
    ProviderBase<Object?> provider,
    Object? value,
    ProviderContainer container,
  ) {
    print(
      '🟢 [Riverpod] Provider 已创建: ${provider.name ?? provider.runtimeType}\n'
      '   初始值: $value',
    );
  }

  /// Provider 的值发生变化时调用
  @override
  void didUpdateProvider(
    ProviderBase<Object?> provider,
    Object? previousValue,
    Object? newValue,
    ProviderContainer container,
  ) {
    print(
      '🔄 [Riverpod] Provider 已更新: ${provider.name ?? provider.runtimeType}\n'
      '   旧值: $previousValue\n'
      '   新值: $newValue',
    );
  }

  /// Provider 被销毁时调用
  @override
  void didDisposeProvider(
    ProviderBase<Object?> provider,
    ProviderContainer container,
  ) {
    print(
      '🔴 [Riverpod] Provider 已销毁: ${provider.name ?? provider.runtimeType}',
    );
  }

  /// Provider 发生错误时调用
  @override
  void providerDidFail(
    ProviderBase<Object?> provider,
    Object error,
    StackTrace stackTrace,
    ProviderContainer container,
  ) {
    print(
      '❌ [Riverpod] Provider 发生错误: ${provider.name ?? provider.runtimeType}\n'
      '   错误: $error',
    );
  }
}
