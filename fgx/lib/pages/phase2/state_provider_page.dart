import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ==================== Provider 定义 ====================

/// 计数器 StateProvider
/// StateProvider<T> 用于管理简单的可变状态（单个值）
final counterProvider = StateProvider<int>((ref) => 0);

/// 明暗主题 StateProvider
final isDarkThemeProvider = StateProvider<bool>((ref) => false);

/// 字体大小 StateProvider
final fontSizeProvider = StateProvider<double>((ref) => 16.0);

/// 选中颜色索引 StateProvider
final selectedColorIndexProvider = StateProvider<int>((ref) => 0);

// ==================== 常量数据 ====================

const _colorOptions = [
  Colors.blue,
  Colors.red,
  Colors.green,
  Colors.purple,
  Colors.orange,
];

const _colorNames = ['蓝色', '红色', '绿色', '紫色', '橙色'];

// ==================== UI 页面 ====================

/// 第2.3章：StateProvider（简单状态）演示页面
class Phase2StateProviderPage extends ConsumerWidget {
  const Phase2StateProviderPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 订阅主题状态，决定整体外观
    final isDark = ref.watch(isDarkThemeProvider);

    return Theme(
      data: isDark ? ThemeData.dark(useMaterial3: true) : ThemeData.light(useMaterial3: true),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('2.3 StateProvider（简单状态）'),
          backgroundColor: const Color(0xFF2196F3),
          foregroundColor: Colors.white,
        ),
        body: const SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ConceptCard(),
              SizedBox(height: 16),
              _CounterSection(),
              SizedBox(height: 16),
              _ThemeToggleSection(),
              SizedBox(height: 16),
              _FontSizeSection(),
              SizedBox(height: 16),
              _ColorPickerSection(),
            ],
          ),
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
            Text('StateProvider 特点',
                style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text(
              '• 适合管理单一的简单状态（int, bool, String 等）\n'
              '• 通过 .notifier.state = newValue 修改值\n'
              '• ref.watch 自动响应变化，重建 Widget\n'
              '• 不适合复杂对象或包含多个操作的逻辑（用 Notifier）',
              style: TextStyle(fontSize: 13, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}

/// 计数器部分
class _CounterSection extends ConsumerWidget {
  const _CounterSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ref.watch：订阅 counterProvider，count 变化时自动重建此 Widget
    final count = ref.watch(counterProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text('计数器', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 16),

            // 大号数字显示
            Text(
              '$count',
              style: TextStyle(
                fontSize: 80,
                fontWeight: FontWeight.bold,
                color: count >= 0 ? Colors.blue : Colors.red,
              ),
            ),
            const SizedBox(height: 16),

            // 操作按钮
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FloatingActionButton.small(
                  heroTag: 'counter_minus',
                  onPressed: () {
                    // 修改方式1：直接操作 .notifier.state
                    ref.read(counterProvider.notifier).state--;
                  },
                  backgroundColor: Colors.red,
                  child: const Icon(Icons.remove, color: Colors.white),
                ),
                const SizedBox(width: 16),
                FloatingActionButton.small(
                  heroTag: 'counter_reset',
                  onPressed: () {
                    // 重置为初始值
                    ref.read(counterProvider.notifier).state = 0;
                  },
                  backgroundColor: Colors.grey,
                  child: const Icon(Icons.refresh, color: Colors.white),
                ),
                const SizedBox(width: 16),
                FloatingActionButton.small(
                  heroTag: 'counter_plus',
                  onPressed: () {
                    ref.read(counterProvider.notifier).state++;
                  },
                  backgroundColor: Colors.blue,
                  child: const Icon(Icons.add, color: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // 代码说明
            Container(
              padding: const EdgeInsets.all(8),
              color: Colors.grey.withOpacity(0.1),
              child: const Text(
                '// 修改 StateProvider 的两种写法：\n'
                'ref.read(counterProvider.notifier).state++;\n'
                '// 或者使用 update（基于旧值修改）：\n'
                'ref.read(counterProvider.notifier).update((s) => s + 1);',
                style: TextStyle(fontSize: 11, fontFamily: 'monospace'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 明暗主题切换部分
class _ThemeToggleSection extends ConsumerWidget {
  const _ThemeToggleSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(isDarkThemeProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('明暗主题切换',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  isDark ? Icons.dark_mode : Icons.light_mode,
                  color: isDark ? Colors.yellow : Colors.orange,
                  size: 32,
                ),
                const SizedBox(width: 12),
                Text(
                  isDark ? '深色模式' : '浅色模式',
                  style: const TextStyle(fontSize: 16),
                ),
                const Spacer(),
                // Switch 组件直接绑定 StateProvider
                Switch(
                  value: isDark,
                  onChanged: (value) {
                    // 直接设置新值
                    ref.read(isDarkThemeProvider.notifier).state = value;
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              '切换后观察此页面主题变化（通过外层 Theme 包裹实现）',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

/// 字体大小滑块
class _FontSizeSection extends ConsumerWidget {
  const _FontSizeSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fontSize = ref.watch(fontSizeProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('字体大小调节',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),

            // 实时预览
            Center(
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 200),
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w500,
                ),
                child: const Text('这段文字的大小会实时变化'),
              ),
            ),
            const SizedBox(height: 16),

            // 字体大小滑块
            Row(
              children: [
                const Text('A', style: TextStyle(fontSize: 12)),
                Expanded(
                  child: Slider(
                    value: fontSize,
                    min: 10,
                    max: 32,
                    divisions: 22,
                    label: fontSize.round().toString(),
                    onChanged: (value) {
                      // Slider 值变化时更新 StateProvider
                      ref.read(fontSizeProvider.notifier).state = value;
                    },
                  ),
                ),
                const Text('A', style: TextStyle(fontSize: 24)),
              ],
            ),
            Text(
              '当前字号：${fontSize.round()}px',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// 颜色选择器
class _ColorPickerSection extends ConsumerWidget {
  const _ColorPickerSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(selectedColorIndexProvider);
    final selectedColor = _colorOptions[selectedIndex];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('颜色选择器',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),

            // 颜色预览
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 60,
              decoration: BoxDecoration(
                color: selectedColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  '已选：${_colorNames[selectedIndex]}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // 颜色选项
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(_colorOptions.length, (i) {
                return GestureDetector(
                  onTap: () {
                    ref.read(selectedColorIndexProvider.notifier).state = i;
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _colorOptions[i],
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selectedIndex == i
                            ? Colors.white
                            : Colors.transparent,
                        width: 3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _colorOptions[i].withOpacity(0.5),
                          blurRadius: selectedIndex == i ? 8 : 0,
                          spreadRadius: selectedIndex == i ? 2 : 0,
                        ),
                      ],
                    ),
                    child: selectedIndex == i
                        ? const Icon(Icons.check, color: Colors.white, size: 20)
                        : null,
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
