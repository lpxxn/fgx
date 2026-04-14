import 'package:flutter/material.dart';

/// 测试说明页面
/// 展示如何对 Riverpod Provider 进行单元测试和 Widget 测试
/// 这是一个说明页，展示测试代码示例（不可执行，用于学习参考）
class TestingDemoPage extends StatelessWidget {
  const TestingDemoPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('第四阶段：测试说明'),
        backgroundColor: colorScheme.inversePrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 概述
          _buildOverviewCard(colorScheme),
          const SizedBox(height: 16),

          // 示例 1：ProviderContainer 单元测试
          _buildSection(
            context: context,
            colorScheme: colorScheme,
            icon: Icons.science_outlined,
            title: '示例 1：ProviderContainer 单元测试',
            description: '使用 ProviderContainer 测试 Provider 逻辑，无需 Flutter Widget 环境',
            code: _unitTestCode,
          ),
          const SizedBox(height: 16),

          // 示例 2：override Mock Provider
          _buildSection(
            context: context,
            colorScheme: colorScheme,
            icon: Icons.swap_horiz,
            title: '示例 2：override Mock Provider',
            description: '在测试中替换 Provider 实现，隔离外部依赖（网络、数据库等）',
            code: _mockOverrideCode,
          ),
          const SizedBox(height: 16),

          // 示例 3：Widget 测试
          _buildSection(
            context: context,
            colorScheme: colorScheme,
            icon: Icons.widgets_outlined,
            title: '示例 3：Widget 测试（WidgetRef）',
            description: '使用 WidgetTester 测试使用 Riverpod 的 Widget',
            code: _widgetTestCode,
          ),
          const SizedBox(height: 16),

          // 最佳实践
          _buildBestPractices(colorScheme),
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
                Icon(Icons.checklist, color: colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  '为什么 Riverpod 易于测试？',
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
              '1. ProviderContainer：无需 Flutter 环境即可测试 Provider\n'
              '2. override 机制：轻松替换依赖（Repository、API 等）\n'
              '3. 依赖可追踪：编译时检查依赖关系\n'
              '4. 无全局状态：每个测试用独立 Container，互不干扰\n'
              '5. Notifier 可独立测试：直接调用方法验证状态变化',
              style: TextStyle(fontSize: 13, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required BuildContext context,
    required ColorScheme colorScheme,
    required IconData icon,
    required String title,
    required String description,
    required String code,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 标题
            Row(
              children: [
                Icon(icon, color: colorScheme.primary, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            // 说明
            Text(
              description,
              style: TextStyle(fontSize: 13, color: Colors.grey[700]),
            ),
            const SizedBox(height: 12),
            // 代码块（monospace 字体的 Container）
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E2E), // 深色背景
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Text(
                  code,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    color: Color(0xFFCDD6F4), // 亮色文字
                    height: 1.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBestPractices(ColorScheme colorScheme) {
    return Card(
      color: colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.star_outline, color: colorScheme.secondary),
                const SizedBox(width: 8),
                Text(
                  '测试最佳实践',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: colorScheme.secondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _PracticeItem(
              number: '1',
              title: '每个测试用独立的 ProviderContainer',
              detail: '在 setUp 中创建，tearDown 中 dispose，避免测试间状态污染',
            ),
            _PracticeItem(
              number: '2',
              title: '为外部依赖定义接口（abstract class）',
              detail: '方便在测试中使用 Mock 实现替换，不依赖真实网络/数据库',
            ),
            _PracticeItem(
              number: '3',
              title: '用 overrideWithValue / overrideWith 替换依赖',
              detail: 'container.override 或 ProviderScope(overrides: [...])',
            ),
            _PracticeItem(
              number: '4',
              title: '测试 Notifier 的每个方法',
              detail: '验证调用方法后 state 是否符合预期',
            ),
            _PracticeItem(
              number: '5',
              title: '使用 riverpod_test 包（可选）',
              detail: '提供 AsyncNotifier 测试辅助方法，简化异步 Provider 测试',
            ),
          ],
        ),
      ),
    );
  }
}

// ===== 最佳实践条目 =====

class _PracticeItem extends StatelessWidget {
  final String number;
  final String title;
  final String detail;

  const _PracticeItem({
    required this.number,
    required this.title,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.secondary,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              number,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                Text(
                  detail,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ===== 代码示例字符串 =====

const _unitTestCode = '''
// pubspec.yaml 中添加：
// dev_dependencies:
//   flutter_test:
//     sdk: flutter
//   flutter_riverpod: ^2.6.1  # 自动包含测试支持

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

// 被测 Provider
final counterProvider = StateProvider<int>((ref) => 0);

class CounterNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void increment() => state++;
  void reset() => state = 0;
}

final counterNotifierProvider = NotifierProvider<CounterNotifier, int>(
  CounterNotifier.new,
);

void main() {
  group('CounterProvider 测试', () {
    // 每个测试用独立的 Container
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() {
      // 必须在测试结束后 dispose，避免内存泄漏
      container.dispose();
    });

    test('初始值应为 0', () {
      expect(container.read(counterProvider), equals(0));
    });

    test('调用 increment 后值应加 1', () {
      container.read(counterNotifierProvider.notifier).increment();
      expect(container.read(counterNotifierProvider), equals(1));
    });

    test('调用 reset 后值应归零', () {
      container.read(counterNotifierProvider.notifier).increment();
      container.read(counterNotifierProvider.notifier).increment();
      container.read(counterNotifierProvider.notifier).reset();
      expect(container.read(counterNotifierProvider), equals(0));
    });
  });
}''';

const _mockOverrideCode = '''
// 定义接口
abstract class WeatherRepository {
  Future<String> getWeather(String city);
}

// 真实实现
class RealWeatherRepository implements WeatherRepository {
  @override
  Future<String> getWeather(String city) async {
    // 真实 API 调用...
    return '晴';
  }
}

// Mock 实现（测试用）
class MockWeatherRepository implements WeatherRepository {
  final String mockResult;
  MockWeatherRepository({this.mockResult = '晴（Mock）'});

  @override
  Future<String> getWeather(String city) async {
    return mockResult; // 返回固定数据，无网络依赖
  }
}

// Provider 定义
final weatherRepositoryProvider = Provider<WeatherRepository>(
  (ref) => RealWeatherRepository(),
);

final weatherProvider = FutureProvider.family<String, String>(
  (ref, city) async {
    final repo = ref.watch(weatherRepositoryProvider);
    return repo.getWeather(city);
  },
);

// 测试中 override 依赖
void main() {
  test('天气查询使用 Mock 数据', () async {
    final container = ProviderContainer(
      overrides: [
        // ⭐ 关键：用 Mock 替换真实 Repository
        weatherRepositoryProvider.overrideWithValue(
          MockWeatherRepository(mockResult: '雨'),
        ),
      ],
    );
    addTearDown(container.dispose);

    final weather = await container.read(weatherProvider('北京').future);
    expect(weather, equals('雨'));
  });
}''';

const _widgetTestCode = '''
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

// 被测 Widget
class CounterPage extends ConsumerWidget {
  const CounterPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(counterProvider);
    return Scaffold(
      body: Column(
        children: [
          Text('count: \$count', key: const Key('counter_text')),
          ElevatedButton(
            key: const Key('increment_button'),
            onPressed: () => ref.read(counterProvider.notifier).state++,
            child: const Text('+1'),
          ),
        ],
      ),
    );
  }
}

void main() {
  testWidgets('CounterPage 点击按钮后计数增加', (tester) async {
    // 用 ProviderScope 包裹 Widget，可传入 overrides
    await tester.pumpWidget(
      const ProviderScope(
        // overrides: [...],  // 可选：替换依赖
        child: MaterialApp(
          home: CounterPage(),
        ),
      ),
    );

    // 验证初始状态
    expect(find.text('count: 0'), findsOneWidget);

    // 模拟点击按钮
    await tester.tap(find.byKey(const Key('increment_button')));
    await tester.pump(); // 触发 Widget 重建

    // 验证更新后的状态
    expect(find.text('count: 1'), findsOneWidget);
  });
}''';
