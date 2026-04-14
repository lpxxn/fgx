import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'todo_page.dart';
import 'weather_page.dart';
import 'providers/todo_providers.dart';

/// 当前选中 Tab 的 Provider（演示 StateProvider 在导航中的使用）
final _selectedTabProvider = StateProvider<int>((ref) => 0);

/// 第三阶段实战项目入口页
/// 包含底部导航栏（NavigationBar），两个 Tab：Todo 列表 和 天气查询
class PracticeAppPage extends ConsumerWidget {
  const PracticeAppPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedTab = ref.watch(_selectedTabProvider);

    // 页面内容列表（IndexedStack 保持页面状态）
    const pages = [
      TodoPage(),
      WeatherPage(),
    ];

    const titles = ['Todo 列表', '天气查询'];

    return Scaffold(
      appBar: AppBar(
        title: Text('第三阶段：${titles[selectedTab]}'),
        centerTitle: false,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          // Todo Tab 时，显示清除已完成按钮
          if (selectedTab == 0) const _ClearCompletedButton(),
          // 说明按钮
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: '查看阶段说明',
            onPressed: () => _showPhaseInfo(context),
          ),
        ],
      ),
      // 使用 IndexedStack 保持各 Tab 的状态
      body: IndexedStack(
        index: selectedTab,
        children: pages,
      ),
      // Material 3 风格底部导航栏
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab,
        onDestinationSelected: (index) {
          // 通过 StateProvider 切换 Tab（无需 setState）
          ref.read(_selectedTabProvider.notifier).state = index;
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist),
            label: 'Todo',
          ),
          NavigationDestination(
            icon: Icon(Icons.cloud_outlined),
            selectedIcon: Icon(Icons.cloud),
            label: '天气',
          ),
        ],
      ),
    );
  }

  /// 显示阶段说明对话框
  void _showPhaseInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('第三阶段：实战项目'),
        content: const SingleChildScrollView(
          child: Text(
            '本阶段将 Riverpod 核心概念应用到实际项目中：\n\n'
            '📋 Todo 功能\n'
            '• NotifierProvider — 管理列表 CRUD\n'
            '• StateProvider — 管理筛选条件\n'
            '• Provider（派生）— 过滤后的列表\n'
            '• Provider（派生）— 统计数据\n\n'
            '🌤️ 天气功能\n'
            '• StateProvider — 城市选择\n'
            '• FutureProvider.autoDispose — 异步天气请求\n'
            '• StreamProvider.autoDispose — 实时温度数据\n'
            '• 跨 Provider 联动：城市变化 → 天气数据自动刷新',
            style: TextStyle(height: 1.6),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('了解了'),
          ),
        ],
      ),
    );
  }
}

// ===== 清除已完成 Todo 按钮（ConsumerWidget）=====

/// 独立为 ConsumerWidget 以便访问 todoListProvider
class _ClearCompletedButton extends ConsumerWidget {
  const _ClearCompletedButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 监听已完成数量，决定按钮是否可用
    final stats = ref.watch(todoStatsProvider);
    final completedCount = stats['completed'] ?? 0;

    return IconButton(
      icon: const Icon(Icons.cleaning_services_outlined),
      tooltip: '清除已完成的 Todo ($completedCount 条)',
      // 没有已完成项时禁用按钮
      onPressed: completedCount == 0
          ? null
          : () => _confirmClear(context, ref, completedCount),
    );
  }

  void _confirmClear(BuildContext context, WidgetRef ref, int count) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('清除已完成'),
        content: Text('确定要删除 $count 条已完成的 Todo 吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () {
              // 调用 Notifier 方法清除已完成项
              ref.read(todoListProvider.notifier).clearCompleted();
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('已清除 $count 条完成的 Todo')),
              );
            },
            child: const Text('确定清除'),
          ),
        ],
      ),
    );
  }
}
