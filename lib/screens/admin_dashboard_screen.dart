import 'package:PostDemo/screens/weekly_task_routine_screen.dart';
import 'package:PostDemo/services/alert_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/task_service.dart';
import '../models/task.dart';
import '../services/group_service.dart';
import '../models/family_group.dart';
import '../services/auth_service.dart';

// MAIN SECTIONS
import 'mother_overview_screen.dart';
import 'tasks_overview_screen.dart';
import 'alerts_screen.dart';
import 'mother_task_screen.dart';

// PREMIUM ACTION SCREENS
import 'create_task_screen.dart';
import 'assign_task_screen.dart';
import '../models/alert_model.dart';
import 'package:intl/intl.dart';
import 'manage_emergency_contacts_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final GroupService _groupService = GroupService();
  final TaskService _taskService = TaskService();
  final AlertService _alertService = AlertService();
  FamilyGroup? _familyGroup;
  List<Task> _tasks = [];
  List<Alert> _alerts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    await Future.wait([
      _loadGroupInfo(),
      _loadTasks(),
      _loadAlerts(),
    ]);
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadGroupInfo() async {
    final result = await _groupService.getMyGroup();
    if (mounted && result['success'] == true) {
      setState(() {
        _familyGroup = result['group'];
        _isLoading = false;
      });
    }
  }

  Future<void> _loadTasks() async {
    // We need current user ID to filter tasks
    final authService = AuthService();
    final profile = await authService.getProfile();
    String? currentUserId;
    if (profile['success'] == true) {
      currentUserId = profile['user'].id;
    }

    final result = await _taskService.getTasks();
    if (mounted && result['success'] == true) {
      final allTasks = (result['tasks'] as List<Task>?) ?? [];
      setState(() {
        if (currentUserId != null) {
          _tasks = allTasks
              .where((t) =>
                  t.assignedTo == currentUserId && t.status != 'completed')
              .toList();
        } else {
          _tasks = [];
        }
      });
    }
  }

  Future<void> _loadAlerts() async {
    final result = await _alertService.getAlerts();
    if (mounted && result['success'] == true) {
      setState(() {
        _alerts = (result['alerts'] as List<Alert>?) ?? [];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Blue Header Section
                  _buildHeader(),

                  // Content
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Stats Cards
                        _buildStatsCards(),
                        const SizedBox(height: 24),

                        // Quick Actions
                        _buildQuickActions(),
                        const SizedBox(height: 24),

                        // Your Tasks Section
                        _buildTasksSection(),
                        const SizedBox(height: 24),

                        // Notifications Section
                        _buildNotificationsSection(),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Welcome Back,",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "Admin",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  // Family Code Badge
                  if (_familyGroup != null)
                    GestureDetector(
                      onTap: () {
                        Clipboard.setData(
                            ClipboardData(text: _familyGroup!.groupCode));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Family code copied!'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                          border:
                              Border.all(color: Colors.white.withOpacity(0.3)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              "Family Code",
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.white.withOpacity(0.8),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Text(
                                  _familyGroup!.groupCode,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    fontSize: 16,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(Icons.copy,
                                    color: Colors.white, size: 14),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              // Mother Status Card
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const MotherOverviewScreen()),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.favorite,
                            color: Color(0xFF10B981), size: 28),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Mother's Status",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E3A8A),
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              "Tap to view details",
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios,
                          color: Color(0xFF64748B), size: 18),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsCards() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            icon: Icons.task_alt,
            label: "Tasks",
            value: "${_tasks.length}",
            color: const Color(0xFF3B82F6),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            icon: Icons.calendar_today,
            label: "Schedule",
            value: "View",
            color: const Color(0xFF8B5CF6),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const WeeklyTaskRoutineScreen()),
            ),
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
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Quick Actions",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E3A8A),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                icon: Icons.add_task,
                label: "Create Task",
                color: const Color(0xFF3B82F6),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CreateTaskScreen()),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionCard(
                icon: Icons.assignment_ind,
                label: "Assign Task",
                color: const Color(0xFF8B5CF6),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AssignTaskScreen()),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                icon: Icons.pregnant_woman,
                label: "Mother Tasks",
                color: const Color(0xFFEC4899),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MotherTaskScreen()),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionCard(
                icon: Icons.contact_phone,
                label: "Manage Contacts",
                color: const Color(0xFF10B981),
                onTap: () {
                  if (_familyGroup != null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            ManageEmergencyContactsScreen(group: _familyGroup!),
                      ),
                    ).then((_) => _loadData());
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Group information not loaded yet')),
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color, color.withOpacity(0.8)],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTasksSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Your Tasks",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E3A8A),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          const TasksOverviewScreen(isStandalone: true)),
                );
              },
              child: const Text(
                "View All",
                style: TextStyle(
                  color: Color(0xFF3B82F6),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _adminTasksList(context),
      ],
    );
  }

  Widget _adminTasksList(BuildContext context) {
    if (_tasks.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: Column(
            children: [
              Icon(Icons.task_alt, size: 48, color: Color(0xFF94A3B8)),
              SizedBox(height: 12),
              Text(
                'No pending tasks for you',
                style: TextStyle(fontSize: 16, color: Color(0xFF64748B)),
              ),
            ],
          ),
        ),
      );
    }

    // Show up to 5 tasks
    final displayTasks = _tasks.take(5).toList();

    return Column(
      children: displayTasks.map((t) => _taskTile(t)).toList(),
    );
  }

  Widget _taskTile(Task t) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
      child: CheckboxListTile(
        value: t.status == 'completed',
        onChanged: (val) async {
          if (val == true) {
            // Optimistic update: Update UI immediately
            final updatedTask =
                Task.fromJson(t.toJson()..['status'] = 'completed');
            final index = _tasks.indexWhere((task) => task.id == t.id);
            if (index != -1) {
              setState(() {
                _tasks[index] = updatedTask;
              });
            }

            // Mark as completed API
            final result = await _taskService.updateTask(
              taskId: t.id,
              status: 'completed',
            );

            if (mounted) {
              if (result['success'] == true) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Task completed!"),
                    backgroundColor: Color(0xFF10B981),
                  ),
                );
                // Small delay to let user see the strikethrough effect
                await Future.delayed(const Duration(milliseconds: 500));
                _loadTasks(); // Refresh (will remove completed task)
              } else {
                // Revert on failure
                if (index != -1) {
                  setState(() {
                    _tasks[index] = t;
                  });
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text(result['message'] ?? "Failed to update")),
                );
              }
            }
          }
        },
        title: Text(
          t.title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
            decoration:
                t.status == 'completed' ? TextDecoration.lineThrough : null,
            color: t.status == 'completed'
                ? const Color(0xFF94A3B8)
                : const Color(0xFF1E3A8A),
          ),
        ),
        subtitle: Text(
          "Due: ${t.dueDate != null ? "${t.dueDate!.hour}:${t.dueDate!.minute.toString().padLeft(2, '0')}" : "No date"}",
          style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
        ),
        activeColor: const Color(0xFF3B82F6),
        checkboxShape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        secondary: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF3B82F6).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.assignment_outlined,
              color: Color(0xFF3B82F6), size: 20),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }

  Widget _buildNotificationsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Important Notifications",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E3A8A),
          ),
        ),
        const SizedBox(height: 12),
        _alerts.isEmpty
            ? _buildNoAlertsPlaceholder()
            : _importantNotificationsCard(context),
      ],
    );
  }

  Widget _buildNoAlertsPlaceholder() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Center(
        child: Column(
          children: [
            Icon(Icons.notifications_none, size: 40, color: Color(0xFF94A3B8)),
            SizedBox(height: 8),
            Text(
              "No new notifications",
              style: TextStyle(color: Color(0xFF64748B), fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _importantNotificationsCard(BuildContext context) {
    // Show top 3 alerts
    final displayAlerts = _alerts.take(3).toList();

    return Column(
      children: displayAlerts.map((alert) {
        Color color;
        IconData icon;

        switch (alert.type.toLowerCase()) {
          case 'medication':
            color = const Color(0xFFF59E0B);
            icon = Icons.medication;
            break;
          case 'appointment':
            color = const Color(0xFF3B82F6);
            icon = Icons.calendar_today;
            break;
          case 'hydration':
            color = const Color(0xFF10B981);
            icon = Icons.water_drop;
            break;
          case 'emergency':
            color = const Color(0xFFEF4444);
            icon = Icons.warning_rounded;
            break;
          default:
            color = const Color(0xFF64748B);
            icon = Icons.notifications;
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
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
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            title: Text(
              alert.message,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: Color(0xFF1E3A8A),
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              DateFormat('MMM dd, hh:mm a').format(alert.timestamp),
              style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            ),
            trailing: const Icon(Icons.arrow_forward_ios,
                size: 16, color: Color(0xFF94A3B8)),
            onTap: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const AlertsScreen()));
            },
          ),
        );
      }).toList(),
    );
  }
}
