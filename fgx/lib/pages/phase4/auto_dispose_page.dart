import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ===== Providers 定义 =====

/// 普通 Provider（不会自动销毁）
/// 即使没有任何 Widget 监听，状态也会一直保留在内存中
final normalCounterProvider = StateProvider<int>((ref) {
  debugPrint('[Provider生命周期] normalCounterProvider 创建');
  // onDispose 回调（普通 Provider 通常只在 ProviderContainer 销毁时触发）
  ref.onDispose(() {
    debugPrint('[Provider生命周期] normalCounterProvider 销毁');
  });
  return 0;
});

/// autoDispose Provider（无监听者时自动销毁）
/// 当所有监听该 Provider 的 Widget 从树中移除时，Provider 自动销毁并释放内存
final autoDisposeCounterProvider = StateProvider.autoDispose<int>((ref) {
  debugPrint('[Provider生命周期] autoDisposeCounterProvider 创建');
  ref.onDispose(() {
    debugPrint('[Provider生命周期] autoDisposeCounterProvider 销毁（autoDispose 生效）');
  });
  return 0;
});

/// 使用 keepAlive 阻止 autoDispose 的示例
/// ref.keepAlive() 返回一个 KeepAliveLink，dispose 该 link 可恢复 autoDispose 行为
final keepAliveProvider = StateProvider.autoDispose<int>((ref) {
  debugPrint('[Provider生命周期] keepAliveProvider 创建');
  // 调用 keepAlive() 阻止自动销毁
  final link = ref.keepAlive();
  debugPrint('[Provider生命周期] keepAlive 已激活，该 Provider 不会自动销毁');

  ref.onDispose(() {
    debugPrint('[Provider生命周期] keepAliveProvider 销毁');
  });

  // 可以通过 link.close() 来取消 keepAlive，让 Provider 恢复自动销毁行为
  // 例如：在某个条件满足后调用 link.close()
  // ignore: unused_local_variable
  final keepLink = link; // 保留引用以便后续调用 keepLink.close()
  return 0;
});

// ===== 主页面 =====

/// 演示 autoDispose 修饰符的生命周期管理
class AutoDisposePage extends StatelessWidget {
  const AutoDisposePage({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('第四阶段：autoDispose'),
        backgroundColor: colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 概念说明
            _buildConceptCard(colorScheme),
            const SizedBox(height: 16),

            // 对比展示
            Text(
              '对比演示',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),

            // 普通 Provider 卡片
            _NormalCounterCard(),
            const SizedBox(height: 12),

            // autoDispose Provider 卡片
            _AutoDisposeCounterCard(),
            const SizedBox(height: 12),

            // keepAlive 示例
            _KeepAliveCard(),
            const SizedBox(height: 16),

            // 子页面演示
            _buildSubPageDemo(context, colorScheme),
            const SizedBox(height: 16),

            // 总结
            _buildSummaryCard(colorScheme),
          ],
        ),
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
                Icon(Icons.memory, color: colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'autoDispose 修饰符',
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
              '• 当没有 Widget 监听该 Provider 时，自动销毁状态\n'
              '• 防止内存泄漏，适合临时数据（详情页、弹窗）\n'
              '• 再次监听时，Provider 会重新创建（重新执行 build）\n'
              '• 查看控制台日志可看到创建/销毁的时机',
              style: TextStyle(fontSize: 13, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubPageDemo(BuildContext context, ColorScheme colorScheme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '进入/退出子页面演示',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            const Text(
              '点击进入子页面，子页面监听 autoDispose Provider。\n'
              '退出子页面后，观察控制台：autoDispose Provider 会自动销毁。\n'
              '再次进入时，Provider 重新创建，计数器归零。',
              style: TextStyle(fontSize: 13, color: Colors.grey, height: 1.5),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const _SubPage(),
                  ),
                );
              },
              icon: const Icon(Icons.open_in_new),
              label: const Text('进入子页面（使用 autoDispose Provider）'),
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
                Icon(Icons.lightbulb_outline, color: colorScheme.secondary),
                const SizedBox(width: 8),
                Text(
                  '内存管理最佳实践',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.secondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              '✅ 建议使用 autoDispose 的场景：\n'
              '   • 详情页、弹窗等临时页面的数据\n'
              '   • 搜索结果、分页数据\n'
              '   • FutureProvider / StreamProvider（通常临时）\n\n'
              '⚡ 不需要 autoDispose 的场景：\n'
              '   • 全局配置（主题、语言）\n'
              '   • 用户登录状态\n'
              '   • 整个 App 生命周期内都需要的数据\n\n'
              '🔒 keepAlive 使用场景：\n'
              '   • autoDispose Provider 需要在特定条件下保持状态\n'
              '   • 缓存某些耗时计算的结果',
              style: TextStyle(fontSize: 13, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}

// ===== 普通 Provider 计数器卡片 =====

class _NormalCounterCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(normalCounterProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.orange[100],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    '普通 Provider',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'StateProvider<int>（不会自动销毁）',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  '计数：$count',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.remove),
                  onPressed: () =>
                      ref.read(normalCounterProvider.notifier).state--,
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () =>
                      ref.read(normalCounterProvider.notifier).state++,
                  color: colorScheme.primary,
                ),
              ],
            ),
            const Text(
              '💡 离开此页面再回来，计数仍然保留',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

// ===== autoDispose Provider 计数器卡片 =====

class _AutoDisposeCounterCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(autoDisposeCounterProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green[100],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'autoDispose Provider',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'StateProvider.autoDispose<int>（无监听者时自动销毁）',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  '计数：$count',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.remove),
                  onPressed: () =>
                      ref.read(autoDisposeCounterProvider.notifier).state--,
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () =>
                      ref.read(autoDisposeCounterProvider.notifier).state++,
                  color: colorScheme.primary,
                ),
              ],
            ),
            const Text(
              '💡 进入子页面并退出后，再回来计数会归零',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

// ===== keepAlive 卡片 =====

class _KeepAliveCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(keepAliveProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue[100],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'autoDispose + keepAlive',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'StateProvider.autoDispose + ref.keepAlive()',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  '计数：$count',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.remove),
                  onPressed: () =>
                      ref.read(keepAliveProvider.notifier).state--,
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () =>
                      ref.read(keepAliveProvider.notifier).state++,
                  color: colorScheme.primary,
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                '// keepAlive 使用方式\n'
                'final provider = StateProvider.autoDispose((ref) {\n'
                '  final link = ref.keepAlive();\n'
                '  // 需要时取消: link.close();\n'
                '  return 0;\n'
                '});',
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

// ===== 子页面（演示进入/退出时 autoDispose 的效果）=====

class _SubPage extends ConsumerWidget {
  const _SubPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 在子页面中监听 autoDispose Provider
    final count = ref.watch(autoDisposeCounterProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('子页面（autoDispose 演示）'),
        backgroundColor: colorScheme.inversePrimary,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.open_in_new, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              '当前计数：$count',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton.filled(
                  onPressed: () =>
                      ref.read(autoDisposeCounterProvider.notifier).state--,
                  icon: const Icon(Icons.remove),
                ),
                const SizedBox(width: 16),
                IconButton.filled(
                  onPressed: () =>
                      ref.read(autoDisposeCounterProvider.notifier).state++,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 32),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Card(
                color: colorScheme.surfaceContainerHighest,
                child: const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    '退出此页面后：\n'
                    '• autoDispose Provider 会自动销毁\n'
                    '• 回到主页面时 Provider 重新创建\n'
                    '• 计数器归零（状态已被释放）\n\n'
                    '查看控制台可看到销毁日志',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, height: 1.6),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
