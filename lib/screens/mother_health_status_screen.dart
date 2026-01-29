import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/health_service.dart';
import '../models/health_log.dart';

class MotherHealthStatusScreen extends StatefulWidget {
  const MotherHealthStatusScreen({super.key});

  @override
  State<MotherHealthStatusScreen> createState() =>
      _MotherHealthStatusScreenState();
}

class _MotherHealthStatusScreenState extends State<MotherHealthStatusScreen>
    with TickerProviderStateMixin {
  final HealthService _healthService = HealthService();
  List<HealthLog> _logs = [];
  bool _isLoading = true;
  int? _expandedIndex;

  // Animation controllers for smooth interactions
  late AnimationController _fabController;
  late Animation<double> _fabScaleAnimation;

  @override
  void initState() {
    super.initState();
    _loadData();
    _setupAnimations();
  }

  void _setupAnimations() {
    _fabController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _fabScaleAnimation = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _fabController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _fabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final result = await _healthService.getHealthLogs();
      if (mounted) {
        setState(() {
          if (result['success'] == true && result['logs'] != null) {
            _logs = (result['logs'] as List)
                .map((l) => HealthLog.fromJson(l))
                .toList();
            _logs.sort((a, b) => b.date.compareTo(a.date));
          }
        });
      }
    } catch (e) {
      debugPrint("Error loading health logs: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error loading data: $e"),
            backgroundColor: const Color(0xFFC2185B),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // Get mood emoji based on mood text
  String _getMoodEmoji(String mood) {
    switch (mood.toLowerCase()) {
      case 'happy':
      case 'joyful':
        return '😊';
      case 'calm':
      case 'peaceful':
        return '😌';
      case 'sad':
        return '😢';
      case 'anxious':
      case 'worried':
        return '😰';
      case 'tired':
      case 'exhausted':
        return '😫';
      case 'neutral':
        return '😐';
      case 'stressed':
        return '😓';
      case 'loved':
        return '🥰';
      default:
        return '😊';
    }
  }

  // Get energy level as percentage (0.0 to 1.0)
  double _getEnergyLevel(String energy) {
    switch (energy.toLowerCase()) {
      case 'very low':
        return 0.2;
      case 'low':
        return 0.35;
      case 'medium':
        return 0.5;
      case 'high':
        return 0.75;
      case 'very high':
        return 1.0;
      default:
        return 0.5;
    }
  }

  // Get pain level as numeric value
  int _getPainLevel(String pain) {
    switch (pain.toLowerCase()) {
      case 'none':
        return 0;
      case 'mild':
        return 2;
      case 'moderate':
        return 5;
      case 'severe':
        return 7;
      case 'extreme':
        return 10;
      default:
        // Try parsing if it's already a number
        final parsed = int.tryParse(pain.replaceAll(RegExp(r'[^0-9]'), ''));
        return parsed ?? 3;
    }
  }

  // Get sleep quality stars (1-5)
  int _getSleepStars(String sleep) {
    // Extract hours from sleep string
    final hours = double.tryParse(
            sleep.replaceAll(RegExp(r'[^0-9.]'), '').split(' ').first) ??
        0;
    if (hours >= 8) return 5;
    if (hours >= 7) return 4;
    if (hours >= 6) return 3;
    if (hours >= 4) return 2;
    return 1;
  }

  // Format date for display
  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = today.subtract(const Duration(days: 1));
      final logDate = DateTime(date.year, date.month, date.day);

      if (logDate == today) {
        return 'Today';
      } else if (logDate == yesterday) {
        return 'Yesterday';
      } else {
        return DateFormat('MMM d, yyyy').format(date);
      }
    } catch (e) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFC2185B),
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Health Status",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 20,
            letterSpacing: 0.5,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            onPressed: _loadData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFC2185B),
              ),
            )
          : _logs.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: _loadData,
                  color: const Color(0xFFC2185B),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildCurrentStatusCard(_logs.first),
                        const SizedBox(height: 20),
                        _buildWeeklyInsightCard(),
                        const SizedBox(height: 24),
                        _buildHistorySection(),
                      ],
                    ),
                  ),
                ),
      floatingActionButton: ScaleTransition(
        scale: _fabScaleAnimation,
        child: FloatingActionButton(
          onPressed: () {
            _fabController.forward().then((_) => _fabController.reverse());
            _showAddHealthLogModal();
          },
          backgroundColor: const Color(0xFFC2185B),
          elevation: 6,
          child: const Icon(Icons.add, color: Colors.white, size: 28),
        ),
      ),
    );
  }

  // ==================== EMPTY STATE ====================
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: const Color(0xFFC2185B).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.favorite_outline_rounded,
              size: 60,
              color: Color(0xFFC2185B),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            "No health logs yet",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Color(0xFF374151),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Start tracking your health\nto see your progress here",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey[600],
              height: 1.5,
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: _showAddHealthLogModal,
            icon: const Icon(Icons.add, color: Colors.white),
            label: const Text(
              "Log Today's Health",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFC2185B),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              elevation: 4,
            ),
          ),
        ],
      ),
    );
  }

  // ==================== CURRENT STATUS CARD ====================
  Widget _buildCurrentStatusCard(HealthLog log) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFC2185B).withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFC2185B).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.favorite_rounded,
                  color: Color(0xFFC2185B),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  "Today's Health Status",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFFC2185B).withOpacity(0.1),
                      const Color(0xFFE91E63).withOpacity(0.1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _formatDate(log.date),
                  style: const TextStyle(
                    color: Color(0xFFC2185B),
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // 2x2 Grid of status items
          Row(
            children: [
              Expanded(child: _buildMoodStatusItem(log.mood)),
              const SizedBox(width: 12),
              Expanded(child: _buildEnergyStatusItem(log.energy)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildPainStatusItem(log.pain)),
              const SizedBox(width: 12),
              Expanded(child: _buildSleepStatusItem(log.sleep)),
            ],
          ),
        ],
      ),
    );
  }

  // Mood Status Item
  Widget _buildMoodStatusItem(String mood) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFFC2185B).withOpacity(0.08),
            const Color(0xFFC2185B).withOpacity(0.03),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFC2185B).withOpacity(0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                _getMoodEmoji(mood),
                style: const TextStyle(fontSize: 28),
              ),
              const Spacer(),
              Icon(
                Icons.sentiment_satisfied_alt,
                color: const Color(0xFFC2185B).withOpacity(0.3),
                size: 16,
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            "Mood",
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF6B7280),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            mood,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
        ],
      ),
    );
  }

  // Energy Status Item
  Widget _buildEnergyStatusItem(String energy) {
    final level = _getEnergyLevel(energy);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFFFB300).withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.bolt_rounded,
                color: Color(0xFFFFB300),
                size: 24,
              ),
              const Spacer(),
              Text(
                "${(level * 100).toInt()}%",
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFFFFB300),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            "Energy",
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF6B7280),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          // Progress bar
          Container(
            height: 8,
            decoration: BoxDecoration(
              color: const Color(0xFFFFB300).withOpacity(0.2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: level,
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFB300), Color(0xFFFFD54F)],
                  ),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            energy,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F2937),
            ),
          ),
        ],
      ),
    );
  }

  // Pain Status Item
  Widget _buildPainStatusItem(String pain) {
    final painLevel = _getPainLevel(pain);
    final isHighPain = painLevel >= 5;
    final color =
        isHighPain ? const Color(0xFFEF5350) : const Color(0xFF66BB6A);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.healing_rounded,
                color: color,
                size: 24,
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  "$painLevel/10",
                  style: TextStyle(
                    fontSize: 13,
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            "Pain Level",
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF6B7280),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            pain,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
        ],
      ),
    );
  }

  // Sleep Status Item
  Widget _buildSleepStatusItem(String sleep) {
    final stars = _getSleepStars(sleep);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE8EAF6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF5C6BC0).withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.bedtime_rounded,
                color: Color(0xFF5C6BC0),
                size: 24,
              ),
              const Spacer(),
              Row(
                children: List.generate(5, (index) {
                  return Icon(
                    index < stars
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    color: const Color(0xFF5C6BC0),
                    size: 14,
                  );
                }),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            "Sleep",
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF6B7280),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            sleep,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== WEEKLY INSIGHT CARD ====================
  Widget _buildWeeklyInsightCard() {
    // Calculate weekly insight based on logs
    String insightText = "Your health journey is looking great! 🌸";
    String insightSubtext = "Keep up the wonderful self-care";

    if (_logs.length >= 3) {
      // Simple mood analysis
      final recentMoods =
          _logs.take(7).map((l) => l.mood.toLowerCase()).toList();
      final positiveCount = recentMoods
          .where((m) =>
              m.contains('happy') ||
              m.contains('calm') ||
              m.contains('peaceful') ||
              m.contains('loved'))
          .length;

      if (positiveCount > recentMoods.length / 2) {
        insightText = "Your mood has been positive this week! 🌸";
        insightSubtext = "You're doing amazing, mama!";
      } else {
        insightText = "Remember to take time for yourself 💜";
        insightSubtext = "Self-care is not selfish";
      }
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFFC2185B).withOpacity(0.9),
            const Color(0xFFE91E63).withOpacity(0.85),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFC2185B).withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.insights_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      "Weekly Insight",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  insightText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  insightSubtext,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: const Text(
              "💝",
              style: TextStyle(fontSize: 32),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== HISTORY SECTION ====================
  Widget _buildHistorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              "Health History",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F2937),
              ),
            ),
            const Spacer(),
            Text(
              "${_logs.length} entries",
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _logs.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) =>
              _buildHistoryCard(_logs[index], index),
        ),
      ],
    );
  }

  Widget _buildHistoryCard(HealthLog log, int index) {
    final isExpanded = _expandedIndex == index;
    final painLevel = _getPainLevel(log.pain);
    final isHighPain = painLevel >= 5;

    return GestureDetector(
      onTap: () {
        setState(() {
          _expandedIndex = isExpanded ? null : index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: isExpanded
              ? Border.all(
                  color: const Color(0xFFC2185B).withOpacity(0.3), width: 1.5)
              : null,
        ),
        child: Column(
          children: [
            // Main row (always visible)
            Row(
              children: [
                // Date container
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF5F8),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _getShortDate(log.date),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFC2185B),
                        ),
                      ),
                      Text(
                        _getMonth(log.date),
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                // Mood emoji and date label
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _formatDate(log.date),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            _getMoodEmoji(log.mood),
                            style: const TextStyle(fontSize: 16),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            log.mood,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Pain badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: isHighPain
                        ? const Color(0xFFEF5350).withOpacity(0.1)
                        : const Color(0xFF66BB6A).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    "Pain: $painLevel",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isHighPain
                          ? const Color(0xFFEF5350)
                          : const Color(0xFF66BB6A),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Expand indicator
                AnimatedRotation(
                  turns: isExpanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 300),
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: Colors.grey[400],
                    size: 24,
                  ),
                ),
              ],
            ),

            // Expanded content
            AnimatedCrossFade(
              firstChild: const SizedBox.shrink(),
              secondChild: _buildExpandedContent(log),
              crossFadeState: isExpanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 300),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpandedContent(HealthLog log) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        children: [
          const Divider(height: 1),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildMiniInfo(
                  icon: Icons.bolt_rounded,
                  label: "Energy",
                  value: log.energy,
                  color: const Color(0xFFFFB300),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMiniInfo(
                  icon: Icons.bedtime_rounded,
                  label: "Sleep",
                  value: log.sleep,
                  color: const Color(0xFF5C6BC0),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniInfo({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[600],
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1F2937),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Helper methods for date formatting
  String _getShortDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return date.day.toString();
    } catch (e) {
      return "•";
    }
  }

  String _getMonth(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('MMM').format(date);
    } catch (e) {
      return "";
    }
  }

  // ==================== ADD HEALTH LOG MODAL ====================
  void _showAddHealthLogModal() {
    String selectedMood = 'Calm';
    String selectedEnergy = 'Medium';
    String selectedPain = 'None';
    String selectedSleep = '7 hrs';

    final moods = [
      'Happy',
      'Calm',
      'Peaceful',
      'Neutral',
      'Tired',
      'Sad',
      'Anxious',
      'Stressed'
    ];
    final energyLevels = ['Very Low', 'Low', 'Medium', 'High', 'Very High'];
    final painLevels = ['None', 'Mild', 'Moderate', 'Severe', 'Extreme'];
    final sleepOptions = [
      '2 hrs',
      '3 hrs',
      '4 hrs',
      '5 hrs',
      '6 hrs',
      '7 hrs',
      '8 hrs',
      '9+ hrs'
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        "Log Today's Health",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                      color: Colors.grey[400],
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Mood Selection
                      _buildSelectorSection(
                        title: "How are you feeling?",
                        icon: Icons.sentiment_satisfied_alt_rounded,
                        color: const Color(0xFFC2185B),
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: moods.map((mood) {
                            final isSelected = selectedMood == mood;
                            return GestureDetector(
                              onTap: () =>
                                  setModalState(() => selectedMood = mood),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 10),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(0xFFC2185B)
                                      : const Color(0xFFFFF5F8),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: isSelected
                                        ? const Color(0xFFC2185B)
                                        : const Color(0xFFC2185B)
                                            .withOpacity(0.2),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      _getMoodEmoji(mood),
                                      style: const TextStyle(fontSize: 16),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      mood,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: isSelected
                                            ? Colors.white
                                            : const Color(0xFF1F2937),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Energy Selection
                      _buildSelectorSection(
                        title: "Energy Level",
                        icon: Icons.bolt_rounded,
                        color: const Color(0xFFFFB300),
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: energyLevels.map((energy) {
                            final isSelected = selectedEnergy == energy;
                            return GestureDetector(
                              onTap: () =>
                                  setModalState(() => selectedEnergy = energy),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 10),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(0xFFFFB300)
                                      : const Color(0xFFFFF8E1),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: isSelected
                                        ? const Color(0xFFFFB300)
                                        : const Color(0xFFFFB300)
                                            .withOpacity(0.3),
                                  ),
                                ),
                                child: Text(
                                  energy,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: isSelected
                                        ? Colors.white
                                        : const Color(0xFF1F2937),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Pain Selection
                      _buildSelectorSection(
                        title: "Pain Level",
                        icon: Icons.healing_rounded,
                        color: const Color(0xFFEF5350),
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: painLevels.map((pain) {
                            final isSelected = selectedPain == pain;
                            final isHighPain =
                                pain == 'Severe' || pain == 'Extreme';
                            return GestureDetector(
                              onTap: () =>
                                  setModalState(() => selectedPain = pain),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 10),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? (isHighPain
                                          ? const Color(0xFFEF5350)
                                          : const Color(0xFF66BB6A))
                                      : (isHighPain
                                          ? const Color(0xFFFFEBEE)
                                          : const Color(0xFFE8F5E9)),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: isSelected
                                        ? (isHighPain
                                            ? const Color(0xFFEF5350)
                                            : const Color(0xFF66BB6A))
                                        : (isHighPain
                                                ? const Color(0xFFEF5350)
                                                : const Color(0xFF66BB6A))
                                            .withOpacity(0.3),
                                  ),
                                ),
                                child: Text(
                                  pain,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: isSelected
                                        ? Colors.white
                                        : const Color(0xFF1F2937),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Sleep Selection
                      _buildSelectorSection(
                        title: "Hours of Sleep",
                        icon: Icons.bedtime_rounded,
                        color: const Color(0xFF5C6BC0),
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: sleepOptions.map((sleep) {
                            final isSelected = selectedSleep == sleep;
                            return GestureDetector(
                              onTap: () =>
                                  setModalState(() => selectedSleep = sleep),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 10),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(0xFF5C6BC0)
                                      : const Color(0xFFE8EAF6),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: isSelected
                                        ? const Color(0xFF5C6BC0)
                                        : const Color(0xFF5C6BC0)
                                            .withOpacity(0.3),
                                  ),
                                ),
                                child: Text(
                                  sleep,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: isSelected
                                        ? Colors.white
                                        : const Color(0xFF1F2937),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),

              // Save Button
              Container(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: () async {
                      Navigator.pop(context);
                      await _saveHealthLog(
                        mood: selectedMood,
                        energy: selectedEnergy,
                        pain: selectedPain,
                        sleep: selectedSleep,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFC2185B),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 4,
                    ),
                    child: const Text(
                      "Save Health Log",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectorSection({
    required String title,
    required IconData icon,
    required Color color,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1F2937),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        child,
      ],
    );
  }

  Future<void> _saveHealthLog({
    required String mood,
    required String energy,
    required String pain,
    required String sleep,
  }) async {
    try {
      final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
      final result = await _healthService.logHealthData(
        date: today,
        mood: mood,
        energy: energy,
        pain: pain,
        sleep: sleep,
      );

      if (result['success'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.white),
                  SizedBox(width: 12),
                  Text("Health log saved successfully!"),
                ],
              ),
              backgroundColor: Color(0xFF66BB6A),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
          );
          _loadData();
        }
      } else {
        throw Exception(result['message'] ?? 'Failed to save');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(child: Text("Error: $e")),
              ],
            ),
            backgroundColor: const Color(0xFFEF5350),
            behavior: SnackBarBehavior.floating,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
          ),
        );
      }
    }
  }
}
