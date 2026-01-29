import 'package:flutter/material.dart';
import '../services/task_service.dart';
import '../services/health_service.dart';
import '../models/task.dart';
import '../models/health_log.dart';

class MotherOverviewScreen extends StatefulWidget {
  final bool showAppBar;
  const MotherOverviewScreen({super.key, this.showAppBar = true});

  @override
  State<MotherOverviewScreen> createState() => _MotherOverviewScreenState();
}

class _MotherOverviewScreenState extends State<MotherOverviewScreen> {
  final TaskService _taskService = TaskService();
  final HealthService _healthService = HealthService();

  List<Task> _tasks = [];
  List<HealthLog> _healthLogs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    try {
      final tasksResult = await _taskService.getTasks();
      final healthResult = await _healthService.getHealthLogs();

      if (mounted) {
        setState(() {
          if (tasksResult['success'] == true) {
            _tasks = (tasksResult['tasks'] as List?)?.cast<Task>() ?? [];
          }
          
          if (healthResult['success'] == true && healthResult['logs'] != null) {
            _healthLogs = (healthResult['logs'] as List)
                .map((l) => HealthLog.fromJson(l))
                .toList();
          }
        });
      }
    } catch (e) {
      debugPrint("Error loading mother data: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error loading data: $e"),
            backgroundColor: const Color(0xFFEF4444),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final content = _isLoading 
        ? const Center(
            child: CircularProgressIndicator(
              color: Color(0xFF3B82F6),
            ),
          )
        : RefreshIndicator(
            onRefresh: _loadData,
            color: const Color(0xFF3B82F6),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Summary Stats
                  _buildSummaryStats(),
                  const SizedBox(height: 24),

                  // Assigned Tasks Section
                  _sectionTitle("Assigned Tasks", Icons.assignment),
                  const SizedBox(height: 12),
                  _assignedTaskTable(),
                  const SizedBox(height: 24),

                  // Medication Section
                  _sectionTitle("Medication Status", Icons.medication),
                  const SizedBox(height: 12),
                  _medicineTable(),
                  const SizedBox(height: 24),

                  // Health Status Section
                  _sectionTitle("Health Status", Icons.favorite),
                  const SizedBox(height: 12),
                  _healthStatusCompact(),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          );

    if (widget.showAppBar) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: const Color(0xFF1E3A8A),
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            "Mother's Overview",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
        ),
        body: content,
      );
    } else {
      return Container(
        color: const Color(0xFFF8FAFC),
        child: content,
      );
    }
  }

  Widget _buildSummaryStats() {
    final totalTasks = _tasks.length;
    final completedTasks = _tasks.where((t) => t.status == 'completed').length;
    final pendingTasks = totalTasks - completedTasks;
    final medications = _tasks.where((t) => t.type == 'medication').length;

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            icon: Icons.task_alt,
            label: "Pending",
            value: "$pendingTasks",
            color: const Color(0xFF3B82F6),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            icon: Icons.check_circle,
            label: "Completed",
            value: "$completedTasks",
            color: const Color(0xFF10B981),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            icon: Icons.medication,
            label: "Meds",
            value: "$medications",
            color: const Color(0xFFEC4899),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF3B82F6).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: const Color(0xFF3B82F6), size: 20),
        ),
        const SizedBox(width: 12),
        Text(
          text,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E3A8A),
          ),
        ),
      ],
    );
  }

  Widget _assignedTaskTable() {
    final tasks = _tasks.where((t) => t.type != 'medication').take(10).toList();

    if (tasks.isEmpty) {
      return _emptyState("No assigned tasks", Icons.assignment_outlined);
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Color(0xFFF1F5F9),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: const [
                Expanded(
                  flex: 3,
                  child: Text(
                    "Task",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3A8A),
                      fontSize: 14,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    "Due Time",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3A8A),
                      fontSize: 14,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    "Status",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3A8A),
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Rows
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: tasks.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final task = tasks[index];
              String due = '--';
              if (task.dueDate != null) {
                due = "${task.dueDate!.hour}:${task.dueDate!.minute.toString().padLeft(2, '0')}";
              }
              return _taskRow(task.title, due, task.status);
            },
          ),
        ],
      ),
    );
  }

  Widget _taskRow(String title, String time, String status) {
    Color statusColor;
    Color bgColor;
    
    if (status.toLowerCase() == "completed") {
      statusColor = const Color(0xFF10B981);
      bgColor = const Color(0xFF10B981).withOpacity(0.1);
    } else if (status.toLowerCase() == "pending") {
      statusColor = const Color(0xFFF59E0B);
      bgColor = const Color(0xFFF59E0B).withOpacity(0.1);
    } else {
      statusColor = const Color(0xFFEF4444);
      bgColor = const Color(0xFFEF4444).withOpacity(0.1);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF1E3A8A),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              time,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF64748B),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                status,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: statusColor,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _medicineTable() {
    final meds = _tasks.where((t) => t.type == 'medication').take(10).toList();

    if (meds.isEmpty) {
      return _emptyState("No medication tasks", Icons.medication_outlined);
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Color(0xFFFCE7F3),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: const [
                Expanded(
                  flex: 3,
                  child: Text(
                    "Medicine",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFEC4899),
                      fontSize: 14,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    "Time",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFEC4899),
                      fontSize: 14,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    "Status",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFEC4899),
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Rows
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: meds.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final med = meds[index];
              String time = med.times.isNotEmpty ? med.times.first : '--';
              return _taskRow(med.title, time, med.status);
            },
          ),
        ],
      ),
    );
  }

  Widget _healthStatusCompact() {
    if (_healthLogs.isEmpty) {
      return _emptyState("No health logs available", Icons.favorite_outline);
    }

    final latest = _healthLogs.first;
    final List<Map<String, dynamic>> health = [
      {
        "title": "Mood",
        "value": latest.mood,
        "icon": Icons.sentiment_satisfied,
        "color": const Color(0xFFF59E0B),
      },
      {
        "title": "Energy",
        "value": latest.energy,
        "icon": Icons.bolt,
        "color": const Color(0xFF10B981),
      },
      {
        "title": "Pain",
        "value": latest.pain,
        "icon": Icons.healing,
        "color": const Color(0xFFEF4444),
      },
      {
        "title": "Sleep",
        "value": latest.sleep,
        "icon": Icons.bedtime,
        "color": const Color(0xFF8B5CF6),
      },
    ];

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _healthCard(health[0])),
            const SizedBox(width: 12),
            Expanded(child: _healthCard(health[1])),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _healthCard(health[2])),
            const SizedBox(width: 12),
            Expanded(child: _healthCard(health[3])),
          ],
        ),
      ],
    );
  }

  Widget _healthCard(Map<String, dynamic> h) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: (h["color"] as Color).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  h["icon"] as IconData,
                  color: h["color"] as Color,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                h["title"]!,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Color(0xFF1E3A8A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            h["value"]!,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: h["color"] as Color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(String message, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Column(
          children: [
            Icon(icon, size: 48, color: const Color(0xFF94A3B8)),
            const SizedBox(height: 12),
            Text(
              message,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
