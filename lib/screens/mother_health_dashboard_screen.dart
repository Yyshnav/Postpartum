import 'package:flutter/material.dart';
import '../utils/mother_theme.dart';
import '../models/health_log.dart';
import '../services/health_service.dart';

class MotherHealthDashboardScreen extends StatefulWidget {
  final bool isFather;
  const MotherHealthDashboardScreen({super.key, this.isFather = false});

  @override
  State<MotherHealthDashboardScreen> createState() => _MotherHealthDashboardScreenState();
}

class _MotherHealthDashboardScreenState extends State<MotherHealthDashboardScreen> {
  final HealthService _healthService = HealthService();
  bool _isLoading = true;
  List<HealthLog> _logs = [];
  bool _isPhysicalExpanded = false;
  bool _isEmotionalExpanded = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final response = await _healthService.getHealthLogs();
      if (response['success'] == true && response['logs'] != null) {
        final List<dynamic> logsJson = response['logs'];
        _logs = logsJson.map((json) => HealthLog.fromJson(json)).toList();
        _logs.sort((a, b) => b.date.compareTo(a.date));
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
      backgroundColor: Colors.white,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: MotherTheme.primary))
          : SafeArea(
              child: RefreshIndicator(
                onRefresh: _loadData,
                color: MotherTheme.primary,
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 48),
                    _buildTodayStatus(),
                    const SizedBox(height: 48),
                    _buildRecurringSymptoms(),
                    const SizedBox(height: 48),
                    _buildPhysicalRecovery(),
                    const SizedBox(height: 48),
                    _buildEmotionalWellBeing(),
                    const SizedBox(height: 48),
                    _buildObservation(),
                    const SizedBox(height: 32),
                    _buildAlerts(),
                    const SizedBox(height: 100), // Bottom padding for tab bar
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Health Overview",
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1F2937),
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "Summary based on recent daily updates",
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[500],
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget _buildTodayStatus() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Today’s overall status",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RichText(
                text: const TextSpan(
                  style: TextStyle(fontSize: 15, height: 1.6, color: Color(0xFF4B5563)),
                  children: [
                    TextSpan(text: "Physical recovery is "),
                    TextSpan(
                      text: "stable",
                      style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF111827)),
                    ),
                    TextSpan(text: ".\nEmotional well-being appears "),
                    TextSpan(
                      text: "steady",
                      style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF111827)),
                    ),
                    TextSpan(text: "."),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRecurringSymptoms() {
    // Demo data as per spec
    final List<Map<String, dynamic>> symptoms = [
      {"name": "Headache", "days": "4 days"},
      {"name": "Pelvic discomfort", "days": "3 days"},
      {"name": "Heavy bleeding", "days": "2 days"},
      {"name": "Feverish feeling", "days": "2 days"},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Recurring physical symptoms (last 7 days)",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 16),
        ...symptoms.map((s) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                "${s['name']} — ${s['days']}",
                style: const TextStyle(fontSize: 15, color: Color(0xFF4B5563)),
              ),
            )),
      ],
    );
  }

  Widget _buildPhysicalRecovery() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Physical recovery",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          "Pain levels are stable. Bleeding has been mostly light.\nHydration is improving, while sleep has been inconsistent.",
          style: TextStyle(fontSize: 15, height: 1.6, color: Colors.grey[700]),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => setState(() => _isPhysicalExpanded = !_isPhysicalExpanded),
          child: Text(
            _isPhysicalExpanded ? "Hide details" : "View details",
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: MotherTheme.primary,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
        if (_isPhysicalExpanded) ...[
          const SizedBox(height: 20),
          _buildDetailRow("Pain", "Pain levels have remained stable."),
          _buildDetailRow("Bleeding", "Bleeding has been mostly light."),
          _buildDetailRow("Water intake", "Hydration has improved compared to previous days."),
          _buildDetailRow("Sleep", "Sleep duration has been inconsistent."),
        ],
      ],
    );
  }

  Widget _buildEmotionalWellBeing() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Emotional well-being",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          "Emotional state has remained steady over recent days.",
          style: TextStyle(fontSize: 15, height: 1.6, color: Colors.grey[700]),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => setState(() => _isEmotionalExpanded = !_isEmotionalExpanded),
          child: Text(
            _isEmotionalExpanded ? "Hide details" : "View details",
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: MotherTheme.primary,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
        if (_isEmotionalExpanded) ...[
          const SizedBox(height: 20),
          _buildDetailRow("Emotional energy", "Slightly drained"),
          _buildDetailRow("Motivation", "Somewhat present"),
          _buildDetailRow("Feeling supported", "Yes"),
          if (!widget.isFather) ...[
            // These would be hidden for Father as per rules
            // (Negative thought frequency, Anxiety details, Free-text notes)
            // For now, these are not in the standard summary but could be added for Mother only
          ],
        ],
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Colors.grey[500],
              textBaseline: TextBaseline.alphabetic,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              color: Color(0xFF374151),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildObservation() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Observation",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[200]!),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text(
            "Consistent rest is supporting recovery.",
            style: TextStyle(fontSize: 15, color: Color(0xFF4B5563), height: 1.5),
          ),
        ),
      ],
    );
  }

  Widget _buildAlerts() {
    // Only show if needed. Mocking an alert for demo.
    bool hasAlert = true; 

    if (!hasAlert) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Heavy bleeding noted on multiple days.",
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Color(0xFF374151),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Consider tracking closely and resting more today.",
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}

