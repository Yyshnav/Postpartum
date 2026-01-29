import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/health_service.dart';
import '../services/task_service.dart';
import '../models/health_log.dart';
import '../models/task.dart';
import '../widgets/dashboard_widgets.dart';

class MotherStatusScreen extends StatefulWidget {
  const MotherStatusScreen({super.key});

  @override
  State<MotherStatusScreen> createState() => _MotherStatusScreenState();
}

class _MotherStatusScreenState extends State<MotherStatusScreen> {
  final HealthService _healthService = HealthService();
  final TaskService _taskService = TaskService();

  List<HealthLog> _healthLogs = [];
  List<Task> _tasks = [];
  bool _isLoading = true;

  // Mock Data for unsupported features
  final int _hydrationCurrent = 5;
  final int _hydrationTarget = 8;
  final List<String> _familyNotes = [
    "Mother felt dizzy in morning",
    "Ensure she eats protein lunch",
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    print("DEBUG: _loadData started");
    setState(() => _isLoading = true);
    try {
      print("DEBUG: Fetching health logs...");
      final healthRes = await _healthService.getHealthLogs();
      print("DEBUG: Health logs fetched: ${healthRes['success']}");
      
      print("DEBUG: Fetching tasks...");
      final taskRes = await _taskService.getTasks();
      print("DEBUG: Tasks fetched: ${taskRes['success']}");

      if (mounted) {
        setState(() {
          if (healthRes['success'] == true && healthRes['logs'] != null) {
            _healthLogs = (healthRes['logs'] as List)
                .map((l) => HealthLog.fromJson(l))
                .toList();
            _healthLogs.sort((a, b) => b.date.compareTo(a.date));
            print("DEBUG: Parsed ${_healthLogs.length} health logs");
          }
          if (taskRes['success'] == true) {
            _tasks = (taskRes['tasks'] as List?)?.cast<Task>() ?? [];
            print("DEBUG: Parsed ${_tasks.length} tasks");
          }
        });
      }
    } catch (e) {
      debugPrint("Error loading dashboard data: $e");
    } finally {
      if (mounted) {
        print("DEBUG: Setting isLoading = false");
        setState(() => _isLoading = false);
      }
    }
  }

  double _calculateOverallScore() {
    if (_healthLogs.isEmpty) return 74.0; // Default example
    final latest = _healthLogs.first;
    double score = 60.0;
    
    // Mood
    if (['happy', 'good'].contains(latest.mood.toLowerCase())) score += 15;
    if (['sad', 'low'].contains(latest.mood.toLowerCase())) score -= 10;
    
    // Sleep
    final sleep = int.tryParse(latest.sleep.replaceAll(RegExp(r'[^0-9]'), '')) ?? 6;
    if (sleep >= 7) score += 15;
    if (sleep < 5) score -= 10;

    // Tasks
    final todayTasks = _tasks.where((t) => t.status == 'completed').length;
    final totalTasks = _tasks.length;
    if (totalTasks > 0) score += (todayTasks / totalTasks) * 10;

    return score.clamp(0.0, 100.0);
  }

  @override
  Widget build(BuildContext context) {
    final score = _calculateOverallScore();
    final latestLog = _healthLogs.isNotEmpty ? _healthLogs.first : null;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                _buildAppBar(),
                SliverPadding(
                  padding: const EdgeInsets.all(20),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      // 1. TODAY’S HEALTH SUMMARY
                      _buildHealthSummary(score, latestLog),
                      const SizedBox(height: 24),

                      // 7. RED ALERTS (Moved up for visibility)
                      _buildAlertsSection(score),
                      const SizedBox(height: 24),

                      // 2. DAILY CHECK-IN SUMMARY
                      _buildSectionTitle("Daily Check-In Summary"),
                      _buildDailyCheckIn(latestLog),
                      const SizedBox(height: 24),

                      // 3. TASK COMPLETION SUMMARY
                      _buildSectionTitle("Task Completion"),
                      _buildTaskSummary(),
                      const SizedBox(height: 24),

                      // 4. MEDICATION ADHERENCE
                      _buildSectionTitle("Medication Adherence"),
                      _buildMedicationAdherence(),
                      const SizedBox(height: 24),

                      // 5. SYMPTOM TRACKER
                      _buildSectionTitle("Symptom Tracker"),
                      _buildSymptomTracker(latestLog),
                      const SizedBox(height: 24),

                      // 6. MOTHER ACTIVITY TIMELINE
                      _buildSectionTitle("Activity Timeline"),
                      _buildTimeline(),
                      const SizedBox(height: 24),

                      // 8. DOCTOR APPOINTMENT SUMMARY
                      _buildSectionTitle("Upcoming Appointments"),
                      _buildDoctorAppointments(),
                      const SizedBox(height: 24),

                      // 9. RECOVERY TRENDS
                      _buildSectionTitle("Recovery Trends"),
                      _buildRecoveryTrends(),
                      const SizedBox(height: 24),

                      // 10. NOTES FROM FAMILY/ADMIN
                      _buildSectionTitle("Family Notes"),
                      _buildFamilyNotes(),
                      const SizedBox(height: 24),

                      // 11. WEEKLY SUMMARY
                      _buildSectionTitle("Weekly AI Insights"),
                      _buildWeeklySummary(score),
                      const SizedBox(height: 40),
                    ]),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 100.0,
      floating: false,
      pinned: true,
      backgroundColor: const Color(0xFFF8FAFC),
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF1E293B)),
        onPressed: () => Navigator.pop(context),
      ),
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 60, bottom: 16),
        title: const Text(
          "Mother Status Dashboard",
          style: TextStyle(
            color: Color(0xFF1E293B),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Color(0xFF1E293B),
        ),
      ),
    );
  }

  // 1. HEALTH SUMMARY
  Widget _buildHealthSummary(double score, HealthLog? log) {
    String status = score > 80 ? "Excellent" : (score > 60 ? "Good" : "Needs Attention");
    Color statusColor = score > 80 ? const Color(0xFF10B981) : (score > 60 ? const Color(0xFF3B82F6) : const Color(0xFFEF4444));

    return Column(
      children: [
        HealthScoreCard(score: score, label: status, color: statusColor),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: QuickStatCard(
                title: "Hydration",
                value: "$_hydrationCurrent/$_hydrationTarget",
                subValue: "Cups",
                icon: Icons.water_drop,
                color: const Color(0xFF3B82F6),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: QuickStatCard(
                title: "Sleep",
                value: log?.sleep ?? "--",
                subValue: "Hours",
                icon: Icons.bedtime,
                color: const Color(0xFF8B5CF6),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: QuickStatCard(
                title: "Mood",
                value: log?.mood ?? "--",
                subValue: "Status",
                icon: Icons.sentiment_satisfied,
                color: const Color(0xFFF59E0B),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // 2. DAILY CHECK-IN
  Widget _buildDailyCheckIn(HealthLog? log) {
    if (log == null) return const Text("No check-in logged today.");
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          _buildDetailRow("Mood", log.mood),
          const Divider(),
          _buildDetailRow("Pain Level", log.pain),
          const Divider(),
          _buildDetailRow("Energy", log.energy),
          const Divider(),
          _buildDetailRow("Sleep", log.sleep),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Color(0xFF64748B))),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
        ],
      ),
    );
  }

  // 3. TASK SUMMARY
  Widget _buildTaskSummary() {
    final total = _tasks.length;
    final completed = _tasks.where((t) => t.status == 'completed').length;
    final pending = total - completed;
    
    final daily = _tasks.where((t) => t.type == 'daily').length;
    final oneTime = _tasks.where((t) => t.type == 'one-time').length;
    final meds = _tasks.where((t) => t.type == 'medication').length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildTaskCounter("Total", total, Colors.blue),
              _buildTaskCounter("Done", completed, Colors.green),
              _buildTaskCounter("Pending", pending, Colors.orange),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildTaskTypeBadge("Daily", daily),
              _buildTaskTypeBadge("One-time", oneTime),
              _buildTaskTypeBadge("Meds", meds),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCounter(String label, int count, Color color) {
    return Column(
      children: [
        Text(count.toString(), style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
      ],
    );
  }

  Widget _buildTaskTypeBadge(String label, int count) {
    return Row(
      children: [
        Icon(Icons.check_circle_outline, size: 16, color: Colors.grey[400]),
        const SizedBox(width: 4),
        Text("$count $label", style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
      ],
    );
  }

  // 4. MEDICATION ADHERENCE
  Widget _buildMedicationAdherence() {
    final meds = _tasks.where((t) => t.type == 'medication').toList();
    if (meds.isEmpty) return const Text("No medications scheduled.");

    // Mock adherence calculation
    int totalScheduled = meds.fold(0, (sum, t) => sum + t.frequency);
    int taken = meds.where((t) => t.status == 'completed').length; // Simplified logic
    double adherence = totalScheduled > 0 ? (taken / totalScheduled) * 100 : 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "${adherence.toInt()}% Adherence — ${adherence > 80 ? 'Improving' : 'Needs Focus'}",
          style: TextStyle(
            color: adherence > 80 ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...meds.map((m) => Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(m.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(
                    "Times: ${m.times.join(', ')}",
                    style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: m.status == 'completed' ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  m.status == 'completed' ? "Taken" : "Pending",
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: m.status == 'completed' ? Colors.green : Colors.orange,
                  ),
                ),
              ),
            ],
          ),
        )).toList(),
      ],
    );
  }

  // 5. SYMPTOM TRACKER
  Widget _buildSymptomTracker(HealthLog? log) {
    // Mock symptoms based on pain level or random
    List<Map<String, String>> symptoms = [];
    if (log != null && log.pain.toLowerCase() != 'none') {
      symptoms.add({'label': 'Pain (${log.pain})', 'severity': 'Moderate'});
    }
    // Add some mock ones for demo
    symptoms.add({'label': 'Fatigue', 'severity': 'Moderate'});
    symptoms.add({'label': 'Swelling', 'severity': 'Normal'});

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: symptoms.map((s) => SymptomChip(label: s['label']!, severity: s['severity']!)).toList(),
    );
  }

  // 6. TIMELINE
  Widget _buildTimeline() {
    // Mock timeline events
    final events = [
      {'time': '7:30 AM', 'title': 'Took Iron Tablet', 'icon': Icons.medication, 'color': Colors.pink},
      {'time': '9:00 AM', 'title': 'Breakfast', 'icon': Icons.restaurant, 'color': Colors.orange},
      {'time': '1:00 PM', 'title': 'Logged "Feeling Tired"', 'icon': Icons.edit_note, 'color': Colors.blue},
      {'time': '3:00 PM', 'title': 'Completed Baby Care', 'icon': Icons.child_care, 'color': Colors.purple},
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: List.generate(events.length, (index) {
          final e = events[index];
          return TimelineItem(
            time: e['time'] as String,
            title: e['title'] as String,
            icon: e['icon'] as IconData,
            color: e['color'] as Color,
            isLast: index == events.length - 1,
          );
        }),
      ),
    );
  }

  // 7. ALERTS
  Widget _buildAlertsSection(double score) {
    List<Widget> alerts = [];
    if (score < 60) {
      alerts.add(const AlertBanner(message: "Health Score dropped below threshold", isCritical: true));
    }
    // Mock alerts
    alerts.add(const AlertBanner(message: "Hydration goal not met yet", isCritical: false));

    if (alerts.isEmpty) return const SizedBox.shrink();
    return Column(children: alerts);
  }

  // 8. DOCTOR APPOINTMENTS
  Widget _buildDoctorAppointments() {
    // Mock appointment
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFBFDBFE)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: const Icon(Icons.medical_services, color: Color(0xFF3B82F6)),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Dr. Sarah Smith", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text("Tomorrow, 10:00 AM", style: TextStyle(color: Color(0xFF1E40AF), fontWeight: FontWeight.w500)),
                Text("Postpartum Checkup", style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 9. RECOVERY TRENDS (Mock)
  Widget _buildRecoveryTrends() {
    return Row(
      children: [
        Expanded(child: _buildTrendCard("Sleep", Icons.bedtime, Colors.purple, [4, 5, 6, 5, 7, 6, 7])),
        const SizedBox(width: 12),
        Expanded(child: _buildTrendCard("Mood", Icons.sentiment_satisfied, Colors.orange, [3, 4, 3, 5, 4, 5, 5])),
      ],
    );
  }

  Widget _buildTrendCard(String title, IconData icon, Color color, List<double> data) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 40,
            child: CustomPaint(
              painter: BarChartPainter(data: data, color: color.withOpacity(0.5)),
              size: Size.infinite,
            ),
          ),
        ],
      ),
    );
  }

  // 10. FAMILY NOTES
  Widget _buildFamilyNotes() {
    return Column(
      children: _familyNotes.map((note) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Text(note, style: const TextStyle(color: Color(0xFF334155))),
      )).toList(),
    );
  }

  // 11. WEEKLY SUMMARY
  Widget _buildWeeklySummary(double score) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.auto_awesome, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Text("AI Weekly Insight", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            score > 70 
                ? "Mother is showing great recovery progress this week! Sleep patterns are stabilizing, and mood has improved significantly."
                : "Recovery is steady but requires attention. Sleep duration has dropped slightly, which may be affecting mood. Consider adjusting the schedule.",
            style: const TextStyle(color: Colors.white, height: 1.5),
          ),
        ],
      ),
    );
  }
}

// Reusing BarChartPainter from previous step (or import it if moved to widgets)
class BarChartPainter extends CustomPainter {
  final List<double> data;
  final Color color;

  BarChartPainter({required this.data, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;
    final barWidth = size.width / (data.length * 2);
    final maxVal = data.reduce((curr, next) => curr > next ? curr : next);
    final paint = Paint()..color = color..style = PaintingStyle.fill;

    for (int i = 0; i < data.length; i++) {
      final val = data[i];
      final barHeight = (val / (maxVal == 0 ? 1 : maxVal)) * size.height;
      final x = (i * 2 * barWidth) + (barWidth / 2);
      final y = size.height - barHeight;
      canvas.drawRRect(RRect.fromRectAndCorners(Rect.fromLTWH(x, y, barWidth, barHeight), topLeft: const Radius.circular(4), topRight: const Radius.circular(4)), paint);
    }
  }
  @override
  bool shouldRepaint(covariant BarChartPainter oldDelegate) => true;
}
