import 'package:flutter/material.dart';
import 'phase1/future_async_page.dart';
import 'phase1/stream_basics_page.dart';
import 'phase1/why_state_mgmt_page.dart';
import 'phase2/setup_page.dart';
import 'phase2/provider_page.dart';
import 'phase2/state_provider_page.dart';
import 'phase2/future_provider_page.dart';
import 'phase2/stream_provider_page.dart';
import 'phase2/notifier_provider_page.dart';
import 'phase2/async_notifier_provider_page.dart';
import 'phase2/ref_methods_page.dart';
import 'phase3/practice_app_page.dart';
import 'phase4/family_page.dart';
import 'phase4/auto_dispose_page.dart';
import 'phase4/dependency_injection_page.dart';
import 'phase4/observer_page.dart';
import 'phase4/testing_demo_page.dart';
import 'phase4/code_gen_page.dart';
import 'phase4/architecture_page.dart';

/// 章节数据模型
class ChapterItem {
  final String title;
  final String subtitle;
  final Widget page;
  final IconData icon;

  const ChapterItem({
    required this.title,
    required this.subtitle,
    required this.page,
    required this.icon,
  });
}

/// 阶段数据模型
class PhaseData {
  final String title;
  final String description;
  final Color color;
  final IconData icon;
  final List<ChapterItem> chapters;

  const PhaseData({
    required this.title,
    required this.description,
    required this.color,
    required this.icon,
    required this.chapters,
  });
}

/// 首页 - 显示四阶段章节目录
/// 使用 ExpansionTile 实现折叠式章节目录
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  /// 构建所有章节数据
  List<PhaseData> get _phases => [
        PhaseData(
          title: '第一阶段：前置基础',
          description: 'Dart 异步编程 & 为什么需要状态管理',
          color: const Color(0xFF4CAF50),
          icon: Icons.school,
          chapters: [
            ChapterItem(
              title: '1.1 Future & async/await',
              subtitle: '理解 Dart 异步编程基础',
              page: const Phase1FutureAsyncPage(),
              icon: Icons.timer,
            ),
            ChapterItem(
              title: '1.2 Stream 基础',
              subtitle: '数据流与事件监听',
              page: const Phase1StreamBasicsPage(),
              icon: Icons.stream,
            ),
            ChapterItem(
              title: '1.3 为什么需要状态管理',
              subtitle: '多层传参痛点 vs Riverpod 方案',
              page: const Phase1WhyStateMgmtPage(),
              icon: Icons.compare_arrows,
            ),
          ],
        ),
        PhaseData(
          title: '第二阶段：核心 Provider',
          description: '掌握 Riverpod 所有核心 Provider 类型',
          color: const Color(0xFF2196F3),
          icon: Icons.extension,
          chapters: [
            ChapterItem(
              title: '2.1 项目初始化',
              subtitle: 'Hello Riverpod & ProviderScope',
              page: const Phase2SetupPage(),
              icon: Icons.play_circle_outline,
            ),
            ChapterItem(
              title: '2.2 Provider（只读）',
              subtitle: '不可变值与派生计算',
              page: const Phase2ProviderPage(),
              icon: Icons.lock_outline,
            ),
            ChapterItem(
              title: '2.3 StateProvider（简单状态）',
              subtitle: '计数器、主题切换',
              page: const Phase2StateProviderPage(),
              icon: Icons.toggle_on,
            ),
            ChapterItem(
              title: '2.4 FutureProvider（异步加载）',
              subtitle: '一次性异步数据获取',
              page: const Phase2FutureProviderPage(),
              icon: Icons.cloud_download,
            ),
            ChapterItem(
              title: '2.5 StreamProvider（实时数据）',
              subtitle: '持续数据流订阅',
              page: const Phase2StreamProviderPage(),
              icon: Icons.show_chart,
            ),
            ChapterItem(
              title: '2.6 NotifierProvider（复杂同步状态）',
              subtitle: '购物车功能实现',
              page: const Phase2NotifierProviderPage(),
              icon: Icons.shopping_cart,
            ),
            ChapterItem(
              title: '2.7 AsyncNotifierProvider（复杂异步状态）',
              subtitle: '分页列表与下拉刷新',
              page: const Phase2AsyncNotifierProviderPage(),
              icon: Icons.list_alt,
            ),
            ChapterItem(
              title: '2.8 ref.watch/read/listen',
              subtitle: 'ref 三剑客对比演示',
              page: const Phase2RefMethodsPage(),
              icon: Icons.compare,
            ),
          ],
        ),
        PhaseData(
          title: '第三阶段：实战项目',
          description: 'Todo + 天气综合 App',
          color: const Color(0xFFFF9800),
          icon: Icons.rocket_launch,
          chapters: [
            ChapterItem(
              title: 'Todo + 天气综合 App',
              subtitle: '综合运用所有核心知识点',
              page: const PracticeAppPage(),
              icon: Icons.apps,
            ),
          ],
        ),
        PhaseData(
          title: '第四阶段：进阶深入',
          description: '掌握高级特性与最佳实践',
          color: const Color(0xFF9C27B0),
          icon: Icons.psychology,
          chapters: [
            ChapterItem(
              title: '4.1 family modifier',
              subtitle: '参数化 Provider',
              page: const FamilyPage(),
              icon: Icons.family_restroom,
            ),
            ChapterItem(
              title: '4.2 autoDispose modifier',
              subtitle: '自动释放资源',
              page: const AutoDisposePage(),
              icon: Icons.auto_delete,
            ),
            ChapterItem(
              title: '4.3 依赖注入',
              subtitle: 'Provider 作为依赖容器',
              page: const DependencyInjectionPage(),
              icon: Icons.device_hub,
            ),
            ChapterItem(
              title: '4.4 ProviderObserver',
              subtitle: '全局状态监听与调试',
              page: const ObserverPage(),
              icon: Icons.monitor_heart,
            ),
            ChapterItem(
              title: '4.5 测试演示',
              subtitle: 'Provider 的单元测试',
              page: const TestingDemoPage(),
              icon: Icons.science,
            ),
            ChapterItem(
              title: '4.6 代码生成',
              subtitle: 'riverpod_generator 使用',
              page: const CodeGenPage(),
              icon: Icons.code,
            ),
            ChapterItem(
              title: '4.7 架构模式',
              subtitle: 'Repository + UseCase 架构',
              page: const ArchitecturePage(),
              icon: Icons.architecture,
            ),
          ],
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final phases = _phases;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        title: const Text(
          'Flutter Riverpod 学习路线',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(40),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              '从入门到实战，系统掌握 Riverpod 状态管理',
              style: TextStyle(
                color: theme.colorScheme.onPrimary.withOpacity(0.85),
                fontSize: 13,
              ),
            ),
          ),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.only(bottom: 24),
        itemCount: phases.length,
        itemBuilder: (context, phaseIndex) {
          final phase = phases[phaseIndex];
          return _PhaseExpansionTile(
            phase: phase,
            phaseIndex: phaseIndex,
          );
        },
      ),
    );
  }
}

/// 阶段折叠卡片组件
class _PhaseExpansionTile extends StatelessWidget {
  final PhaseData phase;
  final int phaseIndex;

  const _PhaseExpansionTile({
    required this.phase,
    required this.phaseIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        // 阶段标题
        leading: CircleAvatar(
          backgroundColor: phase.color,
          child: Icon(phase.icon, color: Colors.white, size: 20),
        ),
        title: Text(
          phase.title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        subtitle: Text(
          phase.description,
          style: TextStyle(
            fontSize: 12,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
          ),
        ),
        // 章节数量徽章
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: phase.color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${phase.chapters.length} 章',
                style: TextStyle(
                  color: phase.color,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.expand_more),
          ],
        ),
        // 默认展开第一阶段
        initiallyExpanded: phaseIndex == 0,
        children: phase.chapters.asMap().entries.map((entry) {
          return _ChapterListTile(
            chapter: entry.value,
            phaseColor: phase.color,
          );
        }).toList(),
      ),
    );
  }
}

/// 章节列表项组件
class _ChapterListTile extends StatelessWidget {
  final ChapterItem chapter;
  final Color phaseColor;

  const _ChapterListTile({
    required this.chapter,
    required this.phaseColor,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 2),
      leading: Icon(chapter.icon, color: phaseColor, size: 22),
      title: Text(
        chapter.title,
        style: const TextStyle(fontSize: 14),
      ),
      subtitle: Text(
        chapter.subtitle,
        style: TextStyle(
          fontSize: 12,
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.55),
        ),
      ),
      trailing: const Icon(Icons.chevron_right, size: 18),
      onTap: () {
        // 导航到对应章节页面
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => chapter.page),
        );
      },
    );
  }
}
