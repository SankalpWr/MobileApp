import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/todo_provider.dart';
import '../widgets/todo_tile.dart';
import 'add_todo_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        final filters = [TodoFilter.all, TodoFilter.active, TodoFilter.completed];
        context.read<TodoProvider>().setFilter(filters[_tabController.index]);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showAddSheet({existingTodo}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ChangeNotifierProvider.value(
        value: context.read<TodoProvider>(),
        child: AddTodoSheet(existingTodo: existingTodo),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: Row(
                children: [
                  // App icon
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          colorScheme.primary,
                          colorScheme.tertiary,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.checklist_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'My Tasks',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      Consumer<TodoProvider>(
                        builder: (_, provider, __) => Text(
                          '${provider.activeCount} remaining · ${provider.completedCount} done',
                          style: TextStyle(
                            fontSize: 13,
                            color: colorScheme.onSurfaceVariant.withOpacity(0.6),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Consumer<TodoProvider>(
                    builder: (_, provider, __) {
                      if (provider.completedCount == 0) return const SizedBox();
                      return IconButton(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Clear completed?'),
                              content: Text(
                                'This will remove ${provider.completedCount} completed task(s).',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: const Text('Cancel'),
                                ),
                                FilledButton(
                                  onPressed: () {
                                    provider.clearCompleted();
                                    Navigator.pop(ctx);
                                  },
                                  child: const Text('Clear'),
                                ),
                              ],
                            ),
                          );
                        },
                        icon: Icon(
                          Icons.cleaning_services_rounded,
                          color: colorScheme.onSurfaceVariant.withOpacity(0.6),
                        ),
                        tooltip: 'Clear completed',
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Tabs
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest.withOpacity(0.5),
                borderRadius: BorderRadius.circular(14),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                labelColor: colorScheme.onPrimaryContainer,
                unselectedLabelColor:
                    colorScheme.onSurfaceVariant.withOpacity(0.6),
                labelStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
                padding: const EdgeInsets.all(4),
                tabs: [
                  Tab(
                    child: Consumer<TodoProvider>(
                      builder: (_, p, __) => Text('All (${p.totalCount})'),
                    ),
                  ),
                  Tab(
                    child: Consumer<TodoProvider>(
                      builder: (_, p, __) => Text('Active (${p.activeCount})'),
                    ),
                  ),
                  Tab(
                    child: Consumer<TodoProvider>(
                      builder: (_, p, __) =>
                          Text('Done (${p.completedCount})'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Todo list
            Expanded(
              child: Consumer<TodoProvider>(
                builder: (_, provider, __) {
                  final todos = provider.todos;

                  if (todos.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            provider.currentFilter == TodoFilter.completed
                                ? Icons.celebration_outlined
                                : Icons.inbox_rounded,
                            size: 72,
                            color:
                                colorScheme.onSurfaceVariant.withOpacity(0.2),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            provider.currentFilter == TodoFilter.completed
                                ? 'No completed tasks yet'
                                : provider.currentFilter == TodoFilter.active
                                    ? 'All tasks completed! 🎉'
                                    : 'No tasks yet',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: colorScheme.onSurfaceVariant
                                  .withOpacity(0.4),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            provider.currentFilter == TodoFilter.all
                                ? 'Tap + to add your first task'
                                : '',
                            style: TextStyle(
                              fontSize: 14,
                              color: colorScheme.onSurfaceVariant
                                  .withOpacity(0.3),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.only(top: 4, bottom: 100),
                    itemCount: todos.length,
                    itemBuilder: (_, index) {
                      final todo = todos[index];
                      return TodoTile(
                        todo: todo,
                        onToggle: () => provider.toggleTodo(todo.id),
                        onDelete: () {
                          provider.deleteTodo(todo.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('"${todo.title}" deleted'),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              margin: const EdgeInsets.all(16),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                        onTap: () => _showAddSheet(existingTodo: todo),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [colorScheme.primary, colorScheme.tertiary],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: colorScheme.primary.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: FloatingActionButton(
          onPressed: () => _showAddSheet(),
          elevation: 0,
          backgroundColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Icon(Icons.add_rounded, size: 30, color: Colors.white),
        ),
      ),
    );
  }
}
