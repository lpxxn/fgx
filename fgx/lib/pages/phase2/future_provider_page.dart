import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ==================== 数据模型 ====================

/// 用户信息模型
class UserInfo {
  final int id;
  final String name;
  final String email;
  final int age;
  final String avatar;

  const UserInfo({
    required this.id,
    required this.name,
    required this.email,
    required this.age,
    required this.avatar,
  });
}

// ==================== Provider 定义 ====================

/// 用户信息 FutureProvider
/// FutureProvider<T> 用于处理单次异步操作（一次性加载）
/// 返回 AsyncValue<T>，包含 loading/data/error 三种状态
final userInfoProvider = FutureProvider<UserInfo>((ref) async {
  // 模拟网络请求延迟（3秒）
  await Future.delayed(const Duration(seconds: 3));

  // 模拟 50% 概率失败
  // 通过 DateTime.now().second 的奇偶来模拟随机
  if (DateTime.now().second % 3 == 0) {
    throw Exception('网络连接超时，请检查网络后重试');
  }

  // 返回模拟用户数据
  return const UserInfo(
    id: 1001,
    name: '张三',
    email: 'zhangsan@example.com',
    age: 28,
    avatar: 'ZS',
  );
});

/// 带参数版本（使用 family，第四阶段详细讲）
/// 这里简单演示根据 ID 获取不同用户
final userByIdProvider = FutureProvider.family<UserInfo, int>((ref, userId) async {
  await Future.delayed(const Duration(seconds: 2));

  final users = {
    1: const UserInfo(id: 1, name: '张三', email: 'zhang@example.com', age: 28, avatar: 'ZS'),
    2: const UserInfo(id: 2, name: '李四', email: 'li@example.com', age: 32, avatar: 'LS'),
    3: const UserInfo(id: 3, name: '王五', email: 'wang@example.com', age: 25, avatar: 'WW'),
  };

  final user = users[userId];
  if (user == null) throw Exception('用户 #$userId 不存在');
  return user;
});

// ==================== UI 页面 ====================

/// 第2.4章：FutureProvider（异步加载）演示页面
class Phase2FutureProviderPage extends ConsumerWidget {
  const Phase2FutureProviderPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('2.4 FutureProvider（异步加载）'),
        backgroundColor: const Color(0xFF2196F3),
        foregroundColor: Colors.white,
        actions: [
          // 刷新按钮：使用 ref.invalidate 让 Provider 重新执行
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: '刷新数据',
            onPressed: () {
              // ref.invalidate：使 Provider 失效，下次 watch 时重新执行
              ref.invalidate(userInfoProvider);
            },
          ),
        ],
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ConceptCard(),
            SizedBox(height: 16),
            _UserInfoCard(),
            SizedBox(height: 16),
            _AsyncValueExplainCard(),
            SizedBox(height: 16),
            _MultiUserDemo(),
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
            Text('FutureProvider 特点',
                style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text(
              '• 自动管理 Future 的生命周期\n'
              '• 返回 AsyncValue<T>，包含 loading/data/error\n'
              '• 自动缓存结果，不会重复请求\n'
              '• ref.invalidate() 可强制刷新\n'
              '• 适合：初始化数据加载、一次性 API 请求',
              style: TextStyle(fontSize: 13, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}

/// 用户信息卡片（核心演示）
class _UserInfoCard extends ConsumerWidget {
  const _UserInfoCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ref.watch 返回 AsyncValue<UserInfo>
    // AsyncValue 有三种状态：loading / data / error
    final asyncUser = ref.watch(userInfoProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('用户信息加载（模拟 3 秒请求）',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 16),

            // 方式一：使用 when 方法处理所有状态（推荐）
            asyncUser.when(
              // 加载中
              loading: () => const _LoadingWidget(),
              // 加载成功
              data: (user) => _UserCard(user: user),
              // 加载失败
              error: (error, stackTrace) => _ErrorWidget(error: error.toString()),
            ),

            const SizedBox(height: 16),
            // 手动刷新按钮
            ElevatedButton.icon(
              onPressed: () => ref.invalidate(userInfoProvider),
              icon: const Icon(Icons.refresh),
              label: const Text('刷新（重新请求）'),
            ),
            const SizedBox(height: 4),
            const Text(
              '注：每次刷新有约1/3概率失败（模拟网络不稳定）',
              style: TextStyle(fontSize: 11, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// AsyncValue 三种状态说明卡片
class _AsyncValueExplainCard extends StatelessWidget {
  const _AsyncValueExplainCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('AsyncValue 处理方式',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            // 展示不同的处理方式
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                '// 方式1：when（最常用，处理所有状态）\n'
                'asyncUser.when(\n'
                '  loading: () => CircularProgressIndicator(),\n'
                '  data: (user) => Text(user.name),\n'
                '  error: (e, s) => Text("错误: \$e"),\n'
                ');\n\n'
                '// 方式2：if 判断\n'
                'if (asyncUser.isLoading) return Spinner();\n'
                'if (asyncUser.hasError) return ErrorView();\n'
                'final user = asyncUser.value!;\n\n'
                '// 方式3：maybeWhen（部分处理）\n'
                'asyncUser.maybeWhen(\n'
                '  data: (user) => Text(user.name),\n'
                '  orElse: () => Text("加载中..."),\n'
                ');',
                style: TextStyle(
                  fontSize: 11,
                  fontFamily: 'monospace',
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 多用户加载演示
class _MultiUserDemo extends ConsumerStatefulWidget {
  const _MultiUserDemo();

  @override
  ConsumerState<_MultiUserDemo> createState() => _MultiUserDemoState();
}

class _MultiUserDemoState extends ConsumerState<_MultiUserDemo> {
  int _selectedUserId = 1;

  @override
  Widget build(BuildContext context) {
    // family provider 可以根据参数获取不同数据
    final asyncUser = ref.watch(userByIdProvider(_selectedUserId));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('FutureProvider.family 演示',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            // 用户切换按钮
            Wrap(
              spacing: 8,
              children: [1, 2, 3].map((id) {
                return ElevatedButton(
                  onPressed: () => setState(() => _selectedUserId = id),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        _selectedUserId == id ? Colors.blue : Colors.grey[200],
                    foregroundColor:
                        _selectedUserId == id ? Colors.white : Colors.black,
                  ),
                  child: Text('用户 #$id'),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            // 显示选中用户的信息
            asyncUser.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(),
                ),
              ),
              data: (user) => _UserCard(user: user),
              error: (e, _) => _ErrorWidget(error: e.toString()),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== 子组件 ====================

/// 加载中组件
class _LoadingWidget extends StatelessWidget {
  const _LoadingWidget();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        SizedBox(height: 16),
        CircularProgressIndicator(),
        SizedBox(height: 12),
        Text('正在加载用户信息...', style: TextStyle(color: Colors.grey)),
        SizedBox(height: 4),
        Text('模拟 3 秒网络延迟', style: TextStyle(fontSize: 12, color: Colors.grey)),
        SizedBox(height: 16),
      ],
    );
  }
}

/// 用户信息展示卡
class _UserCard extends StatelessWidget {
  final UserInfo user;

  const _UserCard({required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.green.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          // 头像
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.blue,
            child: Text(
              user.avatar,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 16),
          // 信息
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      user.name,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        '加载成功',
                        style: TextStyle(color: Colors.white, fontSize: 11),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text('邮箱：${user.email}',
                    style: const TextStyle(fontSize: 13)),
                Text('年龄：${user.age} 岁',
                    style: const TextStyle(fontSize: 13)),
                Text('ID：#${user.id}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 错误展示组件
class _ErrorWidget extends StatelessWidget {
  final String error;

  const _ErrorWidget({required this.error});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '加载失败',
                  style: TextStyle(
                      color: Colors.red, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  error,
                  style:
                      const TextStyle(fontSize: 12, color: Colors.red),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
