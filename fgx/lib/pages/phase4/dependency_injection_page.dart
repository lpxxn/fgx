import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ===== 数据模型 =====

/// 用户模型
class User {
  final int id;
  final String name;
  final String email;

  const User({required this.id, required this.name, required this.email});
}

// ===== Repository 接口（抽象类）=====

/// 定义数据访问的契约（接口）
/// UI 层和 Notifier 层只依赖此接口，不关心具体实现
abstract class UserRepository {
  /// 获取所有用户
  Future<List<User>> getUsers();

  /// 按 ID 获取用户
  Future<User?> getUserById(int id);

  /// 创建用户
  Future<User> createUser({required String name, required String email});
}

// ===== Mock 实现（测试用）=====

/// Mock 实现：用于测试，返回固定数据，无需网络
class MockUserRepository implements UserRepository {
  // 模拟内存数据库
  final List<User> _users = [
    const User(id: 1, name: 'Mock 张三', email: 'mock.zhang@test.com'),
    const User(id: 2, name: 'Mock 李四', email: 'mock.li@test.com'),
  ];

  @override
  Future<List<User>> getUsers() async {
    await Future.delayed(const Duration(milliseconds: 300)); // 模拟延迟
    return List.from(_users);
  }

  @override
  Future<User?> getUserById(int id) async {
    return _users.where((u) => u.id == id).firstOrNull;
  }

  @override
  Future<User> createUser({required String name, required String email}) async {
    final newUser = User(
      id: _users.length + 1,
      name: name,
      email: email,
    );
    _users.add(newUser);
    return newUser;
  }
}

// ===== "真实" 实现（模拟生产环境）=====

/// 真实实现：模拟调用后端 API
class RealUserRepository implements UserRepository {
  final List<User> _remoteData = [
    const User(id: 1, name: '真实 Alice', email: 'alice@prod.com'),
    const User(id: 2, name: '真实 Bob', email: 'bob@prod.com'),
    const User(id: 3, name: '真实 Charlie', email: 'charlie@prod.com'),
  ];

  @override
  Future<List<User>> getUsers() async {
    await Future.delayed(const Duration(seconds: 1)); // 模拟真实网络延迟
    return List.from(_remoteData);
  }

  @override
  Future<User?> getUserById(int id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _remoteData.where((u) => u.id == id).firstOrNull;
  }

  @override
  Future<User> createUser({required String name, required String email}) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final newUser = User(
      id: _remoteData.length + 1,
      name: name,
      email: email,
    );
    _remoteData.add(newUser);
    return newUser;
  }
}

// ===== Riverpod Provider 定义 =====

/// Repository Provider：提供 UserRepository 实例
/// 默认使用 RealUserRepository，测试时通过 override 替换为 MockUserRepository
///
/// 这就是 Riverpod 替代 Service Locator 的方式！
final userRepositoryProvider = Provider<UserRepository>((ref) {
  return RealUserRepository(); // 生产环境默认使用真实实现
});

/// 控制当前使用的实现（Mock 或 Real）
final usesMockProvider = StateProvider<bool>((ref) => false);

/// 用户列表 Notifier
class UserListNotifier extends AsyncNotifier<List<User>> {
  @override
  Future<List<User>> build() async {
    // 依赖 Repository（通过 Provider 注入，不直接 new）
    final repository = ref.watch(userRepositoryProvider);
    return repository.getUsers();
  }

  Future<void> addUser(String name, String email) async {
    final repository = ref.read(userRepositoryProvider);
    await repository.createUser(name: name, email: email);
    // 刷新列表
    ref.invalidateSelf();
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
  }
}

/// 用户列表 Provider
final userListProvider =
    AsyncNotifierProvider<UserListNotifier, List<User>>(UserListNotifier.new);

// ===== 依赖注入演示页面 =====

/// 演示 Riverpod 依赖注入：
/// 1. 定义 Repository 接口
/// 2. Mock 和真实两种实现
/// 3. 通过 Provider override 切换实现（无需修改业务代码）
class DependencyInjectionPage extends StatelessWidget {
  const DependencyInjectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('第四阶段：依赖注入'),
        backgroundColor: colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 概念说明
            _buildConceptCard(colorScheme),
            const SizedBox(height: 16),

            // 实现切换开关
            _ImplementationSwitcher(),
            const SizedBox(height: 16),

            // 用户列表（展示依赖注入效果）
            _UserListSection(),
            const SizedBox(height: 16),

            // 依赖树图示
            _buildDependencyTree(colorScheme),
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
                Icon(Icons.device_hub, color: colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Riverpod 依赖注入',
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
              '传统依赖注入用 Service Locator（如 GetIt）：\n'
              '  GetIt.instance.registerSingleton<Repo>(MockRepo())\n\n'
              'Riverpod 方式更优雅：\n'
              '  • 用 Provider 提供依赖\n'
              '  • 测试时用 override 替换\n'
              '  • 依赖关系在编译时可追踪\n'
              '  • 不需要全局 Service Locator',
              style: TextStyle(fontSize: 13, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDependencyTree(ColorScheme colorScheme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '依赖层次结构',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                '┌─────────────────────────────┐\n'
                '│   UI Layer (Widget)          │  ref.watch(userListProvider)\n'
                '├─────────────────────────────┤\n'
                '│   Notifier Layer             │  ref.watch(userRepositoryProvider)\n'
                '│   (UserListNotifier)         │\n'
                '├─────────────────────────────┤\n'
                '│   Repository Layer           │  implements UserRepository\n'
                '│   (RealUserRepository)       │\n'
                '├─────────────────────────────┤\n'
                '│   Data Source Layer          │  HTTP / DB / Cache\n'
                '│   (模拟远程 API)              │\n'
                '└─────────────────────────────┘',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11,
                  color: Colors.greenAccent,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '测试时只需在最底层 override：\n'
              'ProviderContainer(overrides: [\n'
              '  userRepositoryProvider.overrideWithValue(MockUserRepository()),\n'
              '])',
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 11,
                color: colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===== 实现切换组件 =====

class _ImplementationSwitcher extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usesMock = ref.watch(usesMockProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '切换实现',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    usesMock ? '当前：Mock 实现（快速，固定数据）' : '当前：真实实现（慢1秒，3条数据）',
                    style: TextStyle(
                      color: usesMock ? Colors.orange : Colors.green,
                    ),
                  ),
                ),
                Switch(
                  value: usesMock,
                  onChanged: (value) {
                    ref.read(usesMockProvider.notifier).state = value;
                    // 演示注意：实际的 override 需要在 ProviderScope 层面做
                    // 这里只是切换标记，刷新列表以展示不同数据
                    ref.invalidate(userListProvider);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(value
                            ? '切换到 Mock 实现（实际项目在 ProviderScope 层 override）'
                            : '切换到真实实现'),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                '// 测试中 override 的方式：\n'
                'ProviderContainer(\n'
                '  overrides: [\n'
                '    userRepositoryProvider.overrideWithValue(\n'
                '      MockUserRepository(),\n'
                '    ),\n'
                '  ],\n'
                ');',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11,
                  color: Colors.greenAccent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===== 用户列表展示区域 =====

class _UserListSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersAsync = ref.watch(userListProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  '用户列表',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: () => ref.invalidate(userListProvider),
                  tooltip: '刷新',
                ),
              ],
            ),
            const SizedBox(height: 8),
            usersAsync.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Column(
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 8),
                      Text('从 Repository 加载用户...'),
                    ],
                  ),
                ),
              ),
              error: (e, _) => ListTile(
                leading: const Icon(Icons.error, color: Colors.red),
                title: Text('加载失败: $e'),
                trailing: TextButton(
                  onPressed: () => ref.invalidate(userListProvider),
                  child: const Text('重试'),
                ),
              ),
              data: (users) => Column(
                children: users
                    .map(
                      (user) => ListTile(
                        leading: CircleAvatar(
                          backgroundColor: colorScheme.primaryContainer,
                          child: Text(
                            user.name[0],
                            style: TextStyle(color: colorScheme.primary),
                          ),
                        ),
                        title: Text(user.name),
                        subtitle: Text(user.email),
                        trailing: Text(
                          '#${user.id}',
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
