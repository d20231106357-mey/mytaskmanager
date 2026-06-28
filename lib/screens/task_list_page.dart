import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../models/task_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../widgets/task_card.dart';
import 'add_task_page.dart';
import 'edit_task_page.dart';
import 'login_page.dart';

class TaskListPage extends StatefulWidget {
  const TaskListPage({super.key});

  static const routeName = '/tasks';

  @override
  State<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends State<TaskListPage> {
  final _authService = AuthService();
  final _firestoreService = FirestoreService();

  Future<void> _logout() async {
    await _authService.logout();
    if (!mounted) return;
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(LoginPage.routeName, (route) => false);
  }

  Future<void> _confirmDelete(TaskModel task) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this task?'),
        content: Text('"${task.title}" will be permanently deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Yes'),
          ),
        ],
      ),
    );

    if (shouldDelete != true) return;

    try {
      await _firestoreService.deleteTask(task.id);
      if (!mounted) return;
      _showSnackBar('Task deleted successfully.');
    } on FirebaseException catch (error) {
      _showSnackBar(FirestoreService.friendlyFirestoreError(error));
    } catch (_) {
      _showSnackBar('Could not delete task. Please try again.');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final email = _authService.currentUser?.email ?? 'Task Manager User';

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: SafeArea(
        child: StreamBuilder<List<TaskModel>>(
          stream: _firestoreService.getUserTasks(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return _DashboardShell(
                email: email,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      FirestoreService.friendlyFirestoreError(snapshot.error!),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.muted),
                    ),
                  ),
                ),
              );
            }

            final tasks = snapshot.data ?? [];
            if (tasks.isEmpty) {
              return _DashboardShell(
                email: email,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          height: 82,
                          width: 82,
                          decoration: const BoxDecoration(
                            color: AppColors.sageLight,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.assignment_outlined,
                            size: 40,
                            color: AppColors.deepTeal,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No tasks yet',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Tap the add button to create your first task.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            return _DashboardShell(
              email: email,
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
                itemCount: tasks.length + 2,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return const _SectionTitle('Recent Task');
                  }
                  if (index == 1) {
                    return TaskCard(
                      task: tasks.first,
                      featured: true,
                      onEdit: () => _openEdit(tasks.first),
                      onDelete: () => _confirmDelete(tasks.first),
                    );
                  }

                  final taskIndex = index - 2;
                  if (taskIndex == 0) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _SectionTitle('To Do List'),
                        TaskCard(
                          task: tasks[taskIndex],
                          onEdit: () => _openEdit(tasks[taskIndex]),
                          onDelete: () => _confirmDelete(tasks[taskIndex]),
                        ),
                      ],
                    );
                  }

                  final task = tasks[taskIndex];
                  return TaskCard(
                    task: task,
                    onEdit: () => _openEdit(task),
                    onDelete: () => _confirmDelete(task),
                  );
                },
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).pushNamed(AddTaskPage.routeName),
        icon: const Icon(Icons.add, size: 28),
        label: const Text('Add Task'),
      ),
    );
  }

  void _openEdit(TaskModel task) {
    Navigator.of(
      context,
    ).pushNamed(EditTaskPage.routeName, arguments: EditTaskPageArguments(task));
  }
}

class _DashboardShell extends StatelessWidget {
  const _DashboardShell({required this.email, required this.child});

  final String email;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
          child: Row(
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: AppColors.deepTeal,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(Icons.person, color: AppColors.sage),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Welcome back',
                      style: TextStyle(color: AppColors.muted, fontSize: 12),
                    ),
                    Text(
                      email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                tooltip: 'Notifications',
                onPressed: () {},
                icon: const Icon(Icons.notifications_none),
              ),
            ],
          ),
        ),
        Expanded(child: child),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: AppColors.ink,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
