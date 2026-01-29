// Weekly Task Routine Screen - Premium Design
import 'package:flutter/material.dart';
import 'dart:ui'; // For BackdropFilter
import '../models/family_group.dart';
import '../utils/app_colors.dart';
import '../services/task_service.dart';
import '../services/group_service.dart';
import '../models/task.dart';

class WeeklyTaskRoutineScreen extends StatefulWidget {
  const WeeklyTaskRoutineScreen({super.key});

  @override
  State<WeeklyTaskRoutineScreen> createState() =>
      _WeeklyTaskRoutineScreenState();
}

class _WeeklyTaskRoutineScreenState extends State<WeeklyTaskRoutineScreen>
    with TickerProviderStateMixin {
  final TaskService _taskService = TaskService();
  final GroupService _groupService = GroupService();

  final List<String> _days = const [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun'
  ];
  int _selectedDayIndex = 0; // 0 = Mon, 6 = Sun

  List<Task> _allWeeklyTasks = [];
  List<GroupMember> _members = [];
  bool _isLoading = true;

  // Animation controllers
  late AnimationController _fadeController;

  @override
  void initState() {
    super.initState();
    _selectedDayIndex = DateTime.now().weekday - 1; // Adjust to 0-6
    _fadeController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _loadData();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    await Future.wait([_loadTasks(), _loadMembers()]);
    if (mounted) {
      setState(() => _isLoading = false);
      _fadeController.forward(from: 0.0);
    }
  }

  Future<void> _loadTasks() async {
    final result = await _taskService.getTasks();
    if (mounted && result['success'] == true) {
      final tasks = (result['tasks'] as List<Task>?) ?? [];
      setState(() {
        _allWeeklyTasks = tasks; // Store all tasks to filter by day
      });
    }
  }

  Future<void> _loadMembers() async {
    final result = await _groupService.getMyGroup();
    if (mounted && result['success'] == true) {
      final group = result['group'] as FamilyGroup;
      setState(() {
        _members = group.members.where((m) => m.role != 'mother').toList();
      });
    }
  }

  List<Task> get _currentDayTasks {
    final targetDayNum = _selectedDayIndex + 1; // 1-7 (Mon-Sun)

    // For date matching (one-time tasks)
    final now = DateTime.now();
    // Calculate the date for the selected day in the current week
    final currentWeekday = now.weekday;
    final targetDate =
        now.add(Duration(days: _selectedDayIndex - (currentWeekday - 1)));
    final targetDayOnly =
        DateTime(targetDate.year, targetDate.month, targetDate.day);

    return _allWeeklyTasks.where((t) {
      if (t.type == 'weekly') {
        return t.daysOfWeek.contains(targetDayNum);
      } else {
        // One-time tasks: check if dueDate matches the target date
        if (t.dueDate == null) return false;
        final taskDate =
            DateTime(t.dueDate!.year, t.dueDate!.month, t.dueDate!.day);
        return taskDate.isAtSameMomentAs(targetDayOnly);
      }
    }).toList();
  }

  Color _priorityColor(String p) {
    switch (p.toLowerCase()) {
      case 'high':
        return const Color(0xFFFF5252); // Soft Red
      case 'medium':
        return const Color(0xFFFFB74D); // Soft Orange
      default:
        return const Color(0xFF4DB6AC); // Soft Teal
    }
  }

  void _openAddRoutineModal({Task? existing}) {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final detailsCtrl =
        TextEditingController(text: existing?.description ?? '');
    String category = existing?.category ?? 'General';
    final allowedCategories = [
      'General',
      'Baby Care',
      'Mother Care',
      'House Support',
      'Medication',
      'Daily',
      'Shopping',
      'Other'
    ];
    category = allowedCategories.firstWhere(
      (c) => c.toLowerCase() == category.toLowerCase(),
      orElse: () => 'General',
    );

    String priority = (existing?.priority ?? 'low').toLowerCase();
    final allowedPriorities = ['high', 'medium', 'low'];
    if (!allowedPriorities.contains(priority)) {
      priority = 'low';
    }

    TimeOfDay? time;
    if (existing != null && existing.times.isNotEmpty) {
      final parts = existing.times.first.split(':');
      if (parts.length == 2) {
        time =
            TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
      }
    }
    String? assignedTo = existing?.assignedTo;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(color: Colors.black26, blurRadius: 20, spreadRadius: 5)
            ],
          ),
          padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 24,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.85, // Limit height
          ),
          child: StatefulBuilder(
            builder: (context, setModalState) {
              return SingleChildScrollView(
                // Make scrollable
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          existing == null ? 'New Routine' : 'Edit Routine',
                          style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2D3142)),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.close_rounded,
                              color: Colors.grey),
                          style: IconButton.styleFrom(
                              backgroundColor: Colors.grey.shade100),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _buildTextField(titleCtrl, 'Task Title', Icons.title),
                    const SizedBox(height: 16),
                    _buildTextField(
                        detailsCtrl, 'Details (optional)', Icons.notes,
                        maxLines: 3),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildDropdown(
                            value: category,
                            items: [
                              'General',
                              'Baby Care',
                              'Mother Care',
                              'House Support',
                              'Medication',
                              'Daily',
                              'Shopping',
                              'Other'
                            ],
                            label: 'Category',
                            onChanged: (v) =>
                                setModalState(() => category = v ?? category),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildDropdown(
                            value: priority,
                            items: ['high', 'medium', 'low'],
                            label: 'Priority',
                            onChanged: (v) =>
                                setModalState(() => priority = v ?? priority),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () async {
                              final picked = await showTimePicker(
                                  context: context,
                                  initialTime: time ?? TimeOfDay.now());
                              if (picked != null)
                                setModalState(() => time = picked);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 16),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.access_time_rounded,
                                      color: AppColors.primary, size: 20),
                                  const SizedBox(width: 12),
                                  Text(
                                    time == null
                                        ? 'Pick Time'
                                        : time!.format(context),
                                    style: TextStyle(
                                        color: time == null
                                            ? Colors.grey
                                            : Colors.black87,
                                        fontSize: 16),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value:
                                    _members.any((m) => m.userId == assignedTo)
                                        ? assignedTo
                                        : null,
                                hint: const Text("Assign To"),
                                isExpanded: true,
                                items: _members
                                    .map((m) => DropdownMenuItem(
                                        value: m.userId, child: Text(m.name)))
                                    .toList(),
                                onChanged: (v) =>
                                    setModalState(() => assignedTo = v),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                          elevation: 4,
                          shadowColor: AppColors.primary.withOpacity(0.4),
                        ),
                        onPressed: () async {
                          final title = titleCtrl.text.trim();
                          if (title.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('Title required')));
                            return;
                          }
                          final timeStr = time != null
                              ? "${time!.hour.toString().padLeft(2, '0')}:${time!.minute.toString().padLeft(2, '0')}"
                              : null;
                          final targetDay = _selectedDayIndex + 1;
                          Map<String, dynamic> result;

                          // Show loading indicator or disable button ideally, but simple for now
                          if (existing != null) {
                            result = await _taskService.updateTask(
                              taskId: existing.id,
                              title: title,
                              description: detailsCtrl.text.trim(),
                              category: category,
                              priority: priority,
                              assignedTo: assignedTo,
                              times: timeStr != null ? [timeStr] : null,
                            );
                          } else {
                            result = await _taskService.createTask(
                              title: title,
                              description: detailsCtrl.text.trim(),
                              category: category,
                              priority: priority,
                              assignedTo: assignedTo,
                              type: 'weekly',
                              daysOfWeek: [targetDay],
                              times: timeStr != null ? [timeStr] : [],
                              startDate: DateTime.now().toIso8601String(),
                            );
                          }
                          if (mounted) {
                            Navigator.pop(context);
                            if (result['success'] == true) {
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(SnackBar(
                                content: Text(existing == null
                                    ? 'Routine added successfully'
                                    : 'Routine updated successfully'),
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10)),
                                backgroundColor: Colors.green.shade600,
                              ));
                              _loadTasks();
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                      content:
                                          Text(result['message'] ?? 'Failed')));
                            }
                          }
                        },
                        child: Text(
                          existing == null ? 'Create Routine' : 'Save Changes',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildTextField(
      TextEditingController controller, String label, IconData icon,
      {int maxLines = 1}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.grey),
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.primary, width: 1.5)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }

  Widget _buildDropdown(
      {required String value,
      required List<String> items,
      required String label,
      required Function(String?) onChanged}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down_rounded),
          items: items
              .map((p) => DropdownMenuItem(
                  value: p,
                  child: Text(
                      p.isEmpty ? "" : p[0].toUpperCase() + p.substring(1))))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Future<void> _deleteTask(String taskId) async {
    final result = await _taskService.deleteTask(taskId);
    if (mounted) {
      if (result['success'] == true) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Routine removed')));
        _loadTasks();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(result['message'] ?? 'Failed to delete')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final list = _currentDayTasks;
    final now = DateTime.now();
    // Calculate start/end of week for display (assuming Mon-Sun)
    final currentWeekday = now.weekday;
    final startOfWeek = now.subtract(Duration(days: currentWeekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));
    final dateRange =
        "${_monthName(startOfWeek.month)} ${startOfWeek.day} - ${_monthName(endOfWeek.month)} ${endOfWeek.day}, ${now.year}";

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9), // Light grey background
      body: Column(
        children: [
          // Dark Blue Header
          Container(
            padding:
                const EdgeInsets.only(top: 50, bottom: 20, left: 16, right: 16),
            decoration: const BoxDecoration(
              color: Color(0xFF1E3A8A), // Dark Blue
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(
                    0), // Flat bottom as per image, or slight curve if preferred
                bottomRight: Radius.circular(0),
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new,
                          color: Colors.white, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      child: Text(
                        "Weekly Schedule",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 40), // Balance the back button
                  ],
                ),
              ],
            ),
          ),

          // Date Range & Day Selector Section
          Container(
            color: const Color(0xFFF1F5F9),
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Column(
              children: [
                // Day Selector
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios,
                            size: 16, color: Color(0xFF1E3A8A)),
                        onPressed: () {
                          setState(() {
                            _selectedDayIndex = (_selectedDayIndex - 1) % 7;
                            if (_selectedDayIndex < 0) _selectedDayIndex = 6;
                            _fadeController.forward(from: 0.0);
                          });
                        },
                      ),
                      Expanded(
                        child: Center(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: _days.asMap().entries.map((entry) {
                                final i = entry.key;
                                final isSelected = _selectedDayIndex == i;
                                return GestureDetector(
                                  onTap: () {
                                    setState(() => _selectedDayIndex = i);
                                    _fadeController.forward(from: 0.0);
                                  },
                                  child: Container(
                                    width: 50,
                                    height: 40,
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 4),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? const Color(0xFF3B82F6)
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(10),
                                      boxShadow: [
                                        if (!isSelected)
                                          BoxShadow(
                                            color:
                                                Colors.black.withOpacity(0.05),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          ),
                                      ],
                                    ),
                                    child: Text(
                                      _days[i],
                                      style: TextStyle(
                                        color: isSelected
                                            ? Colors.white
                                            : const Color(0xFF64748B),
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.arrow_forward_ios,
                            size: 16, color: Color(0xFF1E3A8A)),
                        onPressed: () {
                          setState(() {
                            _selectedDayIndex = (_selectedDayIndex + 1) % 7;
                            _fadeController.forward(from: 0.0);
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Tasks List
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Received Tasks",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : list.isEmpty
                            ? Center(
                                child: Text(
                                  "No tasks for ${_days[_selectedDayIndex]}",
                                  style:
                                      const TextStyle(color: Color(0xFF94A3B8)),
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.only(bottom: 80),
                                itemCount: list.length,
                                itemBuilder: (ctx, i) {
                                  final task = list[i];
                                  return _buildTaskItem(task);
                                },
                              ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openAddRoutineModal(),
        backgroundColor: const Color(0xFF3B82F6),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  String _monthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return months[month - 1];
  }

  Widget _buildTaskItem(Task task) {
    // Determine icon and color based on category/title
    IconData icon = Icons.task_alt;
    Color iconBgColor = const Color(0xFFE0F2FE); // Light Blue
    Color iconColor = const Color(0xFF0284C7); // Blue

    if (task.category.toLowerCase().contains('baby')) {
      icon = Icons.child_care;
      iconBgColor = const Color(0xFFFCE7F3); // Light Pink
      iconColor = const Color(0xFFEC4899); // Pink
    } else if (task.category.toLowerCase().contains('house')) {
      icon = Icons.home;
      iconBgColor = const Color(0xFFDCFCE7); // Light Green
      iconColor = const Color(0xFF10B981); // Green
    } else if (task.title.toLowerCase().contains('lunch') ||
        task.title.toLowerCase().contains('dinner')) {
      icon = Icons.restaurant;
      iconBgColor = const Color(0xFFFEF3C7); // Light Orange
      iconColor = const Color(0xFFF59E0B); // Orange
    }

    return GestureDetector(
      onTap: () => _openAddRoutineModal(existing: task),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: iconBgColor,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 16),

            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    task.times.isNotEmpty
                        ? task.times.first
                        : (task.description ?? "No details"),
                    style: const TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 13,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            // Status Indicator
            if (task.status == 'completed')
              const Icon(Icons.check_circle, color: Color(0xFF10B981), size: 24)
            else
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: _priorityColor(task.priority),
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
