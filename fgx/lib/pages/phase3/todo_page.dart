import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'providers/todo_providers.dart';

/// Todo 功能页
/// 演示要点：
/// 1. NotifierProvider 管理列表状态
/// 2. StateProvider 管理筛选条件
/// 3. Provider 派生过滤列表（跨 Provider 依赖）
/// 4. 统计 Provider 展示汇总数据
class TodoPage extends ConsumerStatefulWidget {
  const TodoPage({super.key});

  @override
  ConsumerState<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends ConsumerState<TodoPage> {
  // 输入框控制器
  final _textController = TextEditingController();
  // 输入框焦点
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  /// 添加新 Todo
  void _addTodo() {
    final title = _textController.text.trim();
    if (title.isEmpty) return;
    // 调用 Notifier 的 addTodo 方法
    ref.read(todoListProvider.notifier).addTodo(title);
    _textController.clear();
    _focusNode.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // 监听统计数据
    final stats = ref.watch(todoStatsProvider);
    // 监听过滤后的列表
    final filteredTodos = ref.watch(filteredTodosProvider);
    // 监听当前筛选条件
    final currentFilter = ref.watch(todoFilterProvider);

    return Column(
      children: [
        // ===== 统计栏 =====
        _buildStatsBar(stats, colorScheme),

        // ===== 筛选 Tab =====
        _buildFilterTabs(currentFilter, colorScheme),

        // ===== 输入区域 =====
        _buildInputArea(colorScheme),

        // ===== Todo 列表 =====
        Expanded(
          child: filteredTodos.isEmpty
              ? _buildEmptyState(currentFilter)
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 16),
                  itemCount: filteredTodos.length,
                  itemBuilder: (context, index) {
                    final todo = filteredTodos[index];
                    return _TodoItemTile(
                      key: ValueKey(todo.id),
                      todo: todo,
                    );
                  },
                ),
        ),
      ],
    );
  }

  /// 构建统计栏
  Widget _buildStatsBar(Map<String, int> stats, ColorScheme colorScheme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: colorScheme.surfaceContainerHighest,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatChip(
            label: '全部',
            count: stats['total'] ?? 0,
            color: colorScheme.primary,
          ),
          _StatChip(
            label: '未完成',
            count: stats['active'] ?? 0,
            color: colorScheme.error,
          ),
          _StatChip(
            label: '已完成',
            count: stats['completed'] ?? 0,
            color: Colors.green,
          ),
        ],
      ),
    );
  }

  /// 构建筛选 Tab 栏
  Widget _buildFilterTabs(TodoFilterState currentFilter, ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: TodoFilterState.values.map((filter) {
          final isSelected = filter == currentFilter;
          final label = switch (filter) {
            TodoFilterState.all => '全部',
            TodoFilterState.active => '未完成',
            TodoFilterState.completed => '已完成',
          };
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: FilterChip(
                label: Text(label),
                selected: isSelected,
                onSelected: (_) {
                  // 更新 StateProvider 的值
                  ref.read(todoFilterProvider.notifier).state = filter;
                },
                selectedColor: colorScheme.primaryContainer,
                checkmarkColor: colorScheme.primary,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  /// 构建输入区域
  Widget _buildInputArea(ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _textController,
              focusNode: _focusNode,
              decoration: InputDecoration(
                hintText: '输入新的 Todo...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _addTodo(),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            onPressed: _addTodo,
            icon: const Icon(Icons.add),
            label: const Text('添加'),
          ),
        ],
      ),
    );
  }

  /// 空状态提示
  Widget _buildEmptyState(TodoFilterState filter) {
    final message = switch (filter) {
      TodoFilterState.all => '还没有 Todo，添加一个吧！',
      TodoFilterState.active => '没有未完成的 Todo，太棒了！',
      TodoFilterState.completed => '还没有完成的 Todo',
    };
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.checklist_rounded,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}

// ===== 统计数字组件 =====

class _StatChip extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _StatChip({
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          count.toString(),
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}

// ===== Todo 列表项组件 =====

/// 单个 Todo 项（使用 ConsumerWidget 监听状态）
class _TodoItemTile extends ConsumerStatefulWidget {
  final TodoItem todo;

  const _TodoItemTile({super.key, required this.todo});

  @override
  ConsumerState<_TodoItemTile> createState() => _TodoItemTileState();
}

class _TodoItemTileState extends ConsumerState<_TodoItemTile> {
  bool _isEditing = false;
  late TextEditingController _editController;

  @override
  void initState() {
    super.initState();
    _editController = TextEditingController(text: widget.todo.title);
  }

  @override
  void dispose() {
    _editController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final todo = widget.todo;

    // 使用 Dismissible 实现左滑删除
    return Dismissible(
      key: ValueKey(todo.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: colorScheme.error,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) {
        ref.read(todoListProvider.notifier).removeTodo(todo.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('已删除：${todo.title}'),
            action: SnackBarAction(
              label: '撤销',
              onPressed: () {
                // 简单示例：重新添加（实际项目可用更完善的撤销逻辑）
                ref.read(todoListProvider.notifier).addTodo(todo.title);
              },
            ),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: ListTile(
          // 复选框切换完成状态
          leading: Checkbox(
            value: todo.completed,
            onChanged: (_) {
              ref.read(todoListProvider.notifier).toggleTodo(todo.id);
            },
            activeColor: colorScheme.primary,
          ),
          // 标题（支持内联编辑）
          title: _isEditing
              ? TextField(
                  controller: _editController,
                  autofocus: true,
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 4),
                  ),
                  onSubmitted: (newTitle) {
                    ref
                        .read(todoListProvider.notifier)
                        .editTodo(todo.id, newTitle);
                    setState(() => _isEditing = false);
                  },
                )
              : Text(
                  todo.title,
                  style: TextStyle(
                    decoration: todo.completed
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                    color: todo.completed ? Colors.grey : null,
                  ),
                ),
          // 创建时间
          subtitle: Text(
            '创建于 ${_formatDate(todo.createdAt)}',
            style: const TextStyle(fontSize: 11),
          ),
          // 编辑/删除按钮
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 编辑按钮
              IconButton(
                icon: Icon(_isEditing ? Icons.check : Icons.edit_outlined),
                iconSize: 18,
                onPressed: () {
                  if (_isEditing) {
                    ref.read(todoListProvider.notifier).editTodo(
                          todo.id,
                          _editController.text,
                        );
                  }
                  setState(() => _isEditing = !_isEditing);
                },
              ),
              // 删除按钮
              IconButton(
                icon: const Icon(Icons.delete_outline),
                iconSize: 18,
                color: colorScheme.error,
                onPressed: () {
                  ref.read(todoListProvider.notifier).removeTodo(todo.id);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 格式化日期显示
  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays > 0) return '${diff.inDays}天前';
    if (diff.inHours > 0) return '${diff.inHours}小时前';
    if (diff.inMinutes > 0) return '${diff.inMinutes}分钟前';
    return '刚刚';
  }
}
