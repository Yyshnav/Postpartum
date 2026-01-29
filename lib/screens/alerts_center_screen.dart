import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  final List<Map<String, dynamic>> alerts = [
    {
      "title": "SOS Triggered!",
      "message": "Mother requested urgent help.",
      "time": "2 minutes ago",
      "type": "critical",
      "icon": Icons.sos,
    },
    {
      "title": "Missed Health Task",
      "message": "Mother missed 'Take Medicine' reminder.",
      "time": "10 minutes ago",
      "type": "warning",
      "icon": Icons.health_and_safety,
    },
    {
      "title": "Family Task Delayed",
      "message": "John has not completed 'Wash Bottles'.",
      "time": "28 minutes ago",
      "type": "warning",
      "icon": Icons.warning,
    },
    {
      "title": "Upcoming Appointment",
      "message": "Postpartum check-up tomorrow at 10:30 AM.",
      "time": "1 hour ago",
      "type": "info",
      "icon": Icons.calendar_month,
    },
    {
      "title": "Mother Responded",
      "message": "Mother confirmed hydration reminder.",
      "time": "Yesterday",
      "type": "routine",
      "icon": Icons.check_circle,
    },
  ];

  Color _priorityColor(String type) {
    switch (type) {
      case "critical":
        return Colors.redAccent;
      case "warning":
        return Colors.orangeAccent;
      case "info":
        return AppColors.primary;
      default:
        return Colors.green;
    }
  }

  IconData _priorityIcon(String type) {
    switch (type) {
      case "critical":
        return Icons.error;
      case "warning":
        return Icons.warning_amber_rounded;
      case "info":
        return Icons.info_outline;
      default:
        return Icons.check_circle_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: const Text(
          "Alerts Center",
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.buttonBlack,
        onPressed: () {
          setState(() => alerts.clear());
        },
        child: const Icon(Icons.delete_sweep, color: Colors.white),
      ),

      body: alerts.isEmpty
          ? _emptyState()
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: alerts.length,
        itemBuilder: (ctx, i) {
          final alert = alerts[i];
          return Dismissible(
            key: UniqueKey(),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.8),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            onDismissed: (_) => setState(() => alerts.removeAt(i)),
            child: _alertCard(alert),
          );
        },
      ),
    );
  }

  Widget _alertCard(Map<String, dynamic> alert) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 5,
            offset: Offset(0, 3),
          )
        ],
      ),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: 16),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: _priorityColor(alert["type"]).withOpacity(.18),
          child: Icon(
            _priorityIcon(alert["type"]),
            color: _priorityColor(alert["type"]),
            size: 28,
          ),
        ),
        title: Text(
          alert["title"],
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        subtitle: Text(
          alert["time"],
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        children: [
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                alert["icon"],
                size: 24,
                color: AppColors.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  alert["message"],
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // No alerts view
  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.notifications_off, size: 80, color: AppColors.textSecondary),
          SizedBox(height: 20),
          Text(
            "No Alerts",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 8),
          Text(
            "You're all caught up!",
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
