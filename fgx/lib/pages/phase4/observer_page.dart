import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ===== 日志收集器 =====

/// 收集 Provider 状态变化日志的类
/// 使用 ValueNotifier 使 UI 可以监听日志变化
class ProviderLog {
  final String timestamp;
  final String providerName;
  final String eventType; // created, updated, disposed, error
  final String detail;

  ProviderLog({
    required this.timestamp,
    required this.providerName,
    required this.eventType,
    required this.detail,
  });

  /// 根据事件类型返回颜色
  Color get color {
    switch (eventType) {
      case 'created':
        return Colors.green;
      case 'updated':
        return Colors.blue;
      case 'disposed':
        return Colors.orange;
      case 'error':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  /// 根据事件类型返回图标
  IconData get icon {
    switch (eventType) {
      case 'created':
        return Icons.add_circle_outline;
      case 'updated':
        return Icons.update;
      case 'disposed':
        return Icons.delete_outline;
      case 'error':
        return Icons.error_outline;
      default:
        return Icons.info_outline;
    }
  }
}

/// 全局日志存储（使用 ValueNotifier 驱动 UI 更新）
final logsNotifier = ValueNotifier<List<ProviderLog>>([]);

void _addLog(String providerName, String eventType, String detail) {
  final now = DateTime.now();
  final timestamp =
      '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';

  final log = ProviderLog(
    timestamp: timestamp,
    providerName: providerName,
    eventType: eventType,
    detail: detail,
  );

  logsNotifier.value = [log, ...logsNotifier.value.take(49)]; // 最多保留 50 条
}

// ===== LoggingObserver 实现 =====

/// 自定义 ProviderObserver，捕获所有 Provider 事件
/// 在 ProviderScope 中注册：ProviderScope(observers: [LoggingObserver()])
class LoggingObserver extends ProviderObserver {
  const LoggingObserver();

  @override
  void didAddProvider(
    ProviderBase<Object?> provider,
    Object? value,
    ProviderContainer container,
  ) {
    final name = provider.name ?? provider.runtimeType.toString();
    _addLog(name, 'created', 'value: $value');
    debugPrint('[Observer] Provider 创建: $name → $value');
  }

  @override
  void didUpdateProvider(
    ProviderBase<Object?> provider,
    Object? previousValue,
    Object? newValue,
    ProviderContainer container,
  ) {
    final name = provider.name ?? provider.runtimeType.toString();
    _addLog(name, 'updated', '$previousValue → $newValue');
    debugPrint('[Observer] Provider 更新: $name: $previousValue → $newValue');
  }

  @override
  void didDisposeProvider(
    ProviderBase<Object?> provider,
    ProviderContainer container,
  ) {
    final name = provider.name ?? provider.runtimeType.toString();
    _addLog(name, 'disposed', '已销毁');
    debugPrint('[Observer] Provider 销毁: $name');
  }

  @override
  void providerDidFail(
    ProviderBase<Object?> provider,
    Object error,
    StackTrace stackTrace,
    ProviderContainer container,
  ) {
    final name = provider.name ?? provider.runtimeType.toString();
    _addLog(name, 'error', error.toString());
    debugPrint('[Observer] Provider 错误: $name → $error');
  }
}

// ===== 被观测的 Providers =====

/// 计数器 Provider（名称标注便于 Observer 识别）
final observedCounterProvider = StateProvider<int>(
  (ref) => 0,
  name: 'observedCounter', // 给 Provider 命名，方便 Observer 日志显示
);

/// 文本 Provider
final observedTextProvider = StateProvider<String>(
  (ref) => '初始文本',
  name: 'observedText',
);

/// autoDispose Provider（演示销毁事件）
final observedTempProvider = StateProvider.autoDispose<int>(
  (ref) => 100,
  name: 'observedTemp(autoDispose)',
);

/// 会触发错误的 Provider（演示 providerDidFail）
final errorTriggerProvider = Provider<String>(
  (ref) {
    final count = ref.watch(observedCounterProvider);
    if (count == 5) {
      throw Exception('计数达到 5，触发演示错误！');
    }
    return '正常值: $count';
  },
  name: 'errorTrigger',
);

// ===== Observer 页面 =====

/// 演示 ProviderObserver 的工作原理
/// 注意：LoggingObserver 需要在 ProviderScope 中注册才能捕获所有 Provider 事件
/// 本页面通过嵌套 ProviderScope 来演示
class ObserverPage extends StatefulWidget {
  const ObserverPage({super.key});

  @override
  State<ObserverPage> createState() => _ObserverPageState();
}

class _ObserverPageState extends State<ObserverPage> {
  @override
  void initState() {
    super.initState();
    // 添加初始提示日志
    _addLog('ObserverPage', 'created', '页面已打开，开始监听 Provider 事件');
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('第四阶段：ProviderObserver'),
        backgroundColor: colorScheme.inversePrimary,
        actions: [
          // 清除日志按钮
          IconButton(
            icon: const Icon(Icons.clear_all),
            tooltip: '清除日志',
            onPressed: () {
              logsNotifier.value = [];
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // 控制面板（触发不同 Provider 变化）
          Expanded(
            flex: 2,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildConceptCard(colorScheme),
                  const SizedBox(height: 12),
                  _ControlPanel(),
                ],
              ),
            ),
          ),
          // 日志面板
          Expanded(
            flex: 3,
            child: _LogPanel(),
          ),
        ],
      ),
    );
  }

  Widget _buildConceptCard(ColorScheme colorScheme) {
    return Card(
      color: colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.visibility, color: colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'ProviderObserver',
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
              '注册方式（在 main.dart 的 ProviderScope 中）：',
              style: TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'ProviderScope(\n'
                '  observers: [LoggingObserver()],\n'
                '  child: MyApp(),\n'
                ')',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11,
                  color: Colors.greenAccent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===== 控制面板 =====

class _ControlPanel extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(observedCounterProvider);
    final text = ref.watch(observedTextProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '触发 Provider 事件',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),

            // 计数器操作
            Row(
              children: [
                Text('计数器：$count',
                    style: const TextStyle(fontWeight: FontWeight.w500)),
                const Spacer(),
                OutlinedButton.icon(
                  onPressed: () {
                    ref.read(observedCounterProvider.notifier).state++;
                  },
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('+1'),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: () {
                    ref.read(observedCounterProvider.notifier).state = 0;
                  },
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text('重置'),
                ),
              ],
            ),
            const Divider(height: 20),

            // 文本操作
            Row(
              children: [
                Expanded(
                  child: Text(
                    '文本：$text',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: () {
                    final options = ['你好世界', 'Flutter 真棒', 'Riverpod！'];
                    final current =
                        ref.read(observedTextProvider);
                    final nextIndex = (options.indexOf(current) + 1) %
                        options.length;
                    ref.read(observedTextProvider.notifier).state =
                        options[nextIndex];
                  },
                  icon: const Icon(Icons.swap_horiz, size: 16),
                  label: const Text('切换'),
                ),
              ],
            ),
            const Divider(height: 20),

            // autoDispose Provider 操作
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonal(
                  onPressed: () {
                    // 读取（触发创建）
                    ref.read(observedTempProvider);
                    _addLog('observedTemp', 'created', '手动触发读取');
                  },
                  child: const Text('读取 autoDispose Provider'),
                ),
                FilledButton.tonal(
                  onPressed: () {
                    ref.invalidate(observedTempProvider);
                    _addLog('observedTemp', 'disposed', '调用 invalidate');
                  },
                  child: const Text('销毁 (invalidate)'),
                ),
              ],
            ),
            const Divider(height: 20),

            // 错误触发
            Text(
              '当计数器 = 5 时，errorTrigger Provider 会抛出异常',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            const SizedBox(height: 4),
            // 尝试读取 errorTrigger（展示错误日志）
            Consumer(
              builder: (_, ref, __) {
                // 捕获 Provider 抛出的异常，避免红屏
                try {
                  final errorValue = ref.watch(errorTriggerProvider);
                  return Text(
                    'errorTrigger: $errorValue',
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.secondary,
                    ),
                  );
                } catch (e) {
                  return Text(
                    'errorTrigger: 💥 $e',
                    style: const TextStyle(fontSize: 12, color: Colors.red),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ===== 日志面板 =====

class _LogPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        border: Border(
          top: BorderSide(color: colorScheme.outline.withValues(alpha: 0.3)),
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                const Icon(Icons.terminal, size: 16),
                const SizedBox(width: 8),
                const Text(
                  '状态变化日志',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                // 图例
                _LegendItem(color: Colors.green, label: '创建'),
                const SizedBox(width: 8),
                _LegendItem(color: Colors.blue, label: '更新'),
                const SizedBox(width: 8),
                _LegendItem(color: Colors.orange, label: '销毁'),
                const SizedBox(width: 8),
                _LegendItem(color: Colors.red, label: '错误'),
              ],
            ),
          ),
          Expanded(
            child: ValueListenableBuilder<List<ProviderLog>>(
              valueListenable: logsNotifier,
              builder: (_, logs, __) {
                if (logs.isEmpty) {
                  return const Center(
                    child: Text(
                      '暂无日志\n触发按钮后查看 Provider 状态变化',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 16),
                  itemCount: logs.length,
                  itemBuilder: (_, i) {
                    final log = logs[i];
                    return _LogItem(log: log);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ===== 日志条目组件 =====

class _LogItem extends StatelessWidget {
  final ProviderLog log;

  const _LogItem({required this.log});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 时间戳
          SizedBox(
            width: 60,
            child: Text(
              log.timestamp,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 11,
                color: Colors.grey,
              ),
            ),
          ),
          // 事件类型图标
          Icon(log.icon, size: 14, color: log.color),
          const SizedBox(width: 4),
          // Provider 名称和详情
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11,
                  color: Colors.black87,
                ),
                children: [
                  TextSpan(
                    text: '[${log.providerName}] ',
                    style: TextStyle(
                      color: log.color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextSpan(text: log.detail),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}
