import 'dart:async';
import 'package:flutter/material.dart';

/// 第2章：Stream 基础演示
/// 核心概念：
/// - Stream 是一系列异步事件的序列（数据流）
/// - Future 只有一个结果，Stream 可以有多个结果
/// - StreamController 用于手动控制流的发送
/// - StreamBuilder 是 Flutter 中订阅 Stream 的专用 Widget
class Phase1StreamBasicsPage extends StatefulWidget {
  const Phase1StreamBasicsPage({super.key});

  @override
  State<Phase1StreamBasicsPage> createState() => _Phase1StreamBasicsPageState();
}

class _Phase1StreamBasicsPageState extends State<Phase1StreamBasicsPage> {
  // StreamController：用于手动控制 Stream 的发送
  StreamController<int>? _controller;
  // Stream 的订阅对象，用于取消订阅
  StreamSubscription<int>? _subscription;
  // 计时器
  Timer? _timer;

  // 当前计数值
  int _count = 0;
  // 是否正在计时
  bool _isRunning = false;
  // 最近的数字历史（最多保存5个）
  final List<int> _history = [];

  // StreamController 暴露的 Stream
  Stream<int>? get _stream => _controller?.stream;

  @override
  void initState() {
    super.initState();
    _initStream();
  }

  /// 初始化 Stream
  void _initStream() {
    // 创建一个广播 Stream（可以被多个监听者订阅）
    // 普通 Stream 只能被一个监听者订阅
    _controller = StreamController<int>.broadcast();

    // 订阅 Stream，监听数据变化
    _subscription = _controller!.stream.listen(
      (value) {
        // 收到新数据时更新历史记录
        setState(() {
          _history.add(value);
          // 只保留最近5个数字
          if (_history.length > 5) {
            _history.removeAt(0);
          }
        });
      },
      onError: (error) {
        // 处理错误事件
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Stream 错误：$error')),
        );
      },
      onDone: () {
        // Stream 关闭时的回调
        print('Stream 已关闭');
      },
    );
  }

  /// 开始计时
  void _start() {
    if (_isRunning) return;

    setState(() => _isRunning = true);

    // 每秒发送一个递增的数字到 Stream
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _count++;
      // 向 Stream 添加一个新事件
      _controller?.add(_count);
    });
  }

  /// 停止计时
  void _stop() {
    _timer?.cancel();
    _timer = null;
    setState(() => _isRunning = false);
  }

  /// 重置
  void _reset() {
    _stop();
    setState(() {
      _count = 0;
      _history.clear();
    });
  }

  @override
  void dispose() {
    // 重要！必须在 dispose 时取消订阅，防止内存泄漏
    _subscription?.cancel();
    _timer?.cancel();
    _controller?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('1.2 Stream 基础'),
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 概念说明
            _InfoCard(
              title: 'Stream vs Future',
              items: const [
                'Future：单次异步结果（一次性）',
                'Stream：持续的异步事件序列（0到多次）',
                'StreamController：手动控制发送事件',
                'StreamSubscription：管理订阅生命周期',
                'StreamBuilder：响应式 UI 组件',
              ],
            ),
            const SizedBox(height: 16),

            // StreamBuilder 演示
            // StreamBuilder 会在每次 Stream 发出新数据时重建子组件
            StreamBuilder<int>(
              stream: _stream,
              builder: (context, snapshot) {
                return _StreamDisplay(
                  snapshot: snapshot,
                  isRunning: _isRunning,
                  count: _count,
                );
              },
            ),
            const SizedBox(height: 16),

            // 控制按钮
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isRunning ? null : _start,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('开始'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isRunning ? _stop : null,
                    icon: const Icon(Icons.pause),
                    label: const Text('暂停'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _reset,
                    icon: const Icon(Icons.refresh),
                    label: const Text('重置'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 最近5个数字可视化
            _HistoryVisualization(history: _history),
            const SizedBox(height: 16),

            // Stream 类型说明
            _InfoCard(
              title: 'Stream 的两种类型',
              items: const [
                'Single-subscription Stream（单订阅）：只能被一个 listener 订阅',
                'Broadcast Stream（广播）：可被多个 listener 同时订阅',
                '本示例使用 broadcast()，适合多个 Widget 监听同一数据',
              ],
            ),
            const SizedBox(height: 16),

            // Stream 转换演示
            _StreamTransformDemo(),
          ],
        ),
      ),
    );
  }
}

/// Stream 状态展示组件
class _StreamDisplay extends StatelessWidget {
  final AsyncSnapshot<int> snapshot;
  final bool isRunning;
  final int count;

  const _StreamDisplay({
    required this.snapshot,
    required this.isRunning,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(
              'StreamBuilder 实时数据',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),

            // 连接状态指示器
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isRunning ? Icons.fiber_manual_record : Icons.stop_circle,
                  color: isRunning ? Colors.green : Colors.grey,
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  isRunning ? '数据流传输中...' : '数据流已停止',
                  style: TextStyle(
                    color: isRunning ? Colors.green : Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 当前值显示
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Text(
                // snapshot.data 是最新接收到的数据
                // snapshot.hasData 判断是否有数据
                snapshot.hasData ? '${snapshot.data}' : '--',
                key: ValueKey(snapshot.data),
                style: TextStyle(
                  fontSize: 72,
                  fontWeight: FontWeight.bold,
                  color: isRunning
                      ? Theme.of(context).colorScheme.primary
                      : Colors.grey,
                ),
              ),
            ),

            const SizedBox(height: 8),
            // StreamBuilder 的 connectionState 说明
            Text(
              '连接状态：${_getConnectionStateText(snapshot.connectionState)}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  String _getConnectionStateText(ConnectionState state) {
    switch (state) {
      case ConnectionState.none:
        return 'none（未连接）';
      case ConnectionState.waiting:
        return 'waiting（等待数据）';
      case ConnectionState.active:
        return 'active（活跃，接收中）';
      case ConnectionState.done:
        return 'done（已完成）';
    }
  }
}

/// 历史数字可视化组件
class _HistoryVisualization extends StatelessWidget {
  final List<int> history;

  const _HistoryVisualization({required this.history});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '最近 5 个数字',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 12),
            if (history.isEmpty)
              Center(
                child: Text(
                  '等待数据...',
                  style: TextStyle(color: Colors.grey[400]),
                ),
              )
            else
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(5, (i) {
                  // 计算对应位置的数据（右对齐显示最新数据）
                  final dataIndex = i - (5 - history.length);
                  final hasData = dataIndex >= 0;
                  final value = hasData ? history[dataIndex] : null;

                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      // 最新的数字用主题色显示
                      color: hasData
                          ? (i == 4
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context)
                                  .colorScheme
                                  .primaryContainer)
                          : Colors.grey[200],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        value != null ? '$value' : '-',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: hasData
                              ? (i == 4
                                  ? Colors.white
                                  : Theme.of(context)
                                      .colorScheme
                                      .onPrimaryContainer)
                              : Colors.grey,
                        ),
                      ),
                    ),
                  );
                }),
              ),
          ],
        ),
      ),
    );
  }
}

/// Stream 转换操作演示
class _StreamTransformDemo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // 演示 Stream 的 map/where/take 等操作符
    final stream = Stream.periodic(const Duration(seconds: 1), (i) => i + 1)
        .take(5) // 只取前5个
        .where((n) => n % 2 == 0) // 只保留偶数
        .map((n) => n * 10); // 每个值乘以10

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Stream 操作符（map/where/take）',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 4),
            const Text(
              '生成1-5，过滤偶数，再乘以10',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            StreamBuilder<int>(
              stream: stream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.done) {
                  return const Text('Stream 完成：20, 40 （偶数×10）');
                }
                return Text(
                  snapshot.hasData ? '当前值：${snapshot.data}' : '等待...',
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// 信息卡片组件
class _InfoCard extends StatelessWidget {
  final String title;
  final List<String> items;

  const _InfoCard({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(height: 8),
            ...items.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '• ',
                        style: TextStyle(
                          color: Theme.of(context)
                              .colorScheme
                              .onSecondaryContainer,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          item,
                          style: TextStyle(
                            fontSize: 13,
                            color: Theme.of(context)
                                .colorScheme
                                .onSecondaryContainer,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}
