import 'package:flutter/material.dart';
import '../utils/mother_theme.dart';

class MotherAppointmentsScreen extends StatefulWidget {
  final bool showBackButton;
  const MotherAppointmentsScreen({super.key, this.showBackButton = true});

  @override
  _MotherAppointmentsScreenState createState() => _MotherAppointmentsScreenState();
}

class _MotherAppointmentsScreenState extends State<MotherAppointmentsScreen> {
  // Sample data
  final List<Map<String, dynamic>> _appointments = [
    {
      'title': 'Postpartum Checkup',
      'doctor': 'Dr. Sarah Johnson',
      'date': 'Oct 15, 2025',
      'time': '10:00 AM',
      'location': 'City Hospital, Wing B',
      'completed': false,
    },
    {
      'title': 'Routine Ultrasound',
      'doctor': 'Dr. Michael Chen',
      'date': 'Sep 20, 2025',
      'time': '02:30 PM',
      'location': 'Advanced Radiology Center',
      'completed': true,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MotherTheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('Checkup Records', style: MotherTheme.titleStyle),
        centerTitle: true,
        leading: widget.showBackButton ? IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: MotherTheme.textPrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ) : null,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Text("Upcoming Visits", style: MotherTheme.subtitleStyle),
            const SizedBox(height: 16),
            ..._appointments
                .where((a) => !a['completed'])
                .map((a) => _buildCheckupCard(a))
                .toList(),
            
            const SizedBox(height: 32),
            
            const Text("Past Records", style: MotherTheme.subtitleStyle),
            const SizedBox(height: 16),
            ..._appointments
                .where((a) => a['completed'])
                .map((a) => _buildCheckupCard(a))
                .toList(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        backgroundColor: MotherTheme.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("Add Record", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildCheckupCard(Map<String, dynamic> appointment) {
    bool isCompleted = appointment['completed'];
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: MotherTheme.cardDecoration,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: isCompleted ? Colors.green.shade200 : MotherTheme.primary,
                width: 6,
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(appointment['title'], style: MotherTheme.subtitleStyle),
                    if (isCompleted)
                      const Icon(Icons.check_circle, color: Colors.green, size: 20),
                  ],
                ),
                const SizedBox(height: 8),
                Text(appointment['doctor'], style: MotherTheme.bodyStyle.copyWith(fontWeight: FontWeight.w500)),
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined, size: 16, color: MotherTheme.textSecondary),
                    const SizedBox(width: 8),
                    Text(appointment['date'], style: MotherTheme.labelStyle),
                    const SizedBox(width: 16),
                    const Icon(Icons.access_time_rounded, size: 16, color: MotherTheme.textSecondary),
                    const SizedBox(width: 8),
                    Text(appointment['time'], style: MotherTheme.labelStyle),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 16, color: MotherTheme.textSecondary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        appointment['location'],
                        style: MotherTheme.labelStyle,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
