import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ==================== 数据模型 ====================

/// 购物车商品
class CartItem {
  final String id;
  final String name;
  final double price;
  final int quantity;
  final String emoji;

  const CartItem({
    required this.id,
    required this.name,
    required this.price,
    required this.quantity,
    required this.emoji,
  });

  /// 创建数量修改的副本
  CartItem copyWith({int? quantity}) {
    return CartItem(
      id: id,
      name: name,
      price: price,
      quantity: quantity ?? this.quantity,
      emoji: emoji,
    );
  }

  /// 该商品的小计
  double get subtotal => price * quantity;
}

// ==================== Notifier 定义 ====================

/// 购物车 Notifier
/// NotifierProvider 用于管理复杂的同步状态，包含多个操作方法
///
/// Riverpod 2.x 写法：
/// 1. 继承 Notifier<State>
/// 2. 实现 build() 方法返回初始状态
/// 3. 添加操作方法（可以直接修改 state）
class CartNotifier extends Notifier<List<CartItem>> {
  /// build() 返回初始状态
  @override
  List<CartItem> build() => [];

  /// 添加商品（如已有则数量+1）
  void addItem(CartItem item) {
    final existingIndex = state.indexWhere((i) => i.id == item.id);

    if (existingIndex >= 0) {
      // 已存在：数量+1
      state = [
        for (int i = 0; i < state.length; i++)
          if (i == existingIndex)
            state[i].copyWith(quantity: state[i].quantity + 1)
          else
            state[i],
      ];
    } else {
      // 不存在：新增（数量为1）
      state = [...state, item.copyWith(quantity: 1)];
    }
  }

  /// 从购物车移除商品
  void removeItem(String itemId) {
    state = state.where((item) => item.id != itemId).toList();
  }

  /// 增加商品数量
  void increaseQuantity(String itemId) {
    state = [
      for (final item in state)
        if (item.id == itemId)
          item.copyWith(quantity: item.quantity + 1)
        else
          item,
    ];
  }

  /// 减少商品数量（数量为1时移除）
  void decreaseQuantity(String itemId) {
    final item = state.firstWhere((i) => i.id == itemId);
    if (item.quantity <= 1) {
      removeItem(itemId);
    } else {
      state = [
        for (final i in state)
          if (i.id == itemId)
            i.copyWith(quantity: i.quantity - 1)
          else
            i,
      ];
    }
  }

  /// 清空购物车
  void clearCart() {
    state = [];
  }

  /// 获取商品总数
  int get totalCount => state.fold(0, (sum, item) => sum + item.quantity);

  /// 获取总价
  double get totalPrice => state.fold(0.0, (sum, item) => sum + item.subtotal);
}

/// NotifierProvider 定义
/// Riverpod 2.x 语法：NotifierProvider<NotifierClass, StateType>(NotifierClass.new)
final cartProvider =
    NotifierProvider<CartNotifier, List<CartItem>>(CartNotifier.new);

// ==================== 商品数据 ====================

/// 预设商品列表（模拟商品库）
const _availableProducts = [
  CartItem(id: 'p1', name: 'Flutter 实战书籍', price: 89.0, quantity: 0, emoji: '📚'),
  CartItem(id: 'p2', name: 'MacBook 贴纸', price: 9.9, quantity: 0, emoji: '🖥️'),
  CartItem(id: 'p3', name: '机械键盘', price: 399.0, quantity: 0, emoji: '⌨️'),
  CartItem(id: 'p4', name: '手冲咖啡壶', price: 168.0, quantity: 0, emoji: '☕'),
  CartItem(id: 'p5', name: '降噪耳机', price: 699.0, quantity: 0, emoji: '🎧'),
  CartItem(id: 'p6', name: '人体工学椅', price: 1299.0, quantity: 0, emoji: '🪑'),
];

// ==================== UI 页面 ====================

/// 第2.6章：NotifierProvider（购物车）演示页面
class Phase2NotifierProviderPage extends ConsumerWidget {
  const Phase2NotifierProviderPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartItems = ref.watch(cartProvider);
    final notifier = ref.read(cartProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('2.6 NotifierProvider（购物车）'),
        backgroundColor: const Color(0xFF2196F3),
        foregroundColor: Colors.white,
        actions: [
          // 购物车图标 + 数量徽章
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart),
                onPressed: () {},
              ),
              if (cartItems.isNotEmpty)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${notifier.totalCount}',
                      style: const TextStyle(
                          color: Colors.white, fontSize: 10),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _ConceptCard(),
                  const SizedBox(height: 16),
                  // 商品列表
                  const Text(
                    '商品列表',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  ..._availableProducts.map((product) {
                    // 找出购物车中该商品的数量
                    final inCart = cartItems
                        .where((item) => item.id == product.id)
                        .firstOrNull;
                    return _ProductCard(
                      product: product,
                      cartQuantity: inCart?.quantity ?? 0,
                      onAdd: () => notifier.addItem(product),
                    );
                  }),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),

          // 购物车底部栏
          _CartBottomBar(items: cartItems, notifier: notifier),
        ],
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
            Text('NotifierProvider 特点',
                style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text(
              '• 用于管理复杂的同步状态（多个操作方法）\n'
              '• 继承 Notifier<State> 类，build() 返回初始值\n'
              '• 在方法中直接修改 state（自动通知监听者）\n'
              '• 比 StateProvider 更适合有业务逻辑的场景',
              style: TextStyle(fontSize: 13, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}

/// 商品卡片
class _ProductCard extends StatelessWidget {
  final CartItem product;
  final int cartQuantity;
  final VoidCallback onAdd;

  const _ProductCard({
    required this.product,
    required this.cartQuantity,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Text(product.emoji, style: const TextStyle(fontSize: 28)),
        title: Text(product.name, style: const TextStyle(fontSize: 14)),
        subtitle: Text(
          '¥${product.price.toStringAsFixed(2)}',
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (cartQuantity > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '已加 $cartQuantity',
                  style: const TextStyle(
                      color: Colors.orange, fontSize: 12),
                ),
              ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: onAdd,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                minimumSize: Size.zero,
              ),
              child: const Text('加入购物车', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }
}

/// 购物车底部栏
class _CartBottomBar extends StatelessWidget {
  final List<CartItem> items;
  final CartNotifier notifier;

  const _CartBottomBar({required this.items, required this.notifier});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: const Center(
          child: Text('购物车是空的，快去添加商品吧！',
              style: TextStyle(color: Colors.grey)),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 购物车商品明细
          Container(
            constraints: const BoxConstraints(maxHeight: 200),
            child: ListView.builder(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return _CartItemTile(item: item, notifier: notifier);
              },
            ),
          ),
          const Divider(height: 1),
          // 合计 + 结算按钮
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '共 ${notifier.totalCount} 件商品',
                        style: const TextStyle(
                            fontSize: 12, color: Colors.grey),
                      ),
                      Text(
                        '合计：¥${notifier.totalPrice.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _showClearDialog(context),
                  icon: const Icon(Icons.delete_outline, size: 16),
                  label: const Text('清空'),
                  style: TextButton.styleFrom(foregroundColor: Colors.grey),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('结算功能演示（未实现）')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                  ),
                  child: const Text('去结算'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showClearDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('确认清空'),
        content: const Text('确定要清空购物车吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () {
              notifier.clearCart();
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('清空', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

/// 购物车中的商品行
class _CartItemTile extends StatelessWidget {
  final CartItem item;
  final CartNotifier notifier;

  const _CartItemTile({required this.item, required this.notifier});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(item.emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w500)),
                Text(
                  '¥${item.price.toStringAsFixed(2)} × ${item.quantity} = ¥${item.subtotal.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),
          // 数量控制
          Row(
            children: [
              _QuantityButton(
                icon: Icons.remove,
                onTap: () => notifier.decreaseQuantity(item.id),
              ),
              SizedBox(
                width: 32,
                child: Text(
                  '${item.quantity}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              _QuantityButton(
                icon: Icons.add,
                onTap: () => notifier.increaseQuantity(item.id),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuantityButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _QuantityButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Icon(icon, size: 16),
      ),
    );
  }
}
