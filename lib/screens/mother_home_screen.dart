import 'package:flutter/material.dart';
import 'dart:async';
import 'mother_profile_screen.dart';
import '../widgets/today_tasks_card.dart';
import '../widgets/appointments_card.dart';
import '../widgets/medication_card.dart';
import '../widgets/physical_check_bottom_sheet.dart';
import '../widgets/mental_check_bottom_sheet.dart';
import '../utils/mother_theme.dart';
import '../services/alert_service.dart';
import '../models/alert_model.dart' as alert_model;
import 'package:url_launcher/url_launcher.dart';
import '../models/family_group.dart';
import '../services/group_service.dart';

class MotherHomeScreen extends StatefulWidget {
  final VoidCallback? onNavigateToTasks;
  const MotherHomeScreen({super.key, this.onNavigateToTasks});

  @override
  State<MotherHomeScreen> createState() => _MotherHomeScreenState();
}

class _MotherHomeScreenState extends State<MotherHomeScreen> {
  String _currentTime = '';
  String _currentDate = '';
  Timer? _timer;

  final AlertService _alertService = AlertService();
  final GroupService _groupService = GroupService();
  FamilyGroup? _familyGroup;

  bool _showQuote = true;
  final String _quote =
      "Rest is not idleness, and to lie sometimes on the grass under trees on a summer's day, listening to the murmur of the water, or watching the clouds float across the sky, is by no means a waste of time.";

  List<alert_model.Alert> _alerts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _updateDateTime();
    print('🏠 [MotherHomeScreen] Initializing...');
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateDateTime();
    });
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    print('🏠 [MotherHomeScreen] Loading dashboard data...');
    setState(() => _isLoading = true);

    await Future.wait([
      _loadAlertsFromService(),
      _loadGroupData(),
    ]);

    if (mounted) {
      print('🏠 [MotherHomeScreen] Loading complete');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadAlertsFromService() async {
    print('🏠 [MotherHomeScreen] Fetching alerts...');
    final alertResult = await _alertService.getAlerts();
    if (mounted && alertResult['success'] == true) {
      print(
          '🏠 [MotherHomeScreen] Alerts loaded: ${(alertResult['alerts'] as List).length}');
      setState(() {
        _alerts = alertResult['alerts'] as List<alert_model.Alert>;
      });
    } else {
      print(
          '🏠 [MotherHomeScreen] Failed to load alerts: ${alertResult['message']}');
    }
  }

  Future<void> _loadGroupData() async {
    final groupResult = await _groupService.getMyGroup();
    if (mounted && groupResult['success'] == true) {
      final group = groupResult['group'] as FamilyGroup;
      print('🏠 [MotherHomeScreen] Group loaded: ${group.groupName}');
      print(
          '🏠 [MotherHomeScreen] Emergency Contacts: ${group.emergencyContacts?.toJson()}');
      setState(() {
        _familyGroup = group;
      });
    }
  }

  Future<void> _launchCaller(String phoneNumber) async {
    if (phoneNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No phone number provided")),
      );
      return;
    }
    final Uri url = Uri.parse('tel:$phoneNumber');
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Could not launch dialer")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error launching dialer: $e")),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _updateDateTime() {
    final now = DateTime.now();
    setState(() {
      _currentTime =
          "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";
      final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      final months = [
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
      _currentDate =
          "${days[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}";
    });
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  bool _physicalCheckCompleted = false;
  bool _mentalCheckCompleted = false;

  void _showPhysicalCheck() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => PhysicalCheckBottomSheet(
        onComplete: () => setState(() => _physicalCheckCompleted = true),
      ),
    );
  }

  void _showMentalCheck() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => MentalCheckBottomSheet(
        onComplete: () => setState(() => _mentalCheckCompleted = true),
      ),
    );
  }

  void _showSOSOptions() {
    final contacts = _familyGroup?.emergencyContacts;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Help & Support",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            _buildSOSListTile(
              Icons.favorite,
              "Call Partner ${contacts?.partner.name.isNotEmpty == true ? '(${contacts?.partner.name})' : ''}",
              Colors.red[400]!,
              () => _launchCaller(contacts?.partner.phone ?? ''),
            ),
            _buildSOSListTile(
              Icons.local_hospital,
              "Call Doctor ${contacts?.doctor.name.isNotEmpty == true ? '(${contacts?.doctor.name})' : ''}",
              Colors.blue[400]!,
              () => _launchCaller(contacts?.doctor.phone ?? ''),
            ),
            _buildSOSListTile(
              Icons.phone_android,
              "Emergency Contact ${contacts?.emergency.name.isNotEmpty == true ? '(${contacts?.emergency.name})' : ''}",
              Colors.orange[400]!,
              () => _launchCaller(contacts?.emergency.phone ?? ''),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSOSListTile(
      IconData icon, String title, Color color, VoidCallback onTap) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, color: color),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MotherTheme.surface,
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: MotherTheme.primary))
            : RefreshIndicator(
                onRefresh: _loadDashboardData,
                color: MotherTheme.primary,
                child: CustomScrollView(
                  slivers: [
                    // 0. SCROLLABLE APP BAR
                    SliverToBoxAdapter(
                      child: Container(
                        height: 60,
                        decoration: const BoxDecoration(
                          color: MotherTheme.primary,
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(30),
                            bottomRight: Radius.circular(30),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Mother Care',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) =>
                                            const MotherProfileScreen()),
                                  );
                                },
                                child: CircleAvatar(
                                  backgroundColor:
                                      Colors.white.withOpacity(0.2),
                                  child: const Icon(Icons.person,
                                      color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // 1. GREETING SECTION
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${_getGreeting()}, Sarah",
                              style:
                                  MotherTheme.titleStyle.copyWith(fontSize: 28),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "You're healing, one day at a time • $_currentTime",
                              style: MotherTheme.bodyStyle,
                            ),
                          ],
                        ),
                      ),
                    ),

                    // 2. PERSONALIZED QUOTE CARD
                    if (_showQuote)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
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
                                    _quote,
                                    style: MotherTheme.bodyStyle.copyWith(
                                      color: MotherTheme.primary,
                                      fontWeight: FontWeight.w600,
                                      fontStyle: FontStyle.italic,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.close,
                                      size: 18, color: MotherTheme.primary),
                                  onPressed: () =>
                                      setState(() => _showQuote = false),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                    // 3. ALERTS SECTION
                    if (_alerts.isNotEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
                          child: Column(
                            children: _alerts
                                .map((alert) => Container(
                                      margin: const EdgeInsets.only(bottom: 8),
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: MotherTheme.primary,
                                        borderRadius: BorderRadius.circular(16),
                                        boxShadow: [
                                          BoxShadow(
                                            color: MotherTheme.primary
                                                .withOpacity(0.3),
                                            blurRadius: 10,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(
                                              Icons.error_outline_rounded,
                                              color: Colors.white,
                                              size: 24),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Text(
                                              alert.message,
                                              style: MotherTheme.subtitleStyle
                                                  .copyWith(
                                                      color: Colors.white,
                                                      fontSize: 14),
                                            ),
                                          ),
                                          const Icon(
                                              Icons.chevron_right_rounded,
                                              color: Colors.white70),
                                        ],
                                      ),
                                    ))
                                .toList(),
                          ),
                        ),
                      ),

                    // CONTENT PADDING
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      sliver: SliverList(
                        delegate: SliverChildListDelegate([
                          const SizedBox(height: 16),

                          // 4. TODAY'S TASKS CARD
                          const TodayTasksCard(),
                          const SizedBox(height: 24),

                          // 5. MEDICATIONS (TODAY)
                          const MedicationCard(),
                          const SizedBox(height: 24),

                          // 6. APPOINTMENTS (UPCOMING)
                          const AppointmentsCard(),
                          const SizedBox(height: 32),

                          // 7. PRIMARY ACTIONS (HERO BUTTONS)
                          const Text(
                            "Primary Actions",
                            style: MotherTheme.subtitleStyle,
                          ),
                          const SizedBox(height: 16),

                          Row(
                            children: [
                              Expanded(
                                child: _buildHeroButton(
                                  "Physical Check",
                                  Icons.healing_outlined,
                                  const Color(0xFFEF5350),
                                  _showPhysicalCheck,
                                  isCompleted: _physicalCheckCompleted,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildHeroButton(
                                  "Mental Check",
                                  Icons.psychology_outlined,
                                  MotherTheme.primary,
                                  _showMentalCheck,
                                  isCompleted: _mentalCheckCompleted,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 32),

                          // 8. SOS BUTTON (Non-Sticky)
                          ElevatedButton.icon(
                            onPressed: _showSOSOptions,
                            icon:
                                const Icon(Icons.emergency_outlined, size: 20),
                            label: const Text("SOS - Call for Support",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  const Color(0xFFEF4444).withOpacity(0.1),
                              foregroundColor: const Color(0xFFEF4444),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                                side: BorderSide(
                                    color: const Color(0xFFEF4444)
                                        .withOpacity(0.2)),
                              ),
                              elevation: 0,
                            ),
                          ),

                          const SizedBox(height: 48), // Bottom padding
                        ]),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildHeroButton(
      String label, IconData icon, Color color, VoidCallback onTap,
      {bool isCompleted = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          color: isCompleted
              ? Colors.green.withOpacity(0.1)
              : color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isCompleted ? Colors.green : color.withOpacity(0.2),
            width: isCompleted ? 2 : 1,
          ),
          boxShadow: MotherTheme.softShadow,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isCompleted ? Icons.check_circle_rounded : icon,
              color: isCompleted ? Colors.green : color,
              size: 32,
            ),
            const SizedBox(height: 12),
            Text(
              isCompleted ? "Completed" : label,
              style: TextStyle(
                color: isCompleted ? Colors.green : color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
