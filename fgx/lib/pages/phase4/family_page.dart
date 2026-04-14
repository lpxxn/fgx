import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ===== 用户数据模型 =====

/// 用户详情模型
class UserDetail {
  final int id;
  final String name;
  final String email;
  final String role;
  final String avatar; // 用 emoji 代替图片
  final int followers;

  const UserDetail({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.avatar,
    required this.followers,
  });
}

// ===== 模拟用户数据 =====

/// 模拟获取用户详情（实际项目中为 API 调用）
Future<UserDetail> _fetchUserDetail(int userId) async {
  // 模拟网络延迟
  await Future.delayed(const Duration(milliseconds: 800));

  const users = {
    1: UserDetail(
      id: 1,
      name: '张三',
      email: 'zhangsan@example.com',
      role: '前端工程师',
      avatar: '👨‍💻',
      followers: 128,
    ),
    2: UserDetail(
      id: 2,
      name: '李四',
      email: 'lisi@example.com',
      role: 'Flutter 开发者',
      avatar: '👩‍💻',
      followers: 256,
    ),
    3: UserDetail(
      id: 3,
      name: '王五',
      email: 'wangwu@example.com',
      role: '全栈工程师',
      avatar: '🧑‍💻',
      followers: 512,
    ),
    4: UserDetail(
      id: 4,
      name: '赵六',
      email: 'zhaoliu@example.com',
      role: 'DevOps 工程师',
      avatar: '👨‍🔧',
      followers: 64,
    ),
    5: UserDetail(
      id: 5,
      name: '钱七',
      email: 'qianqi@example.com',
      role: '架构师',
      avatar: '👩‍🏫',
      followers: 1024,
    ),
  };

  if (!users.containsKey(userId)) {
    throw Exception('用户 #$userId 不存在');
  }
  return users[userId]!;
}

// ===== family Provider 定义 =====

/// 使用 family modifier 按 userId 获取不同用户的详情
/// 关键：同一个 Provider，不同参数 → 独立的 Provider 实例
///
/// FutureProvider.family<返回类型, 参数类型>
final userDetailProvider =
    FutureProvider.family<UserDetail, int>((ref, userId) {
  return _fetchUserDetail(userId);
});

// ===== Family 页面 =====

/// 演示 family modifier 的使用
class FamilyPage extends StatelessWidget {
  const FamilyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('第四阶段：family 修饰符'),
        backgroundColor: colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 原理说明
            _buildConceptCard(colorScheme),
            const SizedBox(height: 16),

            // 用户列表（1~5 号用户）
            Text(
              '用户列表（点击查看详情）',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            ...List.generate(
              5,
              (i) => _UserListTile(userId: i + 1),
            ),

            const SizedBox(height: 16),
            // 注意事项
            _buildNotesCard(colorScheme),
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
                Icon(Icons.family_restroom, color: colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'family 修饰符',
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
              '• family 让同一个 Provider 接受参数，产生独立实例\n'
              '• Provider.family<Type, Param>((ref, param) => ...)\n'
              '• 不同参数 → 不同缓存 → 各自独立更新\n'
              '• 适用于：按 ID 获取详情、按条件筛选等场景\n'
              '• 参数类型需重写 == 和 hashCode（或用基本类型）',
              style: TextStyle(fontSize: 13, height: 1.6),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                '// 定义\n'
                'final userDetailProvider =\n'
                '  FutureProvider.family<UserDetail, int>(\n'
                '    (ref, userId) => fetchUser(userId),\n'
                '  );\n\n'
                '// 使用（不同 userId → 不同实例）\n'
                'ref.watch(userDetailProvider(1)); // 用户1\n'
                'ref.watch(userDetailProvider(2)); // 用户2',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  color: Colors.greenAccent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesCard(ColorScheme colorScheme) {
    return Card(
      color: colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning_amber, color: colorScheme.secondary),
                const SizedBox(width: 8),
                Text(
                  '使用注意事项',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.secondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              '1. 参数若为自定义类，必须正确实现 == 和 hashCode\n'
              '2. 大量不同参数可能创建大量 Provider 实例，注意内存\n'
              '3. 搭配 autoDispose 可自动回收不再使用的实例\n'
              '4. family 参数应尽量简单（int、String、枚举）\n'
              '5. 可与 autoDispose 组合：FutureProvider.autoDispose.family',
              style: TextStyle(fontSize: 13, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}

// ===== 用户列表项组件 =====

class _UserListTile extends ConsumerWidget {
  final int userId;

  const _UserListTile({required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 使用 family provider（传入 userId 参数）
    final userAsync = ref.watch(userDetailProvider(userId));

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: userAsync.when(
        loading: () => const ListTile(
          leading: CircularProgressIndicator(),
          title: Text('加载中...'),
        ),
        error: (e, _) => ListTile(
          leading: const Icon(Icons.error, color: Colors.red),
          title: Text('加载失败: $e'),
        ),
        data: (user) => ListTile(
          leading: Text(user.avatar, style: const TextStyle(fontSize: 32)),
          title: Text(user.name),
          subtitle: Text(user.role),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.people_outline, size: 16, color: Colors.grey),
              const SizedBox(width: 4),
              Text(
                '${user.followers}',
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right),
            ],
          ),
          onTap: () => _showUserDetail(context, user),
        ),
      ),
    );
  }

  void _showUserDetail(BuildContext context, UserDetail user) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _UserDetailSheet(user: user),
    );
  }
}

// ===== 用户详情底部弹窗 =====

class _UserDetailSheet extends StatelessWidget {
  final UserDetail user;

  const _UserDetailSheet({required this.user});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 头部
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Text(user.avatar, style: const TextStyle(fontSize: 64)),
          const SizedBox(height: 12),
          Text(
            user.name,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          Text(
            user.role,
            style: TextStyle(color: colorScheme.primary, fontSize: 16),
          ),
          const SizedBox(height: 16),
          // 详情列表
          _InfoRow(icon: Icons.tag, label: 'ID', value: '#${user.id}'),
          _InfoRow(icon: Icons.email, label: '邮箱', value: user.email),
          _InfoRow(
            icon: Icons.people,
            label: '关注者',
            value: '${user.followers} 人',
          ),
          const SizedBox(height: 8),
          // family 说明
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '此用户通过 userDetailProvider(${user.id}) 加载\n'
              '每个 ID 对应独立的 Provider 实例和缓存',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey),
          const SizedBox(width: 8),
          Text('$label: ', style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
