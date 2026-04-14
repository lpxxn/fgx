import 'package:flutter/material.dart';

/// 第1章：Future & async/await 演示
/// 核心概念：
/// - Future 代表一个异步操作的结果（未来某时刻才有值）
/// - async 关键字标记一个函数是异步的
/// - await 关键字等待异步操作完成（只能在 async 函数中使用）
class Phase1FutureAsyncPage extends StatefulWidget {
  const Phase1FutureAsyncPage({super.key});

  @override
  State<Phase1FutureAsyncPage> createState() => _Phase1FutureAsyncPageState();
}

/// 用枚举表示请求的三种状态
enum RequestStatus { idle, loading, success, failure }

class _Phase1FutureAsyncPageState extends State<Phase1FutureAsyncPage> {
  // 当前请求状态
  RequestStatus _status = RequestStatus.idle;
  // 成功时的数据
  String? _data;
  // 失败时的错误信息
  String? _error;

  /// 模拟成功的网络请求
  /// Future<String> 表示这个函数将来会返回一个 String
  Future<String> _fetchData() async {
    // await Future.delayed 模拟网络延迟（2秒）
    // 等价于：return Future.delayed(Duration(seconds: 2), () => '数据');
    await Future.delayed(const Duration(seconds: 2));
    return '用户信息：张三，年龄 28，职业：Flutter 开发者';
  }

  /// 模拟失败的网络请求
  Future<String> _fetchDataWithError() async {
    await Future.delayed(const Duration(seconds: 2));
    // 抛出异常，模拟网络错误
    throw Exception('网络连接失败：请检查您的网络设置');
  }

  /// 处理成功请求
  Future<void> _handleFetch() async {
    // 设置加载状态，触发 UI 重建显示加载指示器
    setState(() {
      _status = RequestStatus.loading;
      _data = null;
      _error = null;
    });

    try {
      // await 等待 Future 完成，拿到结果
      final result = await _fetchData();
      // 成功后更新状态
      setState(() {
        _status = RequestStatus.success;
        _data = result;
      });
    } catch (e) {
      // 捕获异常，更新错误状态
      setState(() {
        _status = RequestStatus.failure;
        _error = e.toString();
      });
    }
  }

  /// 处理失败请求
  Future<void> _handleFetchWithError() async {
    setState(() {
      _status = RequestStatus.loading;
      _data = null;
      _error = null;
    });

    try {
      final result = await _fetchDataWithError();
      setState(() {
        _status = RequestStatus.success;
        _data = result;
      });
    } catch (e) {
      setState(() {
        _status = RequestStatus.failure;
        _error = e.toString();
      });
    }
  }

  /// 重置状态
  void _reset() {
    setState(() {
      _status = RequestStatus.idle;
      _data = null;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('1.1 Future & async/await'),
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 概念说明卡片
            _ConceptCard(
              title: '核心概念',
              content: '• Future<T>：代表一个将来会完成的异步操作\n'
                  '• async：标记函数为异步，使其返回 Future\n'
                  '• await：等待 Future 完成，暂停执行直到有结果\n'
                  '• try/catch：捕获异步操作中的异常',
            ),
            const SizedBox(height: 16),

            // 代码示例卡片
            _CodeCard(
              code: 'Future<String> fetchData() async {\n'
                  '  // 模拟 2 秒网络请求\n'
                  '  await Future.delayed(Duration(seconds: 2));\n'
                  '  return "用户数据";\n'
                  '}\n\n'
                  'void load() async {\n'
                  '  try {\n'
                  '    final data = await fetchData();\n'
                  '    print(data); // 2秒后打印\n'
                  '  } catch (e) {\n'
                  '    print("错误: \$e");\n'
                  '  }\n'
                  '}',
            ),
            const SizedBox(height: 16),

            // 状态展示区域
            _StatusDisplay(
              status: _status,
              data: _data,
              error: _error,
            ),
            const SizedBox(height: 16),

            // 操作按钮
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed:
                        _status == RequestStatus.loading ? null : _handleFetch,
                    icon: const Icon(Icons.cloud_download),
                    label: const Text('模拟成功请求'),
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
                    onPressed: _status == RequestStatus.loading
                        ? null
                        : _handleFetchWithError,
                    icon: const Icon(Icons.error_outline),
                    label: const Text('模拟失败请求'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _reset,
              icon: const Icon(Icons.refresh),
              label: const Text('重置'),
            ),

            const SizedBox(height: 24),

            // Future 链式调用示例
            _ConceptCard(
              title: 'Future 高级用法',
              content: '• Future.wait([f1, f2])：并发执行多个 Future\n'
                  '• Future.delayed()：延迟执行\n'
                  '• .then().catchError()：链式写法（旧风格）\n'
                  '• async/await 是 .then() 的语法糖，更易读',
            ),

            const SizedBox(height: 12),
            _FutureChainDemo(),
          ],
        ),
      ),
    );
  }
}

/// 状态展示组件
class _StatusDisplay extends StatelessWidget {
  final RequestStatus status;
  final String? data;
  final String? error;

  const _StatusDisplay({
    required this.status,
    required this.data,
    required this.error,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              '请求状态',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            _buildContent(),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    switch (status) {
      case RequestStatus.idle:
        return Column(
          children: [
            Icon(Icons.touch_app, size: 48, color: Colors.grey[400]),
            const SizedBox(height: 8),
            Text('点击按钮发起请求', style: TextStyle(color: Colors.grey[600])),
          ],
        );

      case RequestStatus.loading:
        // 加载状态：显示转圈指示器
        return const Column(
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('请求中，模拟 2 秒网络延迟...'),
          ],
        );

      case RequestStatus.success:
        // 成功状态：显示数据
        return Column(
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 48),
            const SizedBox(height: 8),
            const Text(
              '请求成功！',
              style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(data ?? ''),
            ),
          ],
        );

      case RequestStatus.failure:
        // 错误状态：显示错误信息
        return Column(
          children: [
            const Icon(Icons.error, color: Colors.red, size: 48),
            const SizedBox(height: 8),
            const Text(
              '请求失败！',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                error ?? '未知错误',
                style: const TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
    }
  }
}

/// Future 并发演示组件
class _FutureChainDemo extends StatefulWidget {
  @override
  State<_FutureChainDemo> createState() => _FutureChainDemoState();
}

class _FutureChainDemoState extends State<_FutureChainDemo> {
  String _result = '点击测试并发请求';
  bool _loading = false;

  Future<void> _runConcurrent() async {
    setState(() {
      _loading = true;
      _result = '并发执行中...';
    });

    final stopwatch = Stopwatch()..start();

    // Future.wait 并发执行，总时间 = 最长那个 Future 的时间
    final results = await Future.wait([
      Future.delayed(const Duration(seconds: 1), () => '用户信息'),
      Future.delayed(const Duration(milliseconds: 1500), () => '订单列表'),
      Future.delayed(const Duration(milliseconds: 800), () => '推荐商品'),
    ]);

    stopwatch.stop();

    setState(() {
      _loading = false;
      _result = '并发结果（耗时 ${stopwatch.elapsedMilliseconds}ms）：\n'
          '${results.join(', ')}\n'
          '（3个请求并发，只需等最慢的1.5秒）';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Future.wait() 并发请求演示',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Text(
              _result,
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _loading ? null : _runConcurrent,
              child: _loading
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('测试并发请求'),
            ),
          ],
        ),
      ),
    );
  }
}

/// 概念卡片组件
class _ConceptCard extends StatelessWidget {
  final String title;
  final String content;

  const _ConceptCard({required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              content,
              style: TextStyle(
                fontSize: 13,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 代码展示卡片
class _CodeCard extends StatelessWidget {
  final String code;

  const _CodeCard({required this.code});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF1E1E1E),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '示例代码',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              code,
              style: const TextStyle(
                color: Color(0xFFD4D4D4),
                fontFamily: 'monospace',
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
