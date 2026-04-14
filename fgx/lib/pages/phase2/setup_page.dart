import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 最简单的 Provider：返回一个欢迎消息字符串
/// Provider<T> 用于提供只读的、不可变的值
final welcomeMessageProvider = Provider<String>((ref) {
  return 'Hello, Riverpod! 欢迎进入状态管理的世界 🎉';
});

/// 版本信息 Provider（依赖其他值）
final appVersionProvider = Provider<String>((ref) {
  return 'v1.0.0';
});

/// 完整欢迎信息（组合上面两个 Provider）
final fullGreetingProvider = Provider<String>((ref) {
  // ref.watch 在 Provider 内部监听另一个 Provider
  final msg = ref.watch(welcomeMessageProvider);
  final version = ref.watch(appVersionProvider);
  return '$msg（$version）';
});

/// 第2.1章：项目初始化 & Hello Riverpod
/// 演示内容：
/// 1. ProviderScope 的作用
/// 2. 最简单的 Provider 使用
/// 3. ConsumerWidget vs ConsumerStatefulWidget 的区别
class Phase2SetupPage extends StatelessWidget {
  const Phase2SetupPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('2.1 项目初始化'),
        backgroundColor: const Color(0xFF2196F3),
        foregroundColor: Colors.white,
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ProviderScopeCard(),
            SizedBox(height: 16),
            // ConsumerWidget 示例
            _ConsumerWidgetDemo(),
            SizedBox(height: 16),
            // ConsumerStatefulWidget 示例
            _ConsumerStatefulWidgetDemo(),
            SizedBox(height: 16),
            _ComparisonCard(),
          ],
        ),
      ),
    );
  }
}

/// ProviderScope 说明卡片
class _ProviderScopeCard extends StatelessWidget {
  const _ProviderScopeCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.widgets,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                const Text(
                  'ProviderScope 的作用',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              '• 是 Riverpod 的根容器，必须包裹在 runApp 最外层\n'
              '• 存储所有 Provider 的状态（ProviderContainer）\n'
              '• 提供 override 机制（测试时替换 Provider 实现）\n'
              '• 可嵌套，子 Scope 可以覆盖父 Scope 的 Provider',
              style: TextStyle(fontSize: 13, height: 1.7),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'void main() {\n'
                '  runApp(\n'
                '    ProviderScope(  // 必须在最外层\n'
                '      child: MyApp(),\n'
                '    ),\n'
                '  );\n'
                '}',
                style: TextStyle(
                  color: Color(0xFFD4D4D4),
                  fontFamily: 'monospace',
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ConsumerWidget 演示
/// 继承 ConsumerWidget 而不是 StatelessWidget
/// build 方法多了一个 WidgetRef ref 参数
class _ConsumerWidgetDemo extends ConsumerWidget {
  const _ConsumerWidgetDemo();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ref.watch：订阅 Provider，当值变化时自动重建
    final message = ref.watch(welcomeMessageProvider);
    final fullGreeting = ref.watch(fullGreetingProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'ConsumerWidget',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  '无本地状态',
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // 展示从 Provider 获取的数据
            _InfoRow(label: 'welcomeMessage', value: message),
            const SizedBox(height: 4),
            _InfoRow(label: 'fullGreeting', value: fullGreeting),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              color: Colors.blue.withOpacity(0.05),
              child: const Text(
                '// 使用方式：\n'
                'class MyWidget extends ConsumerWidget {\n'
                '  Widget build(context, ref) {\n'
                '    final msg = ref.watch(welcomeMessageProvider);\n'
                '    return Text(msg);\n'
                '  }\n'
                '}',
                style: TextStyle(
                  fontSize: 11,
                  fontFamily: 'monospace',
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ConsumerStatefulWidget 演示
/// 当需要本地状态（如动画控制器、TextEditingController等）时使用
class _ConsumerStatefulWidgetDemo extends ConsumerStatefulWidget {
  const _ConsumerStatefulWidgetDemo();

  @override
  ConsumerState<_ConsumerStatefulWidgetDemo> createState() =>
      _ConsumerStatefulWidgetDemoState();
}

class _ConsumerStatefulWidgetDemoState
    extends ConsumerState<_ConsumerStatefulWidgetDemo> {
  // 本地状态（只有 ConsumerStatefulWidget 才能有）
  int _localCounter = 0;
  bool _showCode = false;

  @override
  Widget build(BuildContext context) {
    // ref 直接在 State 中使用，无需通过 build 参数传入
    final version = ref.watch(appVersionProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.purple,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'ConsumerStatefulWidget',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  '有本地状态',
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _InfoRow(label: 'appVersion (Provider)', value: version),
            const SizedBox(height: 4),
            _InfoRow(
                label: 'localCounter (本地状态)',
                value: '$_localCounter'),
            const SizedBox(height: 12),
            Row(
              children: [
                ElevatedButton(
                  onPressed: () => setState(() => _localCounter++),
                  child: const Text('本地计数 +1'),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => setState(() => _showCode = !_showCode),
                  child: Text(_showCode ? '隐藏代码' : '查看代码'),
                ),
              ],
            ),
            if (_showCode) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                color: Colors.purple.withOpacity(0.05),
                child: const Text(
                  'class MyWidget extends ConsumerStatefulWidget {\n'
                  '  // createState 返回 ConsumerState\n'
                  '  ConsumerState createState() => _MyWidgetState();\n'
                  '}\n\n'
                  'class _MyWidgetState\n'
                  '    extends ConsumerState<MyWidget> {\n'
                  '  int _local = 0;  // 本地状态\n\n'
                  '  Widget build(context) {\n'
                  '    // ref 在 State 里直接可用\n'
                  '    final v = ref.watch(versionProvider);\n'
                  '    ...\n'
                  '  }\n'
                  '}',
                  style: TextStyle(
                    fontSize: 11,
                    fontFamily: 'monospace',
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 两种方式对比卡片
class _ComparisonCard extends StatelessWidget {
  const _ComparisonCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '选哪个？一句话总结',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onTertiaryContainer,
              ),
            ),
            const SizedBox(height: 12),
            _ComparisonRow(
              type: 'ConsumerWidget',
              color: Colors.blue,
              when: '不需要本地状态（无动画、无本地变量）',
              advantage: '简洁，推荐默认使用',
            ),
            const SizedBox(height: 8),
            _ComparisonRow(
              type: 'ConsumerStatefulWidget',
              color: Colors.purple,
              when: '需要本地状态（AnimationController、\nTextEditingController 等）',
              advantage: '功能完整，兼顾全局和局部状态',
            ),
            const SizedBox(height: 8),
            const Text(
              '💡 也可以在普通 Widget 中用 Consumer 包裹局部订阅',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

class _ComparisonRow extends StatelessWidget {
  final String type;
  final Color color;
  final String when;
  final String advantage;

  const _ComparisonRow({
    required this.type,
    required this.color,
    required this.when,
    required this.advantage,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 4,
          height: 48,
          color: color,
          margin: const EdgeInsets.only(right: 10),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(type,
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: color,
                      fontSize: 12)),
              Text('适用：$when',
                  style: const TextStyle(fontSize: 11)),
              Text('优点：$advantage',
                  style: const TextStyle(
                      fontSize: 11, color: Colors.grey)),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label: ',
          style: const TextStyle(
              fontWeight: FontWeight.bold, fontSize: 12),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 12),
          ),
        ),
      ],
    );
  }
}
