import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/task_provider.dart';
import '../models/task.dart';
import '../widgets/task_card.dart';
import 'login_screen.dart';
import 'add_edit_task_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
        () => context.read<TaskProvider>().loadTasks());
  }

  Future<void> _logout() async {
    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Manager'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Keluar',
            onPressed: _logout,
          ),
        ],
      ),
      body: taskProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : taskProvider.tasks.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: taskProvider.loadTasks,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth > 700;
                      return isWide
                          ? _buildGrid(taskProvider)
                          : _buildList(taskProvider);
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AddEditTaskScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Task'),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.checklist_rtl, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          Text('Belum ada task',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildList(TaskProvider taskProvider) {
    final tasks = taskProvider.tasks;
    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 80),
      itemCount: tasks.length,
      itemBuilder: (context, index) => _buildCard(taskProvider, tasks[index]),
    );
  }

  Widget _buildGrid(TaskProvider taskProvider) {
    final tasks = taskProvider.tasks;
    return GridView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 80),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 420,
        mainAxisExtent: 130,
      ),
      itemCount: tasks.length,
      itemBuilder: (context, index) => _buildCard(taskProvider, tasks[index]),
    );
  }

  Widget _buildCard(TaskProvider taskProvider, Task task) {
    return TaskCard(
      task: task,
      onToggle: () => taskProvider.toggleComplete(task),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => AddEditTaskScreen(task: task)),
      ),
      onDelete: () => taskProvider.deleteTask(task.id!),
    );
  }
}
