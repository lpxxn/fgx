import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 第3章：为什么需要状态管理
/// 演示"Prop Drilling（属性穿透）"的痛点：
/// 当状态需要从顶层传到多层嵌套的底层组件时，中间所有层都必须透传
///
/// 对比：
/// - StatefulWidget + setState：需要逐层传参，代码冗余，维护困难
/// - Riverpod：任意层级直接 ref.watch，无需传参
class Phase1WhyStateMgmtPage extends StatefulWidget {
  const Phase1WhyStateMgmtPage({super.key});

  @override
  State<Phase1WhyStateMgmtPage> createState() =>
      _Phase1WhyStateMgmtPageState();
}

class _Phase1WhyStateMgmtPageState extends State<Phase1WhyStateMgmtPage> {
  // 顶层持有的状态（用户名）
  // 问题：底层的深层组件也需要用这个名字时，必须一层一层传下去
  String _username = '游客';
  int _cartCount = 0;
  bool _isDarkMode = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('1.3 为什么需要状态管理'),
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 问题演示区域
            _SectionTitle(title: '问题：Props Drilling（属性穿透）'),
            const SizedBox(height: 8),
            _ProblemExplanationCard(),
            const SizedBox(height: 12),

            // 控制按钮（在顶层修改状态）
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '顶层控制（AppState 持有者）',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => setState(() => _username = '张三'),
                            child: const Text('登录'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () =>
                                setState(() => _cartCount++),
                            child: const Text('加入购物车'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () =>
                                setState(() => _isDarkMode = !_isDarkMode),
                            child: const Text('切换主题'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // 三层嵌套组件，演示传参链条
            // 每层都要把所有参数往下传，即使中间层根本不用这些数据
            _LayerOne(
              username: _username,
              cartCount: _cartCount,
              isDarkMode: _isDarkMode,
              onCartAdd: () => setState(() => _cartCount++),
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),

            // Riverpod 解决方案对比
            _SectionTitle(title: '解决方案：使用 Riverpod'),
            const SizedBox(height: 8),
            _SolutionCard(),
            const SizedBox(height: 12),
            // Riverpod 版本（任意组件直接访问状态，无需传参）
            const _RiverpodVersionDemo(),
          ],
        ),
      ),
    );
  }
}

// ==================== 问题演示：三层嵌套传参 ====================

/// 第一层：接收所有参数，只用了部分，其余往下传
class _LayerOne extends StatelessWidget {
  final String username;
  final int cartCount;
  final bool isDarkMode;
  final VoidCallback onCartAdd;

  // 注意：这一层只显示 username，但仍需接收 cartCount、isDarkMode、onCartAdd 往下传
  const _LayerOne({
    required this.username,
    required this.cartCount,
    required this.isDarkMode,
    required this.onCartAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.blue, width: 2),
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.looks_one, color: Colors.blue, size: 18),
              SizedBox(width: 4),
              Text(
                '第一层 (LayerOne)',
                style: TextStyle(
                    color: Colors.blue, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '使用：username = $username',
            style: const TextStyle(fontSize: 12),
          ),
          const Text(
            '传递：cartCount, isDarkMode, onCartAdd ↓',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          // 往下传所有参数（即使这层用不到）
          _LayerTwo(
            username: username,
            cartCount: cartCount,
            isDarkMode: isDarkMode,
            onCartAdd: onCartAdd,
          ),
        ],
      ),
    );
  }
}

/// 第二层：同样接收所有参数，只用了部分，其余继续传
class _LayerTwo extends StatelessWidget {
  final String username;
  final int cartCount;
  final bool isDarkMode;
  final VoidCallback onCartAdd;

  // 这一层只显示 cartCount，但仍需接收 username、isDarkMode 往下传
  const _LayerTwo({
    required this.username,
    required this.cartCount,
    required this.isDarkMode,
    required this.onCartAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.orange, width: 2),
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.looks_two, color: Colors.orange, size: 18),
              SizedBox(width: 4),
              Text(
                '第二层 (LayerTwo)',
                style: TextStyle(
                    color: Colors.orange, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '使用：cartCount = $cartCount',
            style: const TextStyle(fontSize: 12),
          ),
          const Text(
            '传递：username, isDarkMode, onCartAdd ↓',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          _LayerThree(
            username: username,
            isDarkMode: isDarkMode,
            onCartAdd: onCartAdd,
          ),
        ],
      ),
    );
  }
}

/// 第三层（最深层）：终于用到了剩余的参数
class _LayerThree extends StatelessWidget {
  final String username;
  final bool isDarkMode;
  final VoidCallback onCartAdd;

  const _LayerThree({
    required this.username,
    required this.isDarkMode,
    required this.onCartAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.red, width: 2),
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.looks_3, color: Colors.red, size: 18),
              SizedBox(width: 4),
              Text(
                '第三层 (LayerThree)',
                style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text('使用：username = $username',
              style: const TextStyle(fontSize: 12)),
          Text('使用：isDarkMode = $isDarkMode',
              style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 8),
          Row(
            children: [
              ElevatedButton.icon(
                onPressed: onCartAdd,
                icon: const Icon(Icons.add_shopping_cart, size: 16),
                label: const Text('加入购物车', style: TextStyle(fontSize: 12)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            color: Colors.red.withOpacity(0.1),
            child: const Text(
              '痛点：为了把 onCartAdd 传到这里，\n'
              '第一层和第二层都需要接收并转发它，\n'
              '即使它们自己根本不需要使用这个回调！',
              style: TextStyle(fontSize: 11, color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== 解决方案：Riverpod ====================

/// 全局 Provider（在文件顶层定义）
/// 任何 Widget 都可以直接访问，无需传参
final _usernameProvider = StateProvider<String>((ref) => '游客');
final _cartCountProvider = StateProvider<int>((ref) => 0);
final _isDarkModeProvider = StateProvider<bool>((ref) => false);

/// Riverpod 版本的演示（使用 ConsumerWidget）
class _RiverpodVersionDemo extends ConsumerWidget {
  const _RiverpodVersionDemo();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Riverpod 版本控制',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => ref
                            .read(_usernameProvider.notifier)
                            .state = '李四',
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.purple,
                            foregroundColor: Colors.white),
                        child: const Text('Riverpod 登录'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () =>
                            ref.read(_cartCountProvider.notifier).state++,
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.purple,
                            foregroundColor: Colors.white),
                        child: const Text('加入购物车'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Riverpod 版本的三层嵌套：不需要传参！
        _RiverpodLayerOne(),
      ],
    );
  }
}

/// Riverpod 第一层：不需要任何 constructor 参数！
class _RiverpodLayerOne extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 直接通过 ref.watch 获取全局状态
    final username = ref.watch(_usernameProvider);

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.blue, width: 2),
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.looks_one, color: Colors.blue, size: 18),
              SizedBox(width: 4),
              Text(
                '第一层 (Riverpod版)',
                style: TextStyle(
                    color: Colors.blue, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          Text('ref.watch(usernameProvider) = $username',
              style: const TextStyle(fontSize: 12)),
          Container(
            padding: const EdgeInsets.all(4),
            color: Colors.blue.withOpacity(0.1),
            child: const Text(
              '无需传参给下层 ✓',
              style: TextStyle(fontSize: 11, color: Colors.blue),
            ),
          ),
          const SizedBox(height: 8),
          _RiverpodLayerTwo(), // 直接嵌套，不传任何参数
        ],
      ),
    );
  }
}

/// Riverpod 第二层：同样不需要任何 constructor 参数
class _RiverpodLayerTwo extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartCount = ref.watch(_cartCountProvider);

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.orange, width: 2),
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.looks_two, color: Colors.orange, size: 18),
              SizedBox(width: 4),
              Text(
                '第二层 (Riverpod版)',
                style: TextStyle(
                    color: Colors.orange, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          Text('ref.watch(cartCountProvider) = $cartCount',
              style: const TextStyle(fontSize: 12)),
          Container(
            padding: const EdgeInsets.all(4),
            color: Colors.orange.withOpacity(0.1),
            child: const Text(
              '无需传参给下层 ✓',
              style: TextStyle(fontSize: 11, color: Colors.orange),
            ),
          ),
          const SizedBox(height: 8),
          _RiverpodLayerThree(),
        ],
      ),
    );
  }
}

/// Riverpod 第三层：直接访问所需状态，无任何透传负担
class _RiverpodLayerThree extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final username = ref.watch(_usernameProvider);
    final isDarkMode = ref.watch(_isDarkModeProvider);

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.red, width: 2),
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.looks_3, color: Colors.red, size: 18),
              SizedBox(width: 4),
              Text(
                '第三层 (Riverpod版)',
                style:
                    TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          Text('username = $username', style: const TextStyle(fontSize: 12)),
          Text('isDarkMode = $isDarkMode',
              style: const TextStyle(fontSize: 12)),
          ElevatedButton.icon(
            onPressed: () => ref.read(_cartCountProvider.notifier).state++,
            icon: const Icon(Icons.add_shopping_cart, size: 16),
            label: const Text('加入购物车', style: TextStyle(fontSize: 12)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            color: Colors.green.withOpacity(0.1),
            child: const Text(
              '解决方案：任意层级直接 ref.watch/read，\n'
              '无需透传，代码清晰，维护简单！',
              style: TextStyle(
                  fontSize: 11,
                  color: Colors.green,
                  fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== 辅助组件 ====================

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
    );
  }
}

class _ProblemExplanationCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.red.shade50,
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '问题场景',
              style:
                  TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
            ),
            SizedBox(height: 8),
            Text(
              '应用有用户名、购物车数量、主题设置三个状态。\n'
              '当深层组件需要使用这些状态时，必须通过 constructor 参数\n'
              '一层一层往下传递——即使中间层完全不使用这些数据。\n\n'
              '这就是 "Prop Drilling（属性穿透）" 问题：\n'
              '• 代码冗余：每层都要声明和透传不需要的参数\n'
              '• 重构困难：新增状态需要修改所有中间层\n'
              '• 耦合严重：组件间依赖关系复杂',
              style: TextStyle(fontSize: 12, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}

class _SolutionCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.green.shade50,
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Riverpod 解决方案',
              style: TextStyle(
                  fontWeight: FontWeight.bold, color: Colors.green),
            ),
            SizedBox(height: 8),
            Text(
              '使用 Riverpod，状态定义在全局 Provider 中，\n'
              '任何组件只需一行代码即可访问：\n\n'
              '  final username = ref.watch(usernameProvider);\n\n'
              '优点：\n'
              '• 零传参：组件直接声明依赖，无需透传\n'
              '• 精确重建：只有依赖该 Provider 的组件才会重建\n'
              '• 易测试：可以在测试中替换 Provider 的实现\n'
              '• 解耦：组件只关心自己需要的状态',
              style: TextStyle(
                  fontSize: 12, height: 1.6, fontFamily: 'monospace'),
            ),
          ],
        ),
      ),
    );
  }
}
