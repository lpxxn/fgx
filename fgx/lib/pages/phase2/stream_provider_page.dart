import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ==================== 数据模型 ====================

/// 股票价格数据点
class StockTick {
  final double price;
  final DateTime time;
  final double change; // 涨跌幅

  const StockTick({
    required this.price,
    required this.time,
    required this.change,
  });
}

// ==================== Provider 定义 ====================

/// 股票价格 StreamProvider
/// StreamProvider<T> 用于订阅持续的数据流
/// 每秒发出一个新的价格
final stockPriceProvider = StreamProvider<StockTick>((ref) {
  return _generateStockPrices();
});

/// 生成模拟股票价格流
Stream<StockTick> _generateStockPrices() async* {
  final random = Random();
  double currentPrice = 100.0;

  // async* 表示这是一个异步生成器函数
  // yield 向 Stream 发送一个值
  while (true) {
    await Future.delayed(const Duration(seconds: 1));

    // 随机波动 ±5
    final change = (random.nextDouble() * 10 - 5);
    currentPrice = (currentPrice + change).clamp(50.0, 200.0);

    yield StockTick(
      price: currentPrice,
      time: DateTime.now(),
      change: change,
    );
  }
}

/// 历史价格 Provider（保存最近10条）
/// 这个 StateNotifier 记录历史数据
class StockHistoryNotifier extends Notifier<List<StockTick>> {
  @override
  List<StockTick> build() {
    // 监听股票价格流，每次有新数据时更新历史
    ref.listen<AsyncValue<StockTick>>(stockPriceProvider, (prev, next) {
      next.whenData((tick) {
        // 添加新价格，保留最近10条
        state = [tick, ...state].take(10).toList();
      });
    });
    return [];
  }
}

final stockHistoryProvider =
    NotifierProvider<StockHistoryNotifier, List<StockTick>>(
        StockHistoryNotifier.new);

// ==================== UI 页面 ====================

/// 第2.5章：StreamProvider（实时数据）演示页面
class Phase2StreamProviderPage extends ConsumerWidget {
  const Phase2StreamProviderPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('2.5 StreamProvider（实时数据）'),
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
            _StockTickerCard(),
            SizedBox(height: 16),
            _PriceHistoryCard(),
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
            Text('StreamProvider 特点',
                style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text(
              '• 订阅 Stream，持续接收数据更新\n'
              '• 同样返回 AsyncValue<T>，处理方式与 FutureProvider 相同\n'
              '• Provider 被销毁时自动取消 Stream 订阅（防泄漏）\n'
              '• 适合：WebSocket、传感器、实时推送、计时器\n'
              '• 与 FutureProvider 区别：Stream 可以多次发出值',
              style: TextStyle(fontSize: 13, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}

/// 实时股票价格卡片
class _StockTickerCard extends ConsumerWidget {
  const _StockTickerCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 订阅 StreamProvider，每次 Stream 发出新值时自动重建
    final asyncTick = ref.watch(stockPriceProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                const Icon(Icons.show_chart, color: Colors.blue),
                const SizedBox(width: 8),
                const Text(
                  '模拟股票实时行情',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const Spacer(),
                // 实时滚动指示器
                asyncTick.when(
                  loading: () => const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  data: (_) => Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Text('实时',
                          style: TextStyle(fontSize: 12, color: Colors.green)),
                    ],
                  ),
                  error: (_, __) => const Icon(Icons.error, color: Colors.red),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 价格展示
            asyncTick.when(
              loading: () => const Column(
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 8),
                  Text('等待数据流...'),
                ],
              ),
              data: (tick) => _PriceDisplay(tick: tick),
              error: (e, _) => Text('错误：$e',
                  style: const TextStyle(color: Colors.red)),
            ),
          ],
        ),
      ),
    );
  }
}

/// 价格大屏展示
class _PriceDisplay extends StatelessWidget {
  final StockTick tick;

  const _PriceDisplay({required this.tick});

  @override
  Widget build(BuildContext context) {
    // 中国股市习惯：红色=上涨，绿色=下跌
    final isUp = tick.change >= 0;
    final color = isUp ? const Color(0xFFE53935) : const Color(0xFF43A047);
    final icon = isUp ? Icons.arrow_upward : Icons.arrow_downward;

    return Column(
      children: [
        // 股票代码
        const Text(
          'DEMO.SH',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 8),

        // 当前价格（大号）
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: Text(
            tick.price.toStringAsFixed(2),
            key: ValueKey(tick.price.toStringAsFixed(2)),
            style: TextStyle(
              fontSize: 56,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),

        const SizedBox(height: 8),

        // 涨跌显示
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 4),
              Text(
                '${isUp ? '+' : ''}${tick.change.toStringAsFixed(2)}  '
                '（${isUp ? '+' : ''}${(tick.change / (tick.price - tick.change) * 100).toStringAsFixed(2)}%）',
                style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 15),
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),
        Text(
          '更新时间：${_formatTime(tick.time)}',
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(4),
          ),
          child: const Text(
            '红色=涨  绿色=跌（中国股市习惯）',
            style: TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ),
      ],
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}:'
        '${time.second.toString().padLeft(2, '0')}';
  }
}

/// 历史价格列表
class _PriceHistoryCard extends ConsumerWidget {
  const _PriceHistoryCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(stockHistoryProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '最近 10 条价格历史',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            if (history.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('等待价格数据...', style: TextStyle(color: Colors.grey)),
                ),
              )
            else
              ...history.asMap().entries.map((entry) {
                final index = entry.key;
                final tick = entry.value;
                final isUp = tick.change >= 0;
                final color = isUp
                    ? const Color(0xFFE53935)
                    : const Color(0xFF43A047);

                return AnimatedOpacity(
                  duration: const Duration(milliseconds: 500),
                  opacity: 1.0,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 4),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: index == 0
                          ? color.withOpacity(0.08)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(6),
                      border: index == 0
                          ? Border.all(color: color.withOpacity(0.3))
                          : null,
                    ),
                    child: Row(
                      children: [
                        // 序号
                        SizedBox(
                          width: 20,
                          child: Text(
                            '${index + 1}',
                            style: TextStyle(
                              fontSize: 12,
                              color: index == 0 ? color : Colors.grey,
                              fontWeight: index == 0
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                        // 时间
                        SizedBox(
                          width: 70,
                          child: Text(
                            _formatTime(tick.time),
                            style: const TextStyle(
                                fontSize: 12, color: Colors.grey),
                          ),
                        ),
                        // 价格
                        Expanded(
                          child: Text(
                            tick.price.toStringAsFixed(2),
                            style: TextStyle(
                              fontWeight: index == 0
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: color,
                              fontSize: index == 0 ? 15 : 13,
                            ),
                          ),
                        ),
                        // 涨跌
                        Text(
                          '${isUp ? '+' : ''}${tick.change.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: color,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}:'
        '${time.second.toString().padLeft(2, '0')}';
  }
}
