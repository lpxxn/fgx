import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ===== 完整的分层架构示例：User Profile 功能 =====

// ---- Data Source Layer（数据源层）----

/// 模拟本地数据库或远程 API 的原始数据
class UserDataSource {
  /// 模拟从 API 获取原始 JSON 数据
  Future<Map<String, dynamic>> fetchUserJson(int userId) async {
    await Future.delayed(const Duration(milliseconds: 800));
    // 模拟原始 JSON 数据（真实项目来自 HTTP 响应）
    return {
      'id': userId,
      'name': '用户 #$userId',
      'email': 'user$userId@example.com',
      'avatar': '👤',
      'bio': '这是用户 #$userId 的个人简介。',
      'followersCount': userId * 100,
      'followingCount': userId * 50,
      'postsCount': userId * 10,
    };
  }

  /// 模拟更新用户资料
  Future<bool> updateUserJson(int userId, Map<String, dynamic> data) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return true; // 模拟成功
  }
}

// ---- Repository Layer（仓库层）----

/// 用户资料模型（Domain Model）
class UserProfile {
  final int id;
  final String name;
  final String email;
  final String avatar;
  final String bio;
  final int followersCount;
  final int followingCount;
  final int postsCount;

  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.avatar,
    required this.bio,
    required this.followersCount,
    required this.followingCount,
    required this.postsCount,
  });

  UserProfile copyWith({String? bio, String? name}) {
    return UserProfile(
      id: id,
      name: name ?? this.name,
      email: email,
      avatar: avatar,
      bio: bio ?? this.bio,
      followersCount: followersCount,
      followingCount: followingCount,
      postsCount: postsCount,
    );
  }
}

/// 用户 Repository 接口（抽象）
abstract class UserProfileRepository {
  Future<UserProfile> getUserProfile(int userId);
  Future<bool> updateBio(int userId, String newBio);
}

/// 用户 Repository 实现（负责数据转换）
class UserProfileRepositoryImpl implements UserProfileRepository {
  final UserDataSource _dataSource;

  UserProfileRepositoryImpl(this._dataSource);

  @override
  Future<UserProfile> getUserProfile(int userId) async {
    // 从数据源获取原始数据
    final json = await _dataSource.fetchUserJson(userId);
    // 转换为领域模型（数据映射）
    return UserProfile(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      avatar: json['avatar'] as String,
      bio: json['bio'] as String,
      followersCount: json['followersCount'] as int,
      followingCount: json['followingCount'] as int,
      postsCount: json['postsCount'] as int,
    );
  }

  @override
  Future<bool> updateBio(int userId, String newBio) async {
    return _dataSource.updateUserJson(userId, {'bio': newBio});
  }
}

// ---- Notifier Layer（业务逻辑层）----

/// User Profile 的 Notifier（业务逻辑层）
/// 依赖 Repository，不直接依赖 DataSource
class UserProfileNotifier extends AsyncNotifier<UserProfile> {
  static const int _defaultUserId = 1; // 演示用固定 ID

  @override
  Future<UserProfile> build() async {
    // 依赖注入：通过 Provider 获取 Repository
    final repository = ref.watch(userProfileRepositoryProvider);
    return repository.getUserProfile(_defaultUserId);
  }

  /// 更新个人简介
  Future<void> updateBio(String newBio) async {
    final repository = ref.read(userProfileRepositoryProvider);

    // 乐观更新：先更新本地状态，再同步到服务器
    final currentProfile = state.valueOrNull;
    if (currentProfile == null) return;

    state = AsyncData(currentProfile.copyWith(bio: newBio));

    try {
      await repository.updateBio(_defaultUserId, newBio);
    } catch (e) {
      // 失败时回滚
      state = AsyncData(currentProfile);
    }
  }

  /// 刷新数据
  Future<void> refresh() async {
    ref.invalidateSelf();
  }
}

// ---- Provider Layer（Riverpod 连接层）----

/// 数据源 Provider
final userDataSourceProvider = Provider<UserDataSource>(
  (ref) => UserDataSource(),
  name: 'userDataSource',
);

/// Repository Provider（依赖 DataSource）
final userProfileRepositoryProvider = Provider<UserProfileRepository>(
  (ref) {
    final dataSource = ref.watch(userDataSourceProvider);
    return UserProfileRepositoryImpl(dataSource);
  },
  name: 'userProfileRepository',
);

/// Notifier Provider（依赖 Repository）
final userProfileProvider =
    AsyncNotifierProvider<UserProfileNotifier, UserProfile>(
  UserProfileNotifier.new,
);

// ===== 架构说明页面 =====

/// 展示 Repository 模式 + Riverpod 分层架构
class ArchitecturePage extends StatelessWidget {
  const ArchitecturePage({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('第四阶段：架构模式'),
        backgroundColor: colorScheme.inversePrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 架构图
          _buildArchitectureDiagram(colorScheme),
          const SizedBox(height: 16),

          // 各层说明
          _buildLayerDescriptions(colorScheme),
          const SizedBox(height: 16),

          // 完整示例：User Profile
          const _UserProfileDemo(),
          const SizedBox(height: 16),

          // 测试策略
          _buildTestingStrategy(colorScheme),
        ],
      ),
    );
  }

  Widget _buildArchitectureDiagram(ColorScheme colorScheme) {
    return Card(
      color: colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.layers, color: colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Riverpod 分层架构',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // 架构图（ASCII 风格）
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                '''
┌──────────────────────────────────────────┐
│  🎨  UI Layer（Widget / ConsumerWidget）  │
│  • ref.watch() 监听 Provider              │
│  • ref.read().method() 触发业务逻辑       │
│  • 只负责展示，不含业务逻辑               │
└───────────────────┬──────────────────────┘
                    │ watch / read
┌───────────────────▼──────────────────────┐
│  ⚙️  Notifier Layer（业务逻辑层）         │
│  • 继承 Notifier / AsyncNotifier          │
│  • 协调数据流，处理业务规则               │
│  • 依赖 Repository（不直接用 DataSource） │
└───────────────────┬──────────────────────┘
                    │ read / watch
┌───────────────────▼──────────────────────┐
│  📦  Repository Layer（数据访问层）       │
│  • 定义接口（abstract class）             │
│  • 负责数据映射（JSON → Model）           │
│  • 聚合多个 DataSource                    │
└───────────────────┬──────────────────────┘
                    │ call methods
┌───────────────────▼──────────────────────┐
│  💾  Data Source Layer（数据源层）        │
│  • HTTP API / 本地数据库 / SharedPref    │
│  • 只处理原始数据格式                     │
└──────────────────────────────────────────┘''',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11,
                  color: Colors.greenAccent,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLayerDescriptions(ColorScheme colorScheme) {
    final layers = [
      (
        icon: Icons.brush,
        color: Colors.blue,
        title: 'UI Layer',
        desc: 'Widget 只负责渲染。通过 ref.watch() 读取数据，通过 ref.read().method() 触发操作。不含任何业务逻辑。',
        testing: '用 WidgetTester + ProviderScope(overrides: [...]) 测试',
      ),
      (
        icon: Icons.settings,
        color: Colors.purple,
        title: 'Notifier Layer',
        desc: '业务逻辑的所在地。协调多个数据源，处理业务规则（如乐观更新、缓存策略）。',
        testing: '用 ProviderContainer 直接测试，mock Repository',
      ),
      (
        icon: Icons.inventory_2,
        color: Colors.teal,
        title: 'Repository Layer',
        desc: '定义数据访问接口（abstract class）。实现负责数据格式转换（JSON → Model）。屏蔽底层存储细节。',
        testing: '用 ProviderContainer override DataSource 进行单元测试',
      ),
      (
        icon: Icons.storage,
        color: Colors.orange,
        title: 'Data Source Layer',
        desc: '处理具体的数据获取方式：HTTP 请求、SQLite、SharedPreferences 等。只处理原始数据格式。',
        testing: '独立单元测试，mock HTTP 客户端',
      ),
    ];

    return Column(
      children: layers.map((layer) {
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: layer.color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(layer.icon, color: layer.color, size: 20),
            ),
            title: Text(
              layer.title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(layer.desc, style: const TextStyle(fontSize: 12)),
                const SizedBox(height: 4),
                Text(
                  '测试：${layer.testing}',
                  style: TextStyle(
                    fontSize: 11,
                    color: layer.color,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
            isThreeLine: true,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTestingStrategy(ColorScheme colorScheme) {
    return Card(
      color: colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.science, color: colorScheme.secondary),
                const SizedBox(width: 8),
                Text(
                  '各层测试策略',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: colorScheme.secondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                '''// 测试 Notifier（mock Repository）
test('更新 bio 应乐观更新', () async {
  final container = ProviderContainer(
    overrides: [
      userProfileRepositoryProvider.overrideWithValue(
        MockUserProfileRepository(),
      ),
    ],
  );
  await container.read(userProfileProvider.future);
  await container
      .read(userProfileProvider.notifier)
      .updateBio('新简介');
  final profile = container.read(userProfileProvider).value!;
  expect(profile.bio, equals('新简介'));
  container.dispose();
});

// 测试 Repository（mock DataSource）
test('getUserProfile 应正确映射数据', () async {
  final repo = UserProfileRepositoryImpl(
    MockUserDataSource(),
  );
  final profile = await repo.getUserProfile(1);
  expect(profile.id, equals(1));
  expect(profile.name, isNotEmpty);
});''',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11,
                  color: Colors.greenAccent,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===== User Profile 完整示例 UI =====

/// 展示完整数据流的 User Profile 功能演示
class _UserProfileDemo extends ConsumerStatefulWidget {
  const _UserProfileDemo();

  @override
  ConsumerState<_UserProfileDemo> createState() => _UserProfileDemoState();
}

class _UserProfileDemoState extends ConsumerState<_UserProfileDemo> {
  bool _isEditingBio = false;
  late TextEditingController _bioController;

  @override
  void initState() {
    super.initState();
    _bioController = TextEditingController();
  }

  @override
  void dispose() {
    _bioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(userProfileProvider);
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
                  '完整示例：User Profile',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const Spacer(),
                // 刷新按钮
                IconButton(
                  icon: const Icon(Icons.refresh, size: 18),
                  tooltip: '刷新（重新走完整数据流）',
                  onPressed: () =>
                      ref.read(userProfileProvider.notifier).refresh(),
                ),
              ],
            ),
            const Text(
              'UI → Notifier → Repository → DataSource',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            userAsync.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Column(
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 8),
                      Text('DataSource → Repository → Notifier → UI'),
                    ],
                  ),
                ),
              ),
              error: (e, _) => ListTile(
                leading: const Icon(Icons.error, color: Colors.red),
                title: Text('加载失败: $e'),
              ),
              data: (profile) => Column(
                children: [
                  // 用户基本信息
                  Row(
                    children: [
                      Text(profile.avatar, style: const TextStyle(fontSize: 48)),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              profile.email,
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // 统计数字
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StatColumn(
                          label: '帖子', count: profile.postsCount),
                      _StatColumn(
                          label: '关注者', count: profile.followersCount),
                      _StatColumn(
                          label: '关注中', count: profile.followingCount),
                    ],
                  ),
                  const Divider(height: 20),

                  // 个人简介（可编辑）
                  Row(
                    children: [
                      const Text(
                        '个人简介',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: () {
                          if (_isEditingBio) {
                            // 保存
                            ref
                                .read(userProfileProvider.notifier)
                                .updateBio(_bioController.text);
                          } else {
                            // 开始编辑
                            _bioController.text = profile.bio;
                          }
                          setState(() => _isEditingBio = !_isEditingBio);
                        },
                        icon: Icon(
                          _isEditingBio ? Icons.check : Icons.edit,
                          size: 16,
                        ),
                        label: Text(_isEditingBio ? '保存' : '编辑'),
                      ),
                    ],
                  ),
                  _isEditingBio
                      ? TextField(
                          controller: _bioController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            hintText: '输入个人简介...',
                          ),
                        )
                      : Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(profile.bio),
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String label;
  final int count;

  const _StatColumn({required this.label, required this.count});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          count.toString(),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }
}
