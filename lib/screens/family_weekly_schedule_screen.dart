// Family Weekly Schedule Screen - Read Only
import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../services/task_service.dart';
import '../services/auth_service.dart';
import '../models/task.dart';

class FamilyWeeklyScheduleScreen extends StatefulWidget {
  const FamilyWeeklyScheduleScreen({super.key});

  @override
  State<FamilyWeeklyScheduleScreen> createState() =>
      _FamilyWeeklyScheduleScreenState();
}

class _FamilyWeeklyScheduleScreenState extends State<FamilyWeeklyScheduleScreen>
    with TickerProviderStateMixin {
  final TaskService _taskService = TaskService();
  final AuthService _authService = AuthService();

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
  bool _isLoading = true;
  String? _currentUserId;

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

    // Get current user ID
    final profile = await _authService.getProfile();
    if (profile['success'] == true) {
      _currentUserId = profile['user'].id;
    }

    await _loadTasks();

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
        // Filter for weekly tasks assigned to the current user
        _allWeeklyTasks = tasks
            .where((t) => t.type == 'weekly' && t.assignedTo == _currentUserId)
            .toList();
      });
    }
  }

  List<Task> get _currentDayTasks {
    final targetDay = _selectedDayIndex + 1; // 1-7
    return _allWeeklyTasks
        .where((t) => t.daysOfWeek.contains(targetDay))
        .toList();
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

  Future<void> _toggleTaskCompletion(Task task) async {
    final newStatus = task.status == 'completed' ? 'pending' : 'completed';
    final result = await _taskService.updateTask(
      taskId: task.id,
      status: newStatus,
    );

    if (result['success'] == true) {
      _loadTasks();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(newStatus == 'completed'
                ? 'Task completed!'
                : 'Task marked as pending'),
            backgroundColor:
                newStatus == 'completed' ? Colors.green : Colors.orange,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 1),
          ),
        );
      }
    }
  }

  void _showTaskDetailsModal(Task task) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return SafeArea(
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              boxShadow: [
                BoxShadow(
                    color: Colors.black26, blurRadius: 20, spreadRadius: 5)
              ],
            ),
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.75,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.task_alt,
                            color: AppColors.primary, size: 28),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              task.title,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: _priorityColor(task.priority)
                                    .withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                "${task.priority.toUpperCase()} PRIORITY",
                                style: TextStyle(
                                  color: _priorityColor(task.priority),
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    "Description",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    task.description?.isNotEmpty == true
                        ? task.description!
                        : "No description provided.",
                    style: const TextStyle(
                      fontSize: 16,
                      color: Color(0xFF1E293B),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (task.times.isNotEmpty) ...[
                    const Text(
                      "Scheduled Time",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.access_time_rounded,
                            size: 20, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Text(
                          task.times.first,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                  ],
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text("Close",
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = _currentDayTasks;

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
                bottomLeft: Radius.circular(0),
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

          // Day Selector Section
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
                                  return AnimatedBuilder(
                                    animation: _fadeController,
                                    builder: (context, child) {
                                      final double slide =
                                          50.0 * (1.0 - _fadeController.value);
                                      return Opacity(
                                        opacity: _fadeController.value,
                                        child: Transform.translate(
                                          offset: Offset(
                                              0,
                                              slide +
                                                  (i * 10)), // Staggered effect
                                          child: child,
                                        ),
                                      );
                                    },
                                    child: _buildTaskCard(task),
                                  );
                                },
                              ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCard(Task task) {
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

    final isCompleted = task.status == 'completed';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.grey.withOpacity(0.08),
              blurRadius: 15,
              offset: const Offset(0, 5)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Checkbox
            GestureDetector(
              onTap: () => _toggleTaskCompletion(task),
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: isCompleted
                      ? const Color(0xFF10B981)
                      : Colors.transparent,
                  border: Border.all(
                    color: isCompleted
                        ? const Color(0xFF10B981)
                        : Colors.grey.shade400,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: isCompleted
                    ? const Icon(Icons.check, color: Colors.white, size: 16)
                    : null,
              ),
            ),
            const SizedBox(width: 16),
            // Priority Indicator
            Container(
              width: 4,
              height: 50,
              decoration: BoxDecoration(
                color: _priorityColor(task.priority),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 16),
            // Content
            Expanded(
              child: GestureDetector(
                onTap: () => _showTaskDetailsModal(task),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: isCompleted
                            ? Colors.grey.shade400
                            : const Color(0xFF2D3142),
                        decoration:
                            isCompleted ? TextDecoration.lineThrough : null,
                        decorationColor: Colors.grey.shade400,
                        decorationThickness: 2,
                      ),
                    ),
                    if (task.description != null &&
                        task.description!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        task.description!,
                        style: TextStyle(
                          color: isCompleted
                              ? Colors.grey.shade400
                              : Colors.grey.shade600,
                          fontSize: 13,
                          decoration:
                              isCompleted ? TextDecoration.lineThrough : null,
                          decorationColor: Colors.grey.shade400,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        if (task.times.isNotEmpty) ...[
                          Icon(
                            Icons.access_time_rounded,
                            size: 14,
                            color: isCompleted
                                ? Colors.grey.shade400
                                : AppColors.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            task.times.first,
                            style: TextStyle(
                              color: isCompleted
                                  ? Colors.grey.shade400
                                  : AppColors.primary,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            task.category,
                            style: TextStyle(
                              color: isCompleted
                                  ? Colors.grey.shade400
                                  : Colors.grey.shade700,
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
