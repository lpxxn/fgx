import 'package:flutter/material.dart';

/// 代码生成说明页
/// 展示使用 @riverpod 注解（riverpod_annotation + build_runner）的写法
/// 对比手写 Provider 和代码生成 Provider 的异同
class CodeGenPage extends StatelessWidget {
  const CodeGenPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('第四阶段：代码生成'),
        backgroundColor: colorScheme.inversePrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 概述
          _buildOverviewCard(colorScheme),
          const SizedBox(height: 16),

          // 安装依赖
          _buildDepsCard(colorScheme),
          const SizedBox(height: 16),

          // 对比：手写 vs 代码生成
          _buildComparisonSection(context, colorScheme),
          const SizedBox(height: 16),

          // @riverpod 注解示例
          _buildAnnotationExamples(context, colorScheme),
          const SizedBox(height: 16),

          // build_runner 命令说明
          _buildCommandCard(colorScheme),
          const SizedBox(height: 16),

          // 总结
          _buildSummaryCard(colorScheme),
        ],
      ),
    );
  }

  Widget _buildOverviewCard(ColorScheme colorScheme) {
    return Card(
      color: colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_fix_high, color: colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  '代码生成（riverpod_generator）',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              '使用 @riverpod 注解 + build_runner 自动生成 Provider 代码：\n\n'
              '• 减少样板代码（boilerplate）\n'
              '• 更好的 IDE 自动完成\n'
              '• 类型安全，编译时检查\n'
              '• 官方推荐的写法（Riverpod 2.x+）',
              style: TextStyle(fontSize: 13, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDepsCard(ColorScheme colorScheme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '安装依赖',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            _CodeBlock(code: '''
# pubspec.yaml
dependencies:
  flutter_riverpod: ^2.6.1
  riverpod_annotation: ^2.3.5

dev_dependencies:
  riverpod_generator: ^2.4.3
  build_runner: ^2.4.13
  # 可选：lint 插件
  custom_lint: ^0.7.5
  riverpod_lint: ^2.3.13'''),
          ],
        ),
      ),
    );
  }

  Widget _buildComparisonSection(BuildContext context, ColorScheme colorScheme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '手写 vs 代码生成对比',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),

            // 手写版本
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.orange.withValues(alpha: 0.5)),
              ),
              child: const Text(
                '手写 Provider',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.orange,
                ),
              ),
            ),
            const SizedBox(height: 8),
            _CodeBlock(code: '''
// 手写：需要自己写完整的 Notifier 和 Provider
class TodoNotifier extends Notifier<List<String>> {
  @override
  List<String> build() => [];

  void add(String item) => state = [...state, item];
  void remove(int index) {
    final list = List.of(state);
    list.removeAt(index);
    state = list;
  }
}

final todoProvider = NotifierProvider<TodoNotifier, List<String>>(
  TodoNotifier.new,
);'''),
            const SizedBox(height: 12),

            // 代码生成版本
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.green.withValues(alpha: 0.5)),
              ),
              child: const Text(
                '代码生成 Provider（@riverpod）',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ),
            const SizedBox(height: 8),
            _CodeBlock(code: '''
// todo.dart - 只需写这些（part 指令引用生成的文件）
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'todo.g.dart'; // build_runner 生成此文件

// @riverpod 注解 → 生成 todoProvider
@riverpod
class Todo extends _\$Todo {
  @override
  List<String> build() => [];

  void add(String item) => state = [...state, item];
  void remove(int index) {
    final list = List.of(state);
    list.removeAt(index);
    state = list;
  }
}

// 使用方式完全相同：
// ref.watch(todoProvider)
// ref.read(todoProvider.notifier).add("新任务")'''),
          ],
        ),
      ),
    );
  }

  Widget _buildAnnotationExamples(BuildContext context, ColorScheme colorScheme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '常用注解示例',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),

            // @riverpod（默认 autoDispose）
            const _SectionLabel(
              label: '@riverpod（默认 autoDispose: true）',
              color: Colors.blue,
            ),
            const SizedBox(height: 6),
            _CodeBlock(code: '''
// 普通 Provider（函数形式）
@riverpod
String greeting(GreetingRef ref) => 'Hello, Riverpod!';
// 生成：final greetingProvider = Provider.autoDispose(...)

// FutureProvider（async 函数）
@riverpod
Future<List<User>> users(UsersRef ref) async {
  return await fetchUsers();
}
// 生成：final usersProvider = FutureProvider.autoDispose(...)

// StreamProvider（Stream 函数）
@riverpod
Stream<int> ticker(TickerRef ref) async* {
  for (var i = 0; ; i++) {
    yield i;
    await Future.delayed(const Duration(seconds: 1));
  }
}'''),
            const SizedBox(height: 12),

            // @Riverpod(keepAlive: true)
            const _SectionLabel(
              label: '@Riverpod(keepAlive: true)（不自动销毁）',
              color: Colors.purple,
            ),
            const SizedBox(height: 6),
            _CodeBlock(code: '''
// keepAlive: true → 不使用 autoDispose，全局保持
@Riverpod(keepAlive: true)
String appConfig(AppConfigRef ref) => 'production';
// 生成：final appConfigProvider = Provider(...)  // 无 autoDispose

// 全局用户状态（整个 App 生命周期保持）
@Riverpod(keepAlive: true)
class UserSession extends _\$UserSession {
  @override
  User? build() => null;

  void login(User user) => state = user;
  void logout() => state = null;
}'''),
            const SizedBox(height: 12),

            // family
            const _SectionLabel(
              label: 'family（带参数的 Provider）',
              color: Colors.teal,
            ),
            const SizedBox(height: 6),
            _CodeBlock(code: '''
// 带参数的 Provider（相当于 .family）
@riverpod
Future<UserDetail> userDetail(UserDetailRef ref, int userId) async {
  return await fetchUser(userId);
}
// 生成：final userDetailProvider =
//         FutureProvider.autoDispose.family<UserDetail, int>(...)

// 使用：
// ref.watch(userDetailProvider(42))'''),
          ],
        ),
      ),
    );
  }

  Widget _buildCommandCard(ColorScheme colorScheme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.terminal, color: colorScheme.primary),
                const SizedBox(width: 8),
                const Text(
                  '运行 build_runner 命令',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 12),

            const Text(
              '生成代码（一次性）：',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            _CodeBlock(
              code: 'dart run build_runner build',
              bgColor: Colors.black,
            ),
            const SizedBox(height: 8),

            const Text(
              '监听文件变化，自动生成（开发时推荐）：',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            _CodeBlock(
              code: 'dart run build_runner watch',
              bgColor: Colors.black,
            ),
            const SizedBox(height: 8),

            const Text(
              '清理并重新生成（解决冲突时使用）：',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            _CodeBlock(
              code: 'dart run build_runner build --delete-conflicting-outputs',
              bgColor: Colors.black,
            ),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.amber.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.amber.withValues(alpha: 0.5)),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, size: 16, color: Colors.amber),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '生成的 .g.dart 文件应提交到版本控制，\n'
                      '或添加到 .gitignore（根据团队规范决定）。\n'
                      '本项目为学习 Demo，未启用 build_runner，\n'
                      '手写 Provider 以便直接理解代码结构。',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(ColorScheme colorScheme) {
    return Card(
      color: colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.compare_arrows, color: colorScheme.secondary),
                const SizedBox(width: 8),
                Text(
                  '手写 vs 代码生成：如何选择？',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.secondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              '✅ 使用代码生成（推荐）：\n'
              '   • 新项目（从一开始就设置好 build_runner）\n'
              '   • 大型团队项目（统一代码风格）\n'
              '   • 需要 IDE 更好的支持和跳转\n\n'
              '📝 使用手写 Provider：\n'
              '   • 学习 Riverpod 原理（本 Demo 的选择）\n'
              '   • 小型项目或快速原型\n'
              '   • 不想引入额外的代码生成工具链\n\n'
              '⚡ 两者功能完全相同，只是写法不同。\n'
              '   代码生成是语法糖，最终产物是标准的 Provider。',
              style: TextStyle(fontSize: 13, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}

// ===== 辅助组件 =====

class _CodeBlock extends StatelessWidget {
  final String code;
  final Color bgColor;

  const _CodeBlock({
    required this.code,
    this.bgColor = const Color(0xFF1E1E2E),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Text(
          code,
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 12,
            color: Color(0xFFCDD6F4),
            height: 1.5,
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  final Color color;

  const _SectionLabel({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 12,
          color: color,
        ),
      ),
    );
  }
}
