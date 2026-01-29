import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../services/task_service.dart';
import '../models/task.dart';
import '../services/group_service.dart';
import '../models/family_group.dart';

import 'weekly_task_routine_screen.dart';

class AssignTaskScreen extends StatefulWidget {
  const AssignTaskScreen({super.key});

  @override
  State<AssignTaskScreen> createState() => _AssignTaskScreenState();
}

class _AssignTaskScreenState extends State<AssignTaskScreen> {
  // ... (existing state variables) ...
  final TaskService _taskService = TaskService();
  final GroupService _groupService = GroupService();

  List<Task> _tasks = [];
  List<GroupMember> _members = [];
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    await Future.wait([
      _loadTasks(),
      _loadMembers(),
    ]);
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _loadMembers() async {
    final result = await _groupService.getMyGroup();
    if (mounted && result['success'] == true) {
      final group = result['group'] as FamilyGroup;
      _members = group.members;
      print('👥 [AssignTaskScreen] Loaded ${_members.length} members');
      for (var m in _members) {
        print('   - ${m.name} (${m.role}): ${m.userId}');
      }
    }
  }

  Future<void> _loadTasks() async {
    final result = await _taskService.getTasks();
    if (mounted && result['success'] == true) {
      _tasks = result['tasks'] ?? [];
    }
  }

  Color _priorityColor(String p) {
    switch (p.toLowerCase()) {
      case 'high':
        return Colors.redAccent;
      case 'medium':
        return Colors.orangeAccent;
      default:
        return AppColors.primary;
    }
  }

  List<Task> get _filteredTasks {
    final q = _searchQuery.trim().toLowerCase();
    return _tasks
        .where((t) => q.isEmpty || t.title.toLowerCase().contains(q))
        .toList();
  }

  Future<void> _createTask(String title, String description, String priority,
      DateTime? dueDate, String? assignedTo) async {
    // ... (existing implementation) ...
    print('📝 AssignTaskScreen: Creating new task...');
    print('   Title: $title');
    print('   Priority: $priority');
    print('   AssignedTo: $assignedTo');

    final result = await _taskService.createTask(
      title: title,
      description: description,
      priority: priority.toLowerCase(),
      dueDate: dueDate,
      assignedTo: assignedTo,
      category: 'General',
    );

    if (result['success'] == true) {
      await _loadTasks();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Task created successfully')),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'Failed to create task')),
        );
      }
    }
  }

  Future<void> _deleteTask(String taskId) async {
    final result = await _taskService.deleteTask(taskId);
    if (result['success'] == true) {
      await _loadTasks();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Task deleted')),
        );
      }
    }
  }

  void _openCreateModal() {
    // ... (existing implementation) ...
    final titleCtrl = TextEditingController();
    final detailsCtrl = TextEditingController();
    String priority = 'low';
    DateTime? dueDate;
    GroupMember? selectedMember;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 18,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: StatefulBuilder(builder: (ctx, setStateModal) {
            return Column(mainAxisSize: MainAxisSize.min, children: [
              Row(children: [
                const Expanded(
                  child: Text('Create Task',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(ctx),
                  icon: const Icon(Icons.close),
                ),
              ]),
              const SizedBox(height: 12),
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: detailsCtrl,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: priority,
                items: ['high', 'medium', 'low']
                    .map((e) => DropdownMenuItem(
                          value: e,
                          child: Text(e[0].toUpperCase() + e.substring(1)),
                        ))
                    .toList(),
                onChanged: (v) => setStateModal(() => priority = v!),
                decoration: const InputDecoration(
                  labelText: 'Priority',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<GroupMember>(
                value: selectedMember,
                items: _members
                    .where((m) => m.role.toLowerCase() != 'mother')
                    .map((m) => DropdownMenuItem(
                          value: m,
                          child: Text(m.name),
                        ))
                    .toList(),
                onChanged: (v) => setStateModal(() => selectedMember = v),
                decoration: const InputDecoration(
                  labelText: 'Assign To (Optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (date != null) setStateModal(() => dueDate = date);
                },
                child: AbsorbPointer(
                  child: TextField(
                    decoration: InputDecoration(
                      labelText: dueDate == null
                          ? 'Due date (optional)'
                          : '${dueDate!.day}/${dueDate!.month}/${dueDate!.year}',
                      border: const OutlineInputBorder(),
                      suffixIcon: const Icon(Icons.calendar_today),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () {
                    if (titleCtrl.text.trim().isEmpty) return;
                    _createTask(
                      titleCtrl.text.trim(),
                      detailsCtrl.text.trim(),
                      priority,
                      dueDate,
                      selectedMember?.userId,
                    );
                    Navigator.pop(ctx);
                  },
                  child: const Text('Create Task',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ]);
          }),
        );
      },
    );
  }

  void _openAssignDialog(Task task) {
    // ... (existing implementation) ...
    GroupMember? selectedMember;
    DateTime? selectedDate = task.dueDate;
    TimeOfDay? selectedTime =
        task.dueDate != null ? TimeOfDay.fromDateTime(task.dueDate!) : null;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Assign Task"),
        content: StatefulBuilder(
          builder: (context, setStateDialog) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Select a family member and due date:"),
                const SizedBox(height: 16),
                DropdownButtonFormField<GroupMember>(
                  value: selectedMember,
                  items: _members
                      .where((m) => m.role.toLowerCase() != 'mother')
                      .map((m) => DropdownMenuItem(
                            value: m,
                            child: Text(m.name),
                          ))
                      .toList(),
                  onChanged: (v) => setStateDialog(() => selectedMember = v),
                  decoration: const InputDecoration(
                    labelText: 'Assign To',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextButton.icon(
                        icon: const Icon(Icons.calendar_today),
                        label: Text(selectedDate == null
                            ? "Date"
                            : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}"),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: selectedDate ?? DateTime.now(),
                            firstDate: DateTime.now(),
                            lastDate:
                                DateTime.now().add(const Duration(days: 365)),
                          );
                          if (picked != null) {
                            setStateDialog(() => selectedDate = picked);
                          }
                        },
                      ),
                    ),
                    Expanded(
                      child: TextButton.icon(
                        icon: const Icon(Icons.access_time),
                        label: Text(selectedTime == null
                            ? "Time"
                            : selectedTime!.format(context)),
                        onPressed: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: selectedTime ?? TimeOfDay.now(),
                          );
                          if (picked != null) {
                            setStateDialog(() => selectedTime = picked);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              if (selectedMember == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Please select a member")),
                );
                return;
              }

              DateTime? finalDueDate;
              if (selectedDate != null) {
                final time =
                    selectedTime ?? const TimeOfDay(hour: 12, minute: 0);
                finalDueDate = DateTime(
                  selectedDate!.year,
                  selectedDate!.month,
                  selectedDate!.day,
                  time.hour,
                  time.minute,
                );
              }

              final result = await _taskService.updateTask(
                taskId: task.id,
                assignedTo: selectedMember!.userId,
                dueDate: finalDueDate,
              );

              if (mounted) {
                Navigator.pop(ctx);
                if (result['success'] == true) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text("Assigned to ${selectedMember!.name}")),
                  );
                  _loadTasks();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text(result['message'] ?? "Failed to assign")),
                  );
                }
              }
            },
            child: const Text("Assign",
                style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredTasks;

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title:
            const Text('Assign Tasks', style: TextStyle(color: Colors.white)),
        centerTitle: false,
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_view_week),
            tooltip: 'Weekly Routine',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const WeeklyTaskRoutineScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: _openCreateModal,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Search
                    TextField(
                      onChanged: (v) => setState(() => _searchQuery = v),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search),
                        hintText: 'Search tasks',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Tasks list
                    Expanded(
                      child: filtered.isEmpty
                          ? const Center(
                              child: Text('No tasks. Tap + to create one.'))
                          : ListView.builder(
                              itemCount: filtered.length,
                              itemBuilder: (ctx, i) {
                                final t = filtered[i];
                                return Card(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  child: ListTile(
                                    title: Text(t.title,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold)),
                                    subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        if (t.description != null &&
                                            t.description!.isNotEmpty) ...[
                                          const SizedBox(height: 4),
                                          Text(t.description!),
                                        ],
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 4),
                                              decoration: BoxDecoration(
                                                color:
                                                    _priorityColor(t.priority)
                                                        .withOpacity(0.15),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                t.priority.toUpperCase(),
                                                style: TextStyle(
                                                  color: _priorityColor(
                                                      t.priority),
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 4),
                                              decoration: BoxDecoration(
                                                color: Colors.blue
                                                    .withOpacity(0.15),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                t.status.toUpperCase(),
                                                style: const TextStyle(
                                                  color: Colors.blue,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (t.assignedTo != null &&
                                            t.assignedTo!.isNotEmpty) ...[
                                          const SizedBox(height: 4),
                                          Text(
                                            "Assigned to: ${_members.firstWhere((m) => m.userId == t.assignedTo, orElse: () => GroupMember(userId: '', name: 'Unknown', email: '', role: '')).name}",
                                            style: const TextStyle(
                                                fontSize: 12,
                                                color: Colors.green),
                                          ),
                                        ] else ...[
                                          const SizedBox(height: 4),
                                          const Text(
                                              "Unassigned (Tap to assign)",
                                              style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.red)),
                                        ],
                                      ],
                                    ),
                                    trailing: IconButton(
                                      icon: const Icon(Icons.delete,
                                          color: Colors.red),
                                      onPressed: () => _deleteTask(t.id),
                                    ),
                                    onTap: () => _openAssignDialog(t),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
