import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/constants.dart';
import '../../../domain/entities/task_entity.dart';
import '../../providers/auth_provider.dart';
import '../../providers/providers.dart';
import '../../providers/task_provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/profile_avatar.dart';

class AdminDashboard extends ConsumerWidget {
  const AdminDashboard({super.key});

  static const Color _primaryColor = Color(0xFF0D47A1);
  static const Color _primaryLightColor = Color(0xFF1565C0);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taskStats = ref.watch(taskStatsProvider);
    final tasksAsync = ref.watch(tasksStreamProvider);
    final usersAsync = ref.watch(allUsersProvider);
    final authState = ref.watch(authStateProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(context),
      body: RefreshIndicator(
        onRefresh: () => _refreshDashboard(ref),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(authState.user?.name),
              const SizedBox(height: 32),
              _buildStatsGrid(taskStats),
              const SizedBox(height: 32),
              _buildSectionTitle(
                title: 'Real-time Analysis',
                icon: Icons.analytics_outlined,
              ),
              const SizedBox(height: 16),
              _buildAnalysisCard(taskStats),
              const SizedBox(height: 32),
              _buildSectionTitle(
                title: 'Recent Assignments',
                icon: Icons.assignment_ind_outlined,
              ),
              const SizedBox(height: 12),
              tasksAsync.when(
                data: (tasks) =>
                    _buildTaskList(context, ref, tasks.take(5).toList()),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => _buildErrorText(error),
              ),
              const SizedBox(height: 32),
              _buildSectionTitle(
                title: 'Active Team Members',
                icon: Icons.people_outline,
              ),
              const SizedBox(height: 16),
              usersAsync.when(
                data: (users) => _buildUserList(users),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => _buildErrorText(error),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _refreshDashboard(WidgetRef ref) async {
    // Refresh providers so the dashboard gets the latest tasks and users.
    ref.invalidate(tasksStreamProvider);
    ref.invalidate(allUsersProvider);
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      leading: Builder(
        builder: (context) => IconButton(
          icon: const Icon(Icons.menu_rounded),
          onPressed: () => Scaffold.of(context).openDrawer(),
          tooltip: 'Open Navigation',
        ),
      ),
      title: const Text(
        'ADMIN PANEL',
        style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Image.asset(
            'assets/logo.png',
            width: 32,
            height: 32,
            fit: BoxFit.contain,
          ),
        ),
      ],
      backgroundColor: _primaryColor,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
    );
  }

  Widget _buildHeader(String? userName) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_primaryColor, _primaryLightColor],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: _primaryColor.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.admin_panel_settings, color: Colors.white, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello, ${userName ?? 'Admin'}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Welcome to your administrative command center.',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(Map<String, int> stats) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.1,
      children: [
        _StatCard(
          title: 'Total Tasks',
          value: _statValue(stats, 'total'),
          color: _primaryColor,
          icon: Icons.analytics_rounded,
        ),
        _StatCard(
          title: 'Completed',
          value: _statValue(stats, 'completed'),
          color: const Color(0xFF2E7D32),
          icon: Icons.check_circle_outline,
        ),
        _StatCard(
          title: 'Pending',
          value: _statValue(stats, 'pending'),
          color: const Color(0xFFEF6C00),
          icon: Icons.pending_actions,
        ),
        _StatCard(
          title: 'Overdue',
          value: _statValue(stats, 'overdue'),
          color: const Color(0xFFC62828),
          icon: Icons.error_outline,
        ),
      ],
    );
  }

  Widget _buildAnalysisCard(Map<String, int> stats) {
    final total = stats['total'] ?? 0;
    final completed = stats['completed'] ?? 0;
    final inProgress = stats['inProgress'] ?? 0;
    final overdue = stats['overdue'] ?? 0;
    final progress = total == 0 ? 0.0 : completed / total;
    final successRate = total == 0 ? 0 : ((completed / total) * 100).toInt();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: _primaryColor.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Overall Progress',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: _primaryColor,
                ),
              ),
              Text(
                '$successRate%',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: _primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey[200],
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF1A237E)),
            minHeight: 10,
            borderRadius: BorderRadius.circular(5),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildAnalysisItem('Success Rate', '$successRate%', Colors.green),
              _buildAnalysisItem('Active', '$inProgress', Colors.blue),
              _buildAnalysisItem('Critical', '$overdue', Colors.red),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAnalysisItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: _primaryColor.withOpacity(0.6),
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle({required String title, required IconData icon}) {
    return Row(
      children: [
        Icon(icon, size: 20, color: _primaryColor),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: _primaryColor,
          ),
        ),
      ],
    );
  }

  Widget _buildTaskList(
    BuildContext context,
    WidgetRef ref,
    List<TaskEntity> tasks,
  ) {
    if (tasks.isEmpty) {
      return _buildEmptyTasksState();
    }

    return Column(
      children: tasks
          .map((task) => _buildTaskCard(context: context, ref: ref, task: task))
          .toList(),
    );
  }

  Widget _buildTaskCard({
    required BuildContext context,
    required WidgetRef ref,
    required TaskEntity task,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: _primaryColor.withOpacity(0.1)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: ProfileAvatar(
          userId: task.assignedToId,
          userName: task.assignedToName ?? 'User',
          radius: 20,
        ),
        title: Text(
          task.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          'Assigned to: ${task.assignedToName ?? 'Unassigned'}',
          style: const TextStyle(fontSize: 12),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildStatusChip(task.status),
            PopupMenuButton<String>(
              icon: Icon(Icons.more_vert, color: Colors.grey.shade400),
              onSelected: (value) => _handleTaskMenuAction(
                context: context,
                ref: ref,
                task: task,
                value: value,
              ),
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(
                  value: 'delete',
                  child: Text('Delete', style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleTaskMenuAction({
    required BuildContext context,
    required WidgetRef ref,
    required TaskEntity task,
    required String value,
  }) async {
    if (value == 'delete') {
      await ref.read(taskRepositoryProvider).deleteTask(task.id);
      ref.invalidate(tasksStreamProvider);
      return;
    }

    if (value == 'edit') {
      _showEditTaskDialog(context, ref, task);
    }
  }

  Widget _buildEmptyTasksState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(
              Icons.assignment_late_outlined,
              color: _primaryColor.withOpacity(0.2),
              size: 64,
            ),
            const SizedBox(height: 16),
            const Text(
              'No Tasks Assigned Yet',
              style: TextStyle(
                color: _primaryColor,
                fontWeight: FontWeight.w900,
                fontSize: 18,
              ),
            ),
            Text(
              'New assignments will appear here.',
              style: TextStyle(color: _primaryColor.withOpacity(0.5)),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditTaskDialog(
    BuildContext context,
    WidgetRef ref,
    TaskEntity task,
  ) {
    final titleController = TextEditingController(text: task.title);
    final descriptionController = TextEditingController(text: task.description);
    DateTime dueDate = task.dueDate;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setState) {
            return AlertDialog(
              title: const Text('Edit Task'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(labelText: 'Title'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: descriptionController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                      ),
                    ),
                    const SizedBox(height: 10),
                    ListTile(
                      title: const Text('Due Date'),
                      subtitle: Text(dueDate.toString().split(' ')[0]),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: () async {
                        final selectedDate = await showDatePicker(
                          context: dialogContext,
                          initialDate: dueDate,
                          firstDate: DateTime.now().subtract(
                            const Duration(days: 365),
                          ),
                          lastDate: DateTime.now().add(
                            const Duration(days: 365),
                          ),
                        );

                        // Update dialog state only when a new date is picked.
                        if (selectedDate != null) {
                          setState(() => dueDate = selectedDate);
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    titleController.dispose();
                    descriptionController.dispose();
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final updatedTask = task.copyWith(
                      title: titleController.text.trim(),
                      description: descriptionController.text.trim(),
                      dueDate: dueDate,
                    );

                    titleController.dispose();
                    descriptionController.dispose();
                    Navigator.pop(dialogContext);

                    await ref
                        .read(taskRepositoryProvider)
                        .updateTask(updatedTask);

                    ref.invalidate(tasksStreamProvider);
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildUserList(List<dynamic> users) {
    if (users.isEmpty) {
      return const Center(child: Text('No users found'));
    }

    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: users.length,
        itemBuilder: (context, index) {
          final user = users[index];

          return Container(
            width: 80,
            margin: const EdgeInsets.only(right: 16),
            child: Column(
              children: [
                ProfileAvatar(userId: user.id, userName: user.name, radius: 30),
                const SizedBox(height: 8),
                Text(
                  user.name,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: _primaryColor,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    final color = _getStatusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildErrorText(Object error) {
    return Text('Error: $error');
  }

  String _statValue(Map<String, int> stats, String key) {
    return (stats[key] ?? 0).toString();
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case AppConstants.statusCompleted:
        return Colors.green;
      case AppConstants.statusInProgress:
        return Colors.blue;
      case AppConstants.statusPending:
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String title;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0D47A1).withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 28),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.trending_up, size: 12, color: color),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    color: color,
                    letterSpacing: -1,
                  ),
                ),
              ),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF0D47A1),
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
