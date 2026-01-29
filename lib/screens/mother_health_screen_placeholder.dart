import 'package:flutter/material.dart';
import 'dart:math';
import '../services/health_service.dart';
import '../models/health_log.dart';

class MotherHealthScreenPlaceholder extends StatefulWidget {
  const MotherHealthScreenPlaceholder({super.key});

  @override
  State<MotherHealthScreenPlaceholder> createState() => _MotherHealthScreenPlaceholderState();
}

class _MotherHealthScreenPlaceholderState extends State<MotherHealthScreenPlaceholder> {
  final HealthService _healthService = HealthService();
  bool _isLoading = true;
  List<HealthLog> _logs = [];
  HealthLog? _latestLog;

  @override
  void initState() {
    super.initState();
    _fetchHealthData();
  }

  Future<void> _fetchHealthData() async {
    setState(() => _isLoading = true);
    try {
      final response = await _healthService.getHealthLogs();
      if (response['success'] == true && response['logs'] != null) {
        final List<dynamic> logsJson = response['logs'];
        _logs = logsJson.map((json) => HealthLog.fromJson(json)).toList();
        if (_logs.isNotEmpty) {
          _logs.sort((a, b) => b.date.compareTo(a.date));
          _latestLog = _logs.first;
        }
      }
    } catch (e) {
      debugPrint("Error fetching health data: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F8), // Soft neutral background
      body: SafeArea(
        child: _isLoading 
          ? _buildLoadingState()
          : RefreshIndicator(
              onRefresh: _fetchHealthData,
              color: const Color(0xFFC2185B),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  _buildHeader(),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        _buildSectionTitle("Today's Health Overview"),
                        const SizedBox(height: 16),
                        _buildStatusGrid(),
                        const SizedBox(height: 32),
                        _buildSectionTitle("Weekly Trends"),
                        const SizedBox(height: 16),
                        _buildTrendsCard(),
                        const SizedBox(height: 32),
                        _buildSectionTitle("Recent Activity"),
                        const SizedBox(height: 16),
                        _buildActivityTimeline(),
                        const SizedBox(height: 40),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Navigation or Modal to add new log
        },
        backgroundColor: const Color(0xFFC2185B),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: CircularProgressIndicator(color: Color(0xFFC2185B)),
    );
  }

  Widget _buildHeader() {
    return SliverToBoxAdapter(
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 32, 24, 40),
        decoration: const BoxDecoration(
          color: Color(0xFFC2185B),
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(36),
            bottomRight: Radius.circular(36),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 20,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Health Dashboard',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Monitoring your postpartum wellness journey',
              style: TextStyle(
                fontSize: 15,
                color: Colors.white.withOpacity(0.85),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Color(0xFF1F2937),
      ),
    );
  }

  Widget _buildStatusGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.1,
      children: [
        _buildStatusCard(
          "Mood",
          _latestLog?.mood ?? "Stable",
          _getMoodIcon(_latestLog?.mood),
          const Color(0xFFC2185B).withOpacity(0.1),
          const Color(0xFFC2185B),
        ),
        _buildEnergyCard(_latestLog?.energy ?? "Medium"),
        _buildStatusCard(
          "Pain",
          "${_latestLog?.pain ?? '2'}/10",
          Icons.healing_rounded,
          const Color(0xFFEF4444).withOpacity(0.1),
          const Color(0xFFEF4444),
          subtitle: "Normal range",
        ),
        _buildStatusCard(
          "Sleep",
          _latestLog?.sleep ?? "7h 30m",
          Icons.bedtime_rounded,
          const Color(0xFF3B82F6).withOpacity(0.1),
          const Color(0xFF3B82F6),
        ),
      ],
    );
  }

  Widget _buildStatusCard(String title, String value, IconData icon, Color bgColor, Color iconColor, {String? subtitle}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[600],
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 10, color: Colors.green, fontWeight: FontWeight.w600),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEnergyCard(String level) {
    double progress = 0.5;
    if (level.toLowerCase().contains("high")) progress = 0.8;
    if (level.toLowerCase().contains("low")) progress = 0.3;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFF59E0B).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.bolt_rounded, color: Color(0xFFF59E0B), size: 20),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Energy",
                    style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
                  ),
                  Text(
                    level,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFFF59E0B)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: const Color(0xFFF59E0B).withOpacity(0.1),
                  color: const Color(0xFFF59E0B),
                  minHeight: 6,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTrendsCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Weekly Wellness Pattern",
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF374151)),
              ),
              Icon(Icons.trending_up_rounded, color: Colors.green[400], size: 20),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(7, (index) {
              final heights = [40.0, 65.0, 50.0, 80.0, 60.0, 90.0, 70.0];
              final days = ["M", "T", "W", "T", "F", "S", "S"];
              final isToday = index == 5; // Simulating Saturday
              return _buildBar(heights[index], days[index], isToday);
            }),
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.check_circle_outline_rounded, color: Colors.green[400], size: 16),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  "You hit your sleep target 5 times this week!",
                  style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBar(double height, String day, bool isHighlighted) {
    return Column(
      children: [
        Container(
          width: 14,
          height: height,
          decoration: BoxDecoration(
            color: isHighlighted ? const Color(0xFFC2185B) : const Color(0xFFC2185B).withOpacity(0.2),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          day,
          style: TextStyle(
            fontSize: 10,
            fontWeight: isHighlighted ? FontWeight.bold : FontWeight.normal,
            color: isHighlighted ? const Color(0xFFC2185B) : Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildActivityTimeline() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildTimelineItem("8:00 AM", "Logged Mood", "Feeling Balanced", Icons.sentiment_satisfied_rounded, const Color(0xFFC2185B), isFirst: true),
          _buildTimelineItem("10:30 AM", "Rest Time", "30 min nap taken", Icons.bedtime_rounded, const Color(0xFF3B82F6)),
          _buildTimelineItem("2:00 PM", "Pain Check", "Mild discomfort (2/10)", Icons.healing_rounded, const Color(0xFFEF4444), isLast: true),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(String time, String title, String subtitle, IconData icon, Color color, {bool isFirst = false, bool isLast = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 60,
          child: Text(
            time,
            style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold),
          ),
        ),
        Column(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 14),
            ),
            if (!isLast)
              Container(
                width: 1,
                height: 40,
                color: Colors.grey[200],
              ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1F2937))),
              const SizedBox(height: 2),
              Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ],
    );
  }

  IconData _getMoodIcon(String? mood) {
    if (mood == null) return Icons.sentiment_neutral_rounded;
    final m = mood.toLowerCase();
    if (m.contains("happy") || m.contains("good")) return Icons.sentiment_very_satisfied_rounded;
    if (m.contains("sad")) return Icons.sentiment_very_dissatisfied_rounded;
    if (m.contains("anxious") || m.contains("stressed")) return Icons.sentiment_dissatisfied_rounded;
    return Icons.sentiment_satisfied_rounded;
  }
}
