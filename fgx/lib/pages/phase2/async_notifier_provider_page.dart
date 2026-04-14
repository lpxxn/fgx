import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ==================== 数据模型 ====================

/// 文章模型
class Article {
  final int id;
  final String title;
  final String content;
  final String author;
  final String category;
  final DateTime publishedAt;

  const Article({
    required this.id,
    required this.title,
    required this.content,
    required this.author,
    required this.category,
    required this.publishedAt,
  });
}

/// 分页数据
class PagedArticles {
  final List<Article> articles;
  final int currentPage;
  final int totalPages;
  final bool hasMore;

  const PagedArticles({
    required this.articles,
    required this.currentPage,
    required this.totalPages,
    required this.hasMore,
  });
}

// ==================== 数据生成（模拟 API）====================

const _categories = ['Flutter', 'Dart', 'Android', 'iOS', '前端', '后端'];
const _authors = ['张三', '李四', '王五', '赵六'];

/// 生成模拟文章数据
Future<List<Article>> _fetchArticlesFromServer(int page, int pageSize) async {
  // 模拟网络延迟
  await Future.delayed(const Duration(seconds: 2));

  // 模拟偶尔失败（第3次请求触发）
  if (page == 3 && DateTime.now().second % 4 == 0) {
    throw Exception('服务器错误，请稍后重试');
  }

  // 生成该页数据
  final startId = (page - 1) * pageSize + 1;
  return List.generate(pageSize, (i) {
    final id = startId + i;
    final categoryIndex = id % _categories.length;
    return Article(
      id: id,
      title: '${_categories[categoryIndex]} 技术分享第 $id 期',
      content: '这是关于 ${_categories[categoryIndex]} 的深度技术文章，'
          '涵盖了核心概念、最佳实践和实战案例...',
      author: _authors[id % _authors.length],
      category: _categories[categoryIndex],
      publishedAt: DateTime.now().subtract(Duration(hours: id * 3)),
    );
  });
}

// ==================== AsyncNotifier 定义 ====================

/// 文章列表 AsyncNotifier
/// AsyncNotifierProvider 用于管理复杂的异步状态
///
/// Riverpod 2.x 写法：
/// 1. 继承 AsyncNotifier<State>
/// 2. build() 是 async 方法，返回 Future<State>（初始加载）
/// 3. 其他方法可以使用 await 进行异步操作
class ArticlesNotifier extends AsyncNotifier<PagedArticles> {
  static const _pageSize = 10;
  static const _totalPages = 5; // 模拟共5页

  /// build() 是初始化方法，首次加载第一页
  @override
  Future<PagedArticles> build() async {
    return _loadPage(1);
  }

  /// 加载指定页（内部方法）
  Future<PagedArticles> _loadPage(int page) async {
    final articles = await _fetchArticlesFromServer(page, _pageSize);
    return PagedArticles(
      articles: articles,
      currentPage: page,
      totalPages: _totalPages,
      hasMore: page < _totalPages,
    );
  }

  /// 下拉刷新（重置到第1页）
  Future<void> refresh() async {
    // 设置为 loading 状态
    state = const AsyncValue.loading();
    // 重新加载第一页
    state = await AsyncValue.guard(() => _loadPage(1));
  }

  /// 加载更多（下一页数据追加到列表）
  Future<void> loadMore() async {
    // 必须有当前数据才能加载更多
    final current = state.valueOrNull;
    if (current == null || !current.hasMore) return;

    // 在加载时保留旧数据（不显示全屏 loading）
    // AsyncValue.data 的第二个参数 isRefreshing 控制是否显示刷新指示器
    state = AsyncData(current); // 保持当前数据不变

    try {
      final nextPage = await _loadPage(current.currentPage + 1);
      // 合并新旧数据
      state = AsyncData(PagedArticles(
        articles: [...current.articles, ...nextPage.articles],
        currentPage: nextPage.currentPage,
        totalPages: nextPage.totalPages,
        hasMore: nextPage.hasMore,
      ));
    } catch (e) {
      // 加载更多失败时，恢复原数据并显示错误提示
      state = AsyncData(current);
      // 通过 Error provider 传递错误（这里简化处理）
      rethrow;
    }
  }
}

/// AsyncNotifierProvider 定义
final articlesProvider =
    AsyncNotifierProvider<ArticlesNotifier, PagedArticles>(
        ArticlesNotifier.new);

/// 加载更多状态（本地状态，是否正在加载更多）
final loadingMoreProvider = StateProvider<bool>((ref) => false);

// ==================== UI 页面 ====================

/// 第2.7章：AsyncNotifierProvider（分页列表）演示页面
class Phase2AsyncNotifierProviderPage extends ConsumerWidget {
  const Phase2AsyncNotifierProviderPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('2.7 AsyncNotifierProvider'),
        backgroundColor: const Color(0xFF2196F3),
        foregroundColor: Colors.white,
      ),
      body: const Column(
        children: [
          _ConceptCard(),
          Expanded(child: _ArticlesList()),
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
      margin: const EdgeInsets.all(12),
      color: Theme.of(context).colorScheme.primaryContainer,
      child: const Padding(
        padding: EdgeInsets.all(12),
        child: Text(
          'AsyncNotifierProvider = 复杂业务逻辑 + 异步操作\n'
          '• build() 是 async 的初始加载方法\n'
          '• 其他方法可以 await 并更新 state\n'
          '• 支持：下拉刷新、分页加载、错误重试',
          style: TextStyle(fontSize: 12, height: 1.5),
        ),
      ),
    );
  }
}

/// 文章列表主体
class _ArticlesList extends ConsumerStatefulWidget {
  const _ArticlesList();

  @override
  ConsumerState<_ArticlesList> createState() => _ArticlesListState();
}

class _ArticlesListState extends ConsumerState<_ArticlesList> {
  bool _loadingMore = false;
  String? _loadMoreError;

  @override
  Widget build(BuildContext context) {
    final asyncArticles = ref.watch(articlesProvider);

    return asyncArticles.when(
      // 初始加载状态
      loading: () => const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('加载文章列表...'),
          ],
        ),
      ),
      // 加载成功
      data: (pagedData) => _buildList(pagedData),
      // 加载失败
      error: (error, _) => _ErrorView(
        error: error.toString(),
        onRetry: () => ref.invalidate(articlesProvider),
      ),
    );
  }

  Widget _buildList(PagedArticles pagedData) {
    return RefreshIndicator(
      // 下拉刷新
      onRefresh: () => ref.read(articlesProvider.notifier).refresh(),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: pagedData.articles.length + 1, // +1 用于底部加载更多按钮
        itemBuilder: (context, index) {
          // 最后一项：加载更多 / 已加载完
          if (index == pagedData.articles.length) {
            return _LoadMoreSection(
              hasMore: pagedData.hasMore,
              isLoading: _loadingMore,
              error: _loadMoreError,
              currentPage: pagedData.currentPage,
              totalPages: pagedData.totalPages,
              onLoadMore: () => _loadMore(),
            );
          }

          return _ArticleCard(article: pagedData.articles[index]);
        },
      ),
    );
  }

  Future<void> _loadMore() async {
    if (_loadingMore) return;
    setState(() {
      _loadingMore = true;
      _loadMoreError = null;
    });

    try {
      await ref.read(articlesProvider.notifier).loadMore();
    } catch (e) {
      setState(() => _loadMoreError = e.toString());
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }
}

/// 文章卡片
class _ArticleCard extends StatelessWidget {
  final Article article;

  const _ArticleCard({required this.article});

  static const _categoryColors = {
    'Flutter': Colors.blue,
    'Dart': Colors.indigo,
    'Android': Colors.green,
    'iOS': Colors.grey,
    '前端': Colors.orange,
    '后端': Colors.purple,
  };

  @override
  Widget build(BuildContext context) {
    final categoryColor = _categoryColors[article.category] ?? Colors.blue;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 标题 + 分类
            Row(
              children: [
                Expanded(
                  child: Text(
                    article.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: categoryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    article.category,
                    style: TextStyle(
                      color: categoryColor,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            // 内容摘要
            Text(
              article.content,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            // 作者 + 时间
            Row(
              children: [
                CircleAvatar(
                  radius: 10,
                  backgroundColor: categoryColor.withOpacity(0.2),
                  child: Text(
                    article.author[0],
                    style: TextStyle(
                        color: categoryColor, fontSize: 10),
                  ),
                ),
                const SizedBox(width: 6),
                Text(article.author,
                    style: const TextStyle(fontSize: 11, color: Colors.grey)),
                const SizedBox(width: 12),
                Text(
                  _formatDate(article.publishedAt),
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
                const Spacer(),
                Text(
                  '#${article.id}',
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inHours < 1) return '${diff.inMinutes}分钟前';
    if (diff.inDays < 1) return '${diff.inHours}小时前';
    return '${diff.inDays}天前';
  }
}

/// 加载更多区域
class _LoadMoreSection extends StatelessWidget {
  final bool hasMore;
  final bool isLoading;
  final String? error;
  final int currentPage;
  final int totalPages;
  final VoidCallback onLoadMore;

  const _LoadMoreSection({
    required this.hasMore,
    required this.isLoading,
    required this.error,
    required this.currentPage,
    required this.totalPages,
    required this.onLoadMore,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          Text(
            '第 $currentPage / $totalPages 页',
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          if (error != null) ...[
            Text(
              '加载失败：$error',
              style: const TextStyle(color: Colors.red, fontSize: 12),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: onLoadMore,
              child: const Text('重试'),
            ),
          ] else if (isLoading)
            const Column(
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 8),
                Text('加载更多...', style: TextStyle(color: Colors.grey)),
              ],
            )
          else if (hasMore)
            ElevatedButton.icon(
              onPressed: onLoadMore,
              icon: const Icon(Icons.expand_more),
              label: const Text('加载更多'),
            )
          else
            const Text(
              '已加载全部内容',
              style: TextStyle(color: Colors.grey),
            ),
        ],
      ),
    );
  }
}

/// 错误视图
class _ErrorView extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;

  const _ErrorView({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              '加载失败',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(color: Colors.red),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('重新加载'),
            ),
          ],
        ),
      ),
    );
  }
}
