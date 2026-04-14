import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ==================== 共享 Provider ====================

/// 所有演示区域共用同一个计数器 Provider
final sharedCounterProvider = StateProvider<int>((ref) => 0);

/// 日志记录 Provider（记录 listen 触发的历史）
final listenLogProvider = StateProvider<List<String>>((ref) => []);

// ==================== UI 页面 ====================

/// 第2.8章：ref.watch / ref.read / ref.listen 三剑客对比演示
class Phase2RefMethodsPage extends ConsumerWidget {
  const Phase2RefMethodsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('2.8 ref.watch/read/listen'),
        backgroundColor: const Color(0xFF2196F3),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _ConceptCard(),
            const SizedBox(height: 16),

            // 计数器控制区（所有演示共用）
            _CounterControlArea(),
            const SizedBox(height: 16),

            // 三个演示区域并排
            const _WatchDemo(),
            const SizedBox(height: 16),
            const _ReadDemo(),
            const SizedBox(height: 16),
            const _ListenDemo(),
            const SizedBox(height: 16),
            const _ComparisonTable(),
          ],
        ),
      ),
    );
  }
}

/// 概念说明
class _ConceptCard extends StatelessWidget {
  const _ConceptCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ref 三剑客',
                style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text(
              '• ref.watch：订阅 Provider，值变化时自动重建 Widget（最常用）\n'
              '• ref.read：只读取一次，不订阅（用于事件处理器中）\n'
              '• ref.listen：监听变化，执行副作用（如弹 SnackBar、导航）\n\n'
              '⚠️ 不要在 build 方法中使用 ref.read（会错过更新）\n'
              '⚠️ 不要在 onPressed 等事件中使用 ref.watch（性能浪费）',
              style: TextStyle(fontSize: 13, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}

/// 计数器控制区（所有演示共用）
class _CounterControlArea extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(sharedCounterProvider);

    return Card(
      color: Colors.grey[100],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              '共享计数器（所有演示区域使用同一个 Provider）',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 12),
            Text(
              '$count',
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () =>
                      ref.read(sharedCounterProvider.notifier).state--,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white),
                  child: const Text(' - 1 '),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: () =>
                      ref.read(sharedCounterProvider.notifier).state = 0,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey,
                      foregroundColor: Colors.white),
                  child: const Text('重置'),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: () =>
                      ref.read(sharedCounterProvider.notifier).state++,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white),
                  child: const Text(' + 1 '),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== ref.watch 演示 ====================

/// ref.watch 演示区域
/// 特点：每次计数器变化，这个 Widget 自动重建
class _WatchDemo extends ConsumerWidget {
  const _WatchDemo();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ref.watch：订阅 sharedCounterProvider
    // 当计数器值变化时，build 方法自动重新执行，UI 更新
    final count = ref.watch(sharedCounterProvider);

    // 用 buildCount 来展示"重建了多少次"
    return _DemoCard(
      title: 'ref.watch',
      color: Colors.blue,
      badge: '自动响应更新',
      codeExample: 'final count = ref.watch(counterProvider);\n'
          '// count 变化时，整个 build 方法重新执行',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                const Text(
                  '当前值（自动更新）',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 4),
                Text(
                  '$count',
                  style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '✅ 点击上方 +1/-1，这里会立即更新\n'
            '（因为 ref.watch 建立了订阅）',
            style: TextStyle(fontSize: 12, color: Colors.grey, height: 1.4),
          ),
        ],
      ),
    );
  }
}

// ==================== ref.read 演示 ====================

/// ref.read 演示区域
/// 特点：只在点击按钮时才读取值，不会因 Provider 变化而重建
class _ReadDemo extends ConsumerStatefulWidget {
  const _ReadDemo();

  @override
  ConsumerState<_ReadDemo> createState() => _ReadDemoState();
}

class _ReadDemoState extends ConsumerState<_ReadDemo> {
  // 本地记录最后一次读取的值
  int? _lastReadValue;
  int _readCount = 0;

  @override
  Widget build(BuildContext context) {
    // 注意：这里 没有 ref.watch，所以计数器变化不会导致这个 Widget 重建
    return _DemoCard(
      title: 'ref.read',
      color: Colors.orange,
      badge: '手动触发读取',
      codeExample: '// 在事件处理器中使用 ref.read\n'
          'onPressed: () {\n'
          '  final count = ref.read(counterProvider);\n'
          '  print(count); // 读取当前值，不订阅\n'
          '}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                const Text(
                  '最后一次读取的值',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 4),
                Text(
                  _lastReadValue != null ? '$_lastReadValue' : '--',
                  style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
                Text(
                  '已读取 $_readCount 次',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () {
              // ref.read 只读取一次当前值
              // 即使计数器在变化，也不会重建这个 Widget
              final currentValue = ref.read(sharedCounterProvider);
              setState(() {
                _lastReadValue = currentValue;
                _readCount++;
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: const Text('点击读取当前值'),
          ),
          const SizedBox(height: 4),
          const Text(
            '⚠️ 改变计数器后，这里不会自动更新\n'
            '（ref.read 不建立订阅）',
            style: TextStyle(fontSize: 12, color: Colors.grey, height: 1.4),
          ),
        ],
      ),
    );
  }
}

// ==================== ref.listen 演示 ====================

/// ref.listen 演示区域
/// 特点：监听变化，执行副作用（如弹 SnackBar、显示对话框）
class _ListenDemo extends ConsumerStatefulWidget {
  const _ListenDemo();

  @override
  ConsumerState<_ListenDemo> createState() => _ListenDemoState();
}

class _ListenDemoState extends ConsumerState<_ListenDemo> {
  bool _listenEnabled = false;
  final List<String> _localLogs = [];

  @override
  Widget build(BuildContext context) {
    // ref.listen：在 build 方法中监听，但不触发重建
    // 当 sharedCounterProvider 变化时，执行回调
    if (_listenEnabled) {
      ref.listen<int>(
        sharedCounterProvider,
        (previousValue, newValue) {
          // 这个回调在值变化时执行（副作用）
          final log = '${_formatTime()}：$previousValue → $newValue';
          setState(() => _localLogs.insert(0, log));

          // 根据值的变化方向弹出不同的 SnackBar
          if (!mounted) return;
          if ((newValue > (previousValue ?? 0)) && newValue % 5 == 0) {
            // 每增加到5的倍数时提示
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('🎉 计数器到达 $newValue！'),
                backgroundColor: Colors.green,
                duration: const Duration(seconds: 1),
              ),
            );
          }
        },
      );
    }

    return _DemoCard(
      title: 'ref.listen',
      color: Colors.green,
      badge: '副作用监听',
      codeExample: '// 在 build 中监听变化\n'
          'ref.listen(counterProvider, (prev, next) {\n'
          '  // 执行副作用：弹窗、导航、日志等\n'
          '  if (next >= 10) showDialog(...);\n'
          '});',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 开关
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => setState(() => _listenEnabled = !_listenEnabled),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        _listenEnabled ? Colors.red : Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(_listenEnabled ? '停止监听' : '开始监听'),
                ),
              ),
              if (_localLogs.isNotEmpty) ...[
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => setState(() => _localLogs.clear()),
                  child: const Text('清空'),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),

          // 状态指示器
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _listenEnabled ? Colors.green : Colors.grey,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                _listenEnabled ? '监听中，改变计数器会触发日志' : '未监听',
                style: TextStyle(
                  fontSize: 12,
                  color: _listenEnabled ? Colors.green : Colors.grey,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // 变化日志
          Container(
            height: 120,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: _localLogs.isEmpty
                ? const Center(
                    child: Text(
                      '开启监听后，每次计数器变化\n都会在这里记录',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: _localLogs.length,
                    itemBuilder: (_, i) => Text(
                      _localLogs[i],
                      style: TextStyle(
                        fontSize: 12,
                        color: i == 0 ? Colors.green[700] : Colors.grey,
                        fontWeight:
                            i == 0 ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 4),
          const Text(
            '💡 计数到5的倍数时会弹出 SnackBar 提示',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  String _formatTime() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}:'
        '${now.second.toString().padLeft(2, '0')}';
  }
}

// ==================== 对比表格 ====================

class _ComparisonTable extends StatelessWidget {
  const _ComparisonTable();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('对比总结',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            Table(
              columnWidths: const {
                0: FlexColumnWidth(2),
                1: FlexColumnWidth(3),
                2: FlexColumnWidth(3),
              },
              border: TableBorder.all(
                  color: Colors.grey[300]!, borderRadius: BorderRadius.circular(4)),
              children: [
                TableRow(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                  ),
                  children: const [
                    _TableCell('方法', isHeader: true),
                    _TableCell('触发重建', isHeader: true),
                    _TableCell('使用场景', isHeader: true),
                  ],
                ),
                const TableRow(children: [
                  _TableCell('ref.watch'),
                  _TableCell('✅ 值变化时'),
                  _TableCell('build() 中读取状态'),
                ]),
                const TableRow(children: [
                  _TableCell('ref.read'),
                  _TableCell('❌ 不触发'),
                  _TableCell('onPressed 等事件中'),
                ]),
                const TableRow(children: [
                  _TableCell('ref.listen'),
                  _TableCell('❌ 不触发'),
                  _TableCell('执行副作用（弹窗等）'),
                ]),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TableCell extends StatelessWidget {
  final String text;
  final bool isHeader;

  const _TableCell(this.text, {this.isHeader = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }
}

// ==================== 共用演示卡片 ====================

class _DemoCard extends StatelessWidget {
  final String title;
  final Color color;
  final String badge;
  final String codeExample;
  final Widget child;

  const _DemoCard({
    required this.title,
    required this.color,
    required this.badge,
    required this.codeExample,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 标题
            Row(
              children: [
                Container(
                  width: 4,
                  height: 20,
                  color: color,
                  margin: const EdgeInsets.only(right: 8),
                ),
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: color,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    badge,
                    style: TextStyle(color: color, fontSize: 11),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 代码示例
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                codeExample,
                style: const TextStyle(
                  color: Color(0xFFD4D4D4),
                  fontFamily: 'monospace',
                  fontSize: 11,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // 演示内容
            child,
          ],
        ),
      ),
    );
  }
}
