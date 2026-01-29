import 'package:flutter/material.dart';
import 'dart:async';
import '../utils/mother_theme.dart';

class MotherDashboardScreen extends StatefulWidget {
  const MotherDashboardScreen({super.key});

  @override
  State<MotherDashboardScreen> createState() => _MotherDashboardScreenState();
}

class _MotherDashboardScreenState extends State<MotherDashboardScreen> {
  String _currentTime = '';
  Timer? _timer;

  // Data
  final String _motherName = 'Anna';
  final String _currentMood = 'Happy';
  final int _energyLevel = 4;
  final int _painLevel = 2;
  final double _sleepHours = 6.5;
  final int _waterCups = 5;
  final int _targetWaterCups = 8;
  final int _pendingTasks = 4;
  final int _completedTasks = 3;

  @override
  void initState() {
    super.initState();
    _updateTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateTime();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _updateTime() {
    final now = DateTime.now();
    setState(() {
      _currentTime = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";
    });
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  String _getDate() {
    final now = DateTime.now();
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return "${days[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MotherTheme.surface,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: Container(
          decoration: BoxDecoration(
            color: MotherTheme.primary,
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(30),
              bottomRight: Radius.circular(30),
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Mother Care',
                    style: MotherTheme.titleStyle.copyWith(color: Colors.white, fontSize: 20),
                  ),
                  CircleAvatar(
                    backgroundColor: Colors.white.withOpacity(0.2),
                    child: const Icon(Icons.person, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // 1. Header (Greeting) - Remains top-most in body
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_getGreeting()}, $_motherName',
                      style: MotherTheme.titleStyle.copyWith(fontSize: 26),
                    ),
                    Text(
                      '$_currentTime • ${_getDate()}',
                      style: MotherTheme.bodyStyle,
                    ),
                  ],
                ),
              ),
            ),

            // 2. Alert Card
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 10, 24, 0),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: MotherTheme.primary,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: MotherTheme.primary.withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline_rounded, color: Colors.white, size: 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          "You missed today's iron supplement.",
                          style: MotherTheme.subtitleStyle.copyWith(color: Colors.white, fontSize: 14),
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, color: Colors.white70),
                    ],
                  ),
                ),
              ),
            ),

            // 3. Motivation Quote Card
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: MotherTheme.primaryLight,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Text("✨", style: TextStyle(fontSize: 18)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "You're doing amazing. One step at a time 🤍",
                          style: MotherTheme.bodyStyle.copyWith(
                            color: MotherTheme.primary,
                            fontWeight: FontWeight.w600,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // 4. Today's Snapshot Section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Today's Snapshot", style: MotherTheme.subtitleStyle),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 120,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        clipBehavior: Clip.none,
                        physics: const BouncingScrollPhysics(),
                        children: [
                          _buildSnapshotCard('Mood', _currentMood, Icons.sentiment_satisfied_alt, const Color(0xFFFFA726)),
                          _buildSnapshotCard('Energy', '$_energyLevel/5', Icons.bolt, const Color(0xFF66BB6A)),
                          _buildSnapshotCard('Pain', '$_painLevel/10', Icons.healing, const Color(0xFFEF5350)),
                          _buildSnapshotCard('Sleep', '${_sleepHours}h', Icons.bedtime, const Color(0xFF5C6BC0)),
                          _buildSnapshotCard('Water', '$_waterCups/$_targetWaterCups', Icons.water_drop, const Color(0xFF29B6F6)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 5. Quick Actions Section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Quick Actions', style: MotherTheme.subtitleStyle),
                    const SizedBox(height: 16),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 3,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.0,
                      children: [
                        _buildQuickAction('Log Mood', Icons.sentiment_satisfied_alt, const Color(0xFFFFA726), () {}),
                        _buildQuickAction('Log Pain', Icons.healing, const Color(0xFFEF5350), () {}),
                        _buildQuickAction('Log Water', Icons.water_drop, const Color(0xFF29B6F6), () {}),
                        _buildQuickAction('Log Symptoms', Icons.list_alt, const Color(0xFF9C27B0), () {}),
                        _buildQuickAction('Log Sleep', Icons.bedtime, const Color(0xFF5C6BC0), () {}),
                        _buildQuickAction('More', Icons.more_horiz, const Color(0xFF6B7280), () {}),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // 6. Today's Tasks Section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: MotherTheme.cardDecoration,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Today's Tasks", style: MotherTheme.subtitleStyle),
                          Text(
                            'View All',
                            style: MotherTheme.labelStyle.copyWith(color: MotherTheme.primary, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: _buildTaskStat('Pending', _pendingTasks, const Color(0xFFFFA726))),
                          const SizedBox(width: 16),
                          Expanded(child: _buildTaskStat('Completed', _completedTasks, const Color(0xFF66BB6A))),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // 7. Medication Section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: MotherTheme.cardDecoration,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Medications Due Today', style: MotherTheme.subtitleStyle),
                      const SizedBox(height: 16),
                      _buildInfoItem('Prenatal Vitamins', '9:00 AM', Icons.medication_outlined, true),
                      _buildInfoItem('Iron Supplement', '2:00 PM', Icons.medication_outlined, false),
                    ],
                  ),
                ),
              ),
            ),

            // 8. SOS Emergency
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 30),
                child: _buildSupportButton('SOS Emergency', Icons.phone_in_talk, const Color(0xFFEF4444)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- HELPERS ---

  Widget _buildSnapshotCard(String label, String value, IconData icon, Color color) {
    return Container(
      width: 100,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(12),
      decoration: MotherTheme.cardDecoration,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 8),
          Text(value, style: MotherTheme.subtitleStyle.copyWith(fontSize: 14)),
          Text(label, style: MotherTheme.labelStyle),
        ],
      ),
    );
  }

  Widget _buildQuickAction(String label, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: MotherTheme.cardDecoration,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 8),
            Text(label, style: MotherTheme.labelStyle.copyWith(fontWeight: FontWeight.bold, fontSize: 11), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskStat(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Text(count.toString(), style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
          Text(label, style: MotherTheme.labelStyle.copyWith(color: color)),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String title, String time, IconData icon, bool done) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: MotherTheme.primaryLight, borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: MotherTheme.primary, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: MotherTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold, decoration: done ? TextDecoration.lineThrough : null)),
                Text(time, style: MotherTheme.labelStyle),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: MotherTheme.textSecondary, size: 20),
        ],
      ),
    );
  }

  Widget _buildSupportButton(String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(16), border: Border.all(color: color.withOpacity(0.2))),
      child: Column(
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 8),
          Text(label, style: MotherTheme.labelStyle.copyWith(fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}
