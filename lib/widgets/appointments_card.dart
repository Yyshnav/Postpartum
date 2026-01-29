import 'package:flutter/material.dart';
import 'dart:async';
import '../services/appointment_service.dart';
import '../models/appointment.dart' as model;

class AppointmentsCard extends StatefulWidget {
  const AppointmentsCard({super.key});

  @override
  State<AppointmentsCard> createState() => _AppointmentsCardState();
}

class _AppointmentsCardState extends State<AppointmentsCard> {
  final AppointmentService _appointmentService = AppointmentService();
  List<model.Appointment> _appointments = [];
  bool _isLoading = true;
  Timer? _timer;
  String _timeUntilNext = "";

  @override
  void initState() {
    super.initState();
    print('📅 [AppointmentsCard] Initializing...');
    _loadAppointments();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateCountdown();
    });
  }

  Future<void> _loadAppointments() async {
    print('📅 [AppointmentsCard] Loading appointments...');
    setState(() => _isLoading = true);
    final result = await _appointmentService.getAppointments();
    print('📅 [AppointmentsCard] API Result success: ${result['success']}');
    if (mounted && result['success'] == true) {
      final List<dynamic> data = result['appointments'] ?? [];
      setState(() {
        _appointments = List<model.Appointment>.from(data);
        print(
            '📅 [AppointmentsCard] Appointments loaded: ${_appointments.length}');
        _isLoading = false;
      });
      _updateCountdown();
    } else {
      print(
          '📅 [AppointmentsCard] Failed to load appointments: ${result['message']}');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _updateCountdown() {
    if (_appointments.isEmpty) return;

    final nextAppt = _appointments.first;
    DateTime? apptDateTime = nextAppt.appointmentDateTime;

    if (apptDateTime == null) {
      try {
        // Fallback for non-ISO dates
        apptDateTime = DateTime.parse("${nextAppt.date} ${nextAppt.time}");
      } catch (e) {
        return;
      }
    }

    final now = DateTime.now();
    final duration = apptDateTime.difference(now);

    if (mounted) {
      setState(() {
        if (duration.isNegative) {
          _timeUntilNext = "Past";
        } else if (duration.inHours > 24) {
          _timeUntilNext = "${duration.inDays}d ${duration.inHours % 24}h";
        } else if (duration.inHours > 0) {
          _timeUntilNext = "${duration.inHours}h ${duration.inMinutes % 60}m";
        } else {
          _timeUntilNext = "${duration.inMinutes}m ${duration.inSeconds % 60}s";
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SizedBox(
        height: 200,
        child:
            Center(child: CircularProgressIndicator(color: Color(0xFFF59E0B))),
      );
    }

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            const Color(0xFFFEF3C7).withOpacity(0.3),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          width: 2,
          color: Colors.transparent,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF59E0B).withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
            spreadRadius: 0,
          ),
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
          // Header with countdown
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFFF59E0B).withOpacity(0.1),
                  const Color(0xFFFBBF24).withOpacity(0.05),
                ],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFF59E0B), Color(0xFFFBBF24)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFF59E0B).withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.calendar_today,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Next Appointment",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                      if (_appointments.isNotEmpty)
                        Row(
                          children: [
                            const Icon(
                              Icons.schedule,
                              size: 14,
                              color: Color(0xFFF59E0B),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              "in $_timeUntilNext",
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFF59E0B),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          if (_appointments.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24.0),
              child: Center(
                  child: Text('No upcoming appointments',
                      style: TextStyle(color: Color(0xFF6B7280)))),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: _appointments.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final appointment = _appointments[index];
                final isNext = index == 0;
                return _buildAppointmentItem(appointment, isNext, index);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildAppointmentItem(
      model.Appointment appointment, bool isNext, int index) {
    DateTime? dt = appointment.appointmentDateTime;
    if (dt == null) {
      try {
        dt = DateTime.parse("${appointment.date} ${appointment.time}");
      } catch (e) {
        dt = DateTime.now();
      }
    }

    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 300 + (index * 100)),
      curve: Curves.easeOut,
      tween: Tween<double>(begin: 0, end: 1),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isNext ? Colors.white : const Color(0xFFFBFBFB),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isNext
                ? const Color(0xFF3B82F6).withOpacity(0.3)
                : const Color(0xFFE5E7EB),
            width: isNext ? 2 : 1,
          ),
          boxShadow: isNext
              ? [
                  BoxShadow(
                    color: const Color(0xFF3B82F6).withOpacity(0.1),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Row(
          children: [
            // Timeline indicator
            Column(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isNext
                          ? [
                              const Color(0xFF3B82F6),
                              const Color(0xFF3B82F6).withOpacity(0.7),
                            ]
                          : [
                              const Color(0xFFE5E7EB),
                              const Color(0xFFF3F4F6),
                            ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: isNext
                        ? [
                            BoxShadow(
                              color: const Color(0xFF3B82F6).withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : [],
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          dt.day.toString(),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color:
                                isNext ? Colors.white : const Color(0xFF9CA3AF),
                          ),
                        ),
                        Text(
                          _getMonth(dt),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color:
                                isNext ? Colors.white : const Color(0xFF9CA3AF),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16),

            // Appointment details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          appointment.title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                      ),
                      _buildTypeBadge(
                          "Medical"), // Backend model doesn't have type yet
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: const Color(0xFF3B82F6).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            _getInitials(appointment.doctor),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF3B82F6),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              appointment.doctor,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1F2937),
                              ),
                            ),
                            Text(
                              appointment.time,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeBadge(String type) {
    const color = Color(0xFF3B82F6);
    final label = type;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.local_hospital, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  String _getMonth(DateTime date) {
    const months = [
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC'
    ];
    return months[date.month - 1];
  }

  String _getInitials(String name) {
    if (name.isEmpty) return "??";
    final parts = name.trim().split(' ');
    if (parts.length >= 2 && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0]
        .substring(0, parts[0].length >= 2 ? 2 : parts[0].length)
        .toUpperCase();
  }
}
