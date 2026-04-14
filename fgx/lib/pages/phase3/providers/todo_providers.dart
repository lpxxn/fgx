import 'package:flutter_riverpod/flutter_riverpod.dart';

// ===== TodoItem 模型 =====

/// Todo 项目数据模型
class TodoItem {
  final String id;
  final String title;
  final bool completed;
  final DateTime createdAt;

  const TodoItem({
    required this.id,
    required this.title,
    required this.completed,
    required this.createdAt,
  });

  /// 创建修改后的副本（不可变数据更新模式）
  TodoItem copyWith({
    String? id,
    String? title,
    bool? completed,
    DateTime? createdAt,
  }) {
    return TodoItem(
      id: id ?? this.id,
      title: title ?? this.title,
      completed: completed ?? this.completed,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TodoItem &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          completed == other.completed;

  @override
  int get hashCode => id.hashCode ^ title.hashCode ^ completed.hashCode;
}

// ===== 筛选状态枚举 =====

/// Todo 筛选条件
enum TodoFilterState {
  all, // 全部
  active, // 未完成
  completed, // 已完成
}

// ===== Todo 筛选 Provider =====

/// 存储当前筛选条件，使用 StateProvider（简单状态）
final todoFilterProvider = StateProvider<TodoFilterState>((ref) {
  return TodoFilterState.all; // 默认显示全部
});

// ===== TodoNotifier（使用 Riverpod 2.x 的 Notifier）=====

/// 管理 Todo 列表的 Notifier
/// 注意：Riverpod 2.x 中使用 Notifier 替代已弃用的 StateNotifier
class TodoNotifier extends Notifier<List<TodoItem>> {
  @override
  List<TodoItem> build() {
    // 初始数据：提供几条示例 Todo
    return [
      TodoItem(
        id: '1',
        title: '学习 Flutter Riverpod 基础',
        completed: true,
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
      TodoItem(
        id: '2',
        title: '完成第三阶段实战项目',
        completed: false,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      TodoItem(
        id: '3',
        title: '研究 autoDispose 和 family 修饰符',
        completed: false,
        createdAt: DateTime.now(),
      ),
    ];
  }

  /// 添加新的 Todo
  void addTodo(String title) {
    if (title.trim().isEmpty) return;
    final newTodo = TodoItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title.trim(),
      completed: false,
      createdAt: DateTime.now(),
    );
    // 不可变更新：创建新列表
    state = [...state, newTodo];
  }

  /// 删除 Todo（按 id）
  void removeTodo(String id) {
    state = state.where((todo) => todo.id != id).toList();
  }

  /// 切换 Todo 完成状态
  void toggleTodo(String id) {
    state = state.map((todo) {
      if (todo.id == id) {
        return todo.copyWith(completed: !todo.completed);
      }
      return todo;
    }).toList();
  }

  /// 编辑 Todo 标题
  void editTodo(String id, String newTitle) {
    if (newTitle.trim().isEmpty) return;
    state = state.map((todo) {
      if (todo.id == id) {
        return todo.copyWith(title: newTitle.trim());
      }
      return todo;
    }).toList();
  }

  /// 清除所有已完成的 Todo
  void clearCompleted() {
    state = state.where((todo) => !todo.completed).toList();
  }
}

/// TodoList 的 NotifierProvider
/// 注意：Riverpod 2.x 使用 NotifierProvider 替代已弃用的 StateNotifierProvider
final todoListProvider = NotifierProvider<TodoNotifier, List<TodoItem>>(
  TodoNotifier.new,
);

// ===== 派生 Provider：过滤后的 Todo 列表 =====

/// 根据筛选条件派生出过滤后的列表
/// 这个 Provider 依赖两个其他 Provider（展示 Provider 间联动）
final filteredTodosProvider = Provider<List<TodoItem>>((ref) {
  // 监听筛选条件
  final filter = ref.watch(todoFilterProvider);
  // 监听完整列表
  final todos = ref.watch(todoListProvider);

  // 根据筛选条件返回对应数据
  switch (filter) {
    case TodoFilterState.all:
      return todos;
    case TodoFilterState.active:
      return todos.where((todo) => !todo.completed).toList();
    case TodoFilterState.completed:
      return todos.where((todo) => todo.completed).toList();
  }
});

// ===== 统计 Provider =====

/// 返回 Todo 统计数据（总数、已完成数、未完成数）
final todoStatsProvider = Provider<Map<String, int>>((ref) {
  final todos = ref.watch(todoListProvider);
  final completedCount = todos.where((todo) => todo.completed).length;

  return {
    'total': todos.length,
    'completed': completedCount,
    'active': todos.length - completedCount,
  };
});
