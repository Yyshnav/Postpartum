import 'package:flutter/material.dart';
import '../services/task_service.dart';
import '../models/task.dart' as model;

// ---------------------------------------------------------------------------
// Mother Tasks Screen
// ---------------------------------------------------------------------------
class MotherTasksScreen extends StatefulWidget {
  const MotherTasksScreen({super.key});

  @override
  State<MotherTasksScreen> createState() => _MotherTasksScreenState();
}

class _MotherTasksScreenState extends State<MotherTasksScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TaskService _taskService = TaskService();
  final List<String> _tabs = [
    'Today',
    'This Week',
    'Missed',
    'Upcoming',
    'Completed',
    'High‑Priority',
    'Support Requests',
  ];

  List<model.Task> _allTasks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    setState(() => _isLoading = true);
    final result = await _taskService.getTasks();
    if (mounted && result['success'] == true) {
      setState(() {
        _allTasks = result['tasks'] as List<model.Task>;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // -----------------------------------------------------------------------
  // Helper: filter tasks based on current tab
  // -----------------------------------------------------------------------
  List<model.Task> _filteredTasks(String tab) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    switch (tab) {
      case 'Today':
        return _allTasks.where((t) => isSameDay(t.dueDate, now)).toList();
      case 'This Week':
        return _allTasks.where((t) {
          if (t.dueDate == null) return false;
          return t.dueDate!.isAfter(now) &&
              t.dueDate!.isBefore(now.add(const Duration(days: 7)));
        }).toList();
      case 'Missed':
        return _allTasks.where((t) {
          if (t.dueDate == null) return false;
          return t.dueDate!.isBefore(today) && t.status != 'completed';
        }).toList();

      case 'Upcoming':
        return _allTasks.where((t) {
          if (t.dueDate == null) return false;
          return t.dueDate!.isAfter(now);
        }).toList();
      case 'Completed':
        return _allTasks.where((t) => t.status == 'completed').toList();
      case 'High‑Priority':
        return _allTasks
            .where((t) => t.priority.toLowerCase() == 'high')
            .toList();
      case 'Support Requests':
        return _allTasks
            .where((t) => t.assignedTo != null && t.assignedTo != 'Self')
            .toList();
      default:
        return _allTasks;
    }
  }

  bool isSameDay(DateTime? a, DateTime b) {
    if (a == null) return false;
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  // -----------------------------------------------------------------------
  // UI Builders
  // -----------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F7),
      body: SafeArea(
        child: Column(
          children: [
            // Custom Header with Gradient and Tabs
            Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFC2185B), Color(0xFFE91E63)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Mother Tasks',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Manage your daily routine',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.calendar_month,
                              color: Colors.white),
                          tooltip: 'Family Schedule',
                          onPressed: _showFamilyScheduleDialog,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Progress Bar moved inside header for better look
                  _buildTodayProgressBar(isHeader: true),
                  const SizedBox(height: 16),
                  TabBar(
                    controller: _tabController,
                    isScrollable: true,
                    labelColor: Colors.white,
                    unselectedLabelColor: Colors.white60,
                    indicatorColor: Colors.white,
                    indicatorWeight: 3,
                    tabs: _tabs.map((t) => Tab(text: t)).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Tab Views
            Expanded(
              child: _isLoading
                  ? const Center(
                      child:
                          CircularProgressIndicator(color: Color(0xFFC2185B)))
                  : TabBarView(
                      controller: _tabController,
                      children:
                          _tabs.map((tab) => _buildTaskList(tab)).toList(),
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFE91E63),
        onPressed: () =>
            Navigator.pushNamed(context, '/add_task').then((_) => _loadTasks()),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildTodayProgressBar({bool isHeader = false}) {
    final todayTasks = _filteredTasks('Today');
    final completed = todayTasks.where((t) => t.status == 'completed').length;
    final percent = todayTasks.isEmpty ? 0.0 : completed / todayTasks.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Today's Progress",
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isHeader ? Colors.white : const Color(0xFF1F2937)),
            ),
            Text('${(percent * 100).toStringAsFixed(0)}%',
                style: TextStyle(
                    color:
                        isHeader ? Colors.white70 : const Color(0xFF6B7280))),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: percent,
          minHeight: 8,
          backgroundColor: isHeader ? Colors.white24 : Colors.grey[300],
          color: isHeader ? Colors.white : const Color(0xFFC2185B),
          borderRadius: BorderRadius.circular(4),
        ),
      ],
    );
  }

  Widget _buildTaskList(String tab) {
    final tasks = _filteredTasks(tab);
    if (tasks.isEmpty) {
      return const Center(
          child: Text('No tasks', style: TextStyle(color: Color(0xFF6B7280))));
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      itemCount: tasks.length,
      itemBuilder: (context, index) => _buildTaskCard(tasks[index]),
    );
  }

  Widget _buildTaskCard(model.Task task) {
    final bool isCompleted = task.status == 'completed';
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      child: InkWell(
        onTap: () => _showTaskDetail(task),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(task.title,
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F2937))),
                  ),
                  Icon(
                      isCompleted
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      color: isCompleted
                          ? const Color(0xFF66BB6A)
                          : const Color(0xFF6B7280)),
                ],
              ),
              const SizedBox(height: 8),
              Text(task.description ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Color(0xFF6B7280))),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  _buildChip(task.priority, const Color(0xFFEF5350)),
                  _buildChip(task.category, const Color(0xFF42A5F5)),
                  if (task.assignedTo != null)
                    _buildChip('Assignee', const Color(0xFF8B5CF6)),
                ],
              ),
              if (task.dueDate != null) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.calendar_today,
                        size: 16, color: Color(0xFF6B7280)),
                    const SizedBox(width: 4),
                    Text(
                        '${task.dueDate!.month}/${task.dueDate!.day} ${task.dueDate!.hour}:${task.dueDate!.minute.toString().padLeft(2, '0')}',
                        style: const TextStyle(color: Color(0xFF6B7280))),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label.toUpperCase(),
        style:
            TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  // -----------------------------------------------------------------------
  // Dialogs
  // -----------------------------------------------------------------------
  void _showTaskDetail(model.Task task) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return Padding(
          padding:
              EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: _TaskDetailSheet(task: task, onUpdate: () => _loadTasks()),
        );
      },
    );
  }

  void _showFamilyScheduleDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Family Weekly Schedule',
              style: TextStyle(color: Color(0xFFC2185B))),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Schedule assigned to the rest of the family:',
                    style: TextStyle(color: Color(0xFF6B7280))),
                const SizedBox(height: 16),
                _buildScheduleItem(
                    'Monday', 'Dad handles dinner', Icons.dinner_dining),
                _buildScheduleItem(
                    'Tuesday', 'Grandma visits (Baby sitting)', Icons.person),
                _buildScheduleItem('Wednesday', 'House cleaning service',
                    Icons.cleaning_services),
                _buildScheduleItem(
                    'Thursday', 'Dad takes night shift', Icons.bedtime),
                _buildScheduleItem(
                    'Friday', 'Grocery shopping (Sister)', Icons.shopping_cart),
                _buildScheduleItem(
                    'Weekend', 'Family Park Outing', Icons.nature_people),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildScheduleItem(String day, String task, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: const Color(0xFFFCE4EC),
            child: Icon(icon, color: const Color(0xFFC2185B), size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(day,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14)),
                Text(task,
                    style: const TextStyle(
                        color: Color(0xFF6B7280), fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Bottom Sheet for Task Details & Editing
// ---------------------------------------------------------------------------
class _TaskDetailSheet extends StatefulWidget {
  final model.Task task;
  final VoidCallback onUpdate;
  const _TaskDetailSheet({required this.task, required this.onUpdate});

  @override
  State<_TaskDetailSheet> createState() => _TaskDetailSheetState();
}

class _TaskDetailSheetState extends State<_TaskDetailSheet> {
  final TaskService _taskService = TaskService();

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final bool isCompleted = task.status == 'completed';

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(task.title,
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold)),
              ),
              IconButton(
                icon: Icon(
                    isCompleted
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color: isCompleted
                        ? const Color(0xFF66BB6A)
                        : const Color(0xFF6B7280)),
                onPressed: () async {
                  final newStatus = isCompleted ? 'pending' : 'completed';
                  final result = await _taskService.updateTask(
                    taskId: task.id,
                    status: newStatus,
                  );
                  if (result['success'] == true) {
                    widget.onUpdate();
                    if (mounted) Navigator.pop(context);
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(task.description ?? ''),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildDetailChip(
                  'Priority: ${task.priority}', const Color(0xFFEF5350)),
              _buildDetailChip(
                  'Category: ${task.category}', const Color(0xFF42A5F5)),
              if (task.assignedTo != null)
                _buildDetailChip(
                    'Assignee ID: ${task.assignedTo}', const Color(0xFF8B5CF6)),
            ],
          ),
          if (task.dueDate != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.calendar_today,
                    size: 16, color: Color(0xFF6B7280)),
                const SizedBox(width: 4),
                Text(
                    '${task.dueDate!.month}/${task.dueDate!.day} ${task.dueDate!.hour}:${task.dueDate!.minute.toString().padLeft(2, '0')}'),
              ],
            ),
          ],
          const Divider(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              TextButton.icon(
                icon: const Icon(Icons.edit, color: Color(0xFF3B82F6)),
                label: const Text('Edit'),
                onPressed: () {
                  // Not implemented yet, usually opens a dialog or screen
                },
              ),
              TextButton.icon(
                icon: const Icon(Icons.delete, color: Color(0xFFEF4444)),
                label: const Text('Delete'),
                onPressed: () async {
                  final result = await _taskService.deleteTask(task.id);
                  if (result['success'] == true) {
                    widget.onUpdate();
                    if (mounted) Navigator.pop(context);
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildDetailChip(String label, Color color) {
    return Chip(
      label: Text(label,
          style: const TextStyle(color: Colors.white, fontSize: 12)),
      backgroundColor: color,
      padding: const EdgeInsets.symmetric(horizontal: 8),
    );
  }
}
