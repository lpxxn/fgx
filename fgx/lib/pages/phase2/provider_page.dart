import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ==================== Provider 定义 ====================

/// 应用主题色 Provider（只读常量）
/// Provider<T> 用于提供不会改变的值
final primaryColorProvider = Provider<Color>((ref) {
  return const Color(0xFF2196F3); // Material Blue
});

/// API 配置 Provider
final apiConfigProvider = Provider<ApiConfig>((ref) {
  return const ApiConfig(
    baseUrl: 'https://api.example.com',
    version: 'v2',
    timeout: 30,
  );
});

/// 完整 API URL（派生自 apiConfigProvider）
/// Provider 可以依赖其他 Provider，实现派生计算
final fullApiUrlProvider = Provider<String>((ref) {
  // ref.watch 在 Provider 内部监听另一个 Provider
  final config = ref.watch(apiConfigProvider);
  return '${config.baseUrl}/${config.version}';
});

/// 原始商品列表 Provider（模拟数据库/静态数据）
final allProductsProvider = Provider<List<Product>>((ref) {
  return const [
    Product(id: 1, name: 'Flutter 实战', price: 89.0, category: '书籍', isHot: true),
    Product(id: 2, name: 'Dart 语言', price: 79.0, category: '书籍', isHot: false),
    Product(id: 3, name: 'iPhone 16', price: 5999.0, category: '数码', isHot: true),
    Product(id: 4, name: '机械键盘', price: 399.0, category: '数码', isHot: false),
    Product(id: 5, name: '运动鞋', price: 299.0, category: '运动', isHot: true),
    Product(id: 6, name: '瑜伽垫', price: 89.0, category: '运动', isHot: false),
  ];
});

/// 当前选中分类（StateProvider，可变）
final selectedCategoryProvider = StateProvider<String>((ref) => '全部');

/// 热门商品 Provider（派生自 allProductsProvider）
/// 这是 Provider 的一个重要用法：派生计算（像计算属性）
final hotProductsProvider = Provider<List<Product>>((ref) {
  final allProducts = ref.watch(allProductsProvider);
  // 过滤出热门商品
  return allProducts.where((p) => p.isHot).toList();
});

/// 按分类过滤的商品 Provider（依赖两个 Provider）
final filteredProductsProvider = Provider<List<Product>>((ref) {
  final allProducts = ref.watch(allProductsProvider);
  final category = ref.watch(selectedCategoryProvider);

  if (category == '全部') return allProducts;
  return allProducts.where((p) => p.category == category).toList();
});

/// 商品统计信息 Provider（派生计算）
final productStatsProvider = Provider<ProductStats>((ref) {
  final products = ref.watch(allProductsProvider);
  return ProductStats(
    total: products.length,
    hotCount: products.where((p) => p.isHot).length,
    avgPrice: products.isEmpty
        ? 0
        : products.map((p) => p.price).reduce((a, b) => a + b) /
            products.length,
    categories: products.map((p) => p.category).toSet().length,
  );
});

// ==================== 数据模型 ====================

class ApiConfig {
  final String baseUrl;
  final String version;
  final int timeout;

  const ApiConfig({
    required this.baseUrl,
    required this.version,
    required this.timeout,
  });
}

class Product {
  final int id;
  final String name;
  final double price;
  final String category;
  final bool isHot;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    required this.isHot,
  });
}

class ProductStats {
  final int total;
  final int hotCount;
  final double avgPrice;
  final int categories;

  const ProductStats({
    required this.total,
    required this.hotCount,
    required this.avgPrice,
    required this.categories,
  });
}

// ==================== UI 页面 ====================

/// 第2.2章：Provider（只读）演示页面
class Phase2ProviderPage extends ConsumerWidget {
  const Phase2ProviderPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('2.2 Provider（只读）'),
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
            _ConfigDisplay(),
            SizedBox(height: 16),
            _StatsDisplay(),
            SizedBox(height: 16),
            _FilteredProductList(),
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
            Text(
              'Provider 特点',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              '• 只读：Provider 的值不能被外部直接修改\n'
              '• 惰性初始化：第一次被 watch/read 时才执行\n'
              '• 缓存：结果会被缓存，相同依赖不重新计算\n'
              '• 组合：可以依赖其他 Provider，实现派生值',
              style: TextStyle(fontSize: 13, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}

/// 配置信息展示
class _ConfigDisplay extends ConsumerWidget {
  const _ConfigDisplay();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(apiConfigProvider);
    final fullUrl = ref.watch(fullApiUrlProvider);
    final primaryColor = ref.watch(primaryColorProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.settings, color: primaryColor),
                const SizedBox(width: 8),
                const Text('配置信息 Provider',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 12),
            _Row('Base URL', config.baseUrl),
            _Row('API Version', config.version),
            _Row('Timeout', '${config.timeout}s'),
            _Row('Full URL', fullUrl, isHighlight: true),
            _Row('主题色', '#${primaryColor.value.toRadixString(16).substring(2).toUpperCase()}'),
          ],
        ),
      ),
    );
  }
}

/// 商品统计展示
class _StatsDisplay extends ConsumerWidget {
  const _StatsDisplay();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 派生 Provider：自动从 allProductsProvider 计算
    final stats = ref.watch(productStatsProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '商品统计（派生计算 Provider）',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _StatChip(
                    label: '全部', value: stats.total, color: Colors.blue),
                const SizedBox(width: 8),
                _StatChip(
                    label: '热门', value: stats.hotCount, color: Colors.red),
                const SizedBox(width: 8),
                _StatChip(
                    label: '分类',
                    value: stats.categories,
                    color: Colors.green),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '平均价格：¥${stats.avgPrice.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

/// 过滤商品列表
class _FilteredProductList extends ConsumerWidget {
  const _FilteredProductList();

  static const categories = ['全部', '书籍', '数码', '运动'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final filteredProducts = ref.watch(filteredProductsProvider);
    final hotProducts = ref.watch(hotProductsProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '商品过滤（多 Provider 联动）',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // 分类过滤按钮
            Wrap(
              spacing: 8,
              children: categories.map((cat) {
                final isSelected = cat == selectedCategory;
                return FilterChip(
                  label: Text(cat),
                  selected: isSelected,
                  onSelected: (_) {
                    // 修改 selectedCategoryProvider，filteredProductsProvider 自动重新计算
                    ref.read(selectedCategoryProvider.notifier).state = cat;
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 12),

            Text(
              '找到 ${filteredProducts.length} 件商品（热门：${hotProducts.where((p) => filteredProducts.contains(p)).length} 件）',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 8),

            ...filteredProducts.map((product) => _ProductTile(product: product)),
          ],
        ),
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  final Product product;

  const _ProductTile({required this.product});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: product.isHot ? Colors.red[50] : Colors.grey[100],
        child: Text(
          product.category.substring(0, 1),
          style: TextStyle(
            color: product.isHot ? Colors.red : Colors.grey,
          ),
        ),
      ),
      title: Row(
        children: [
          Text(product.name, style: const TextStyle(fontSize: 14)),
          if (product.isHot) ...[
            const SizedBox(width: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(3),
              ),
              child: const Text(
                'HOT',
                style: TextStyle(color: Colors.white, fontSize: 10),
              ),
            ),
          ],
        ],
      ),
      subtitle: Text(product.category, style: const TextStyle(fontSize: 12)),
      trailing: Text(
        '¥${product.price.toStringAsFixed(0)}',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }
}

// ==================== 辅助组件 ====================

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final bool isHighlight;

  const _Row(this.label, this.value, {this.isHighlight = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight:
                    isHighlight ? FontWeight.bold : FontWeight.normal,
                color: isHighlight
                    ? Theme.of(context).colorScheme.primary
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _StatChip(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            '$value',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(label, style: TextStyle(fontSize: 11, color: color)),
        ],
      ),
    );
  }
}
