import 'package:flutter/material.dart';
import '../models/user_role.dart';
import '../utils/app_colors.dart';

class TaskDetailsScreen extends StatelessWidget {
  final UserRole userRole;

  const TaskDetailsScreen({Key? key, this.userRole = UserRole.familyMember}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Task Details'),
        actions: userRole == UserRole.admin
            ? [IconButton(icon: Icon(Icons.edit), onPressed: () {})]
            : null,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Change baby\'s diaper', style: theme.textTheme.headlineSmall),
            SizedBox(height: 10),
            _buildInfoRow(theme, Icons.category, 'Category', 'Baby Care'),
            _buildInfoRow(theme, Icons.person_outline, 'Assigned To', 'Jane'),
            _buildInfoRow(theme, Icons.calendar_today, 'Due Date', 'Today, 3:00 PM'),
            SizedBox(height: 20),
            Text(
              'Description',
              style: theme.textTheme.titleLarge,
            ),
            SizedBox(height: 10),
            Text(
              'This is a detailed description of the task. Please make sure to use the correct type of diapers and dispose of them properly.',
              style: theme.textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildActionButtons(context, userRole),
    );
  }

  Widget _buildInfoRow(ThemeData theme, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textSecondary, size: 20),
          SizedBox(width: 16),
          Text('$label:', style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
          SizedBox(width: 8),
          Text(value, style: theme.textTheme.bodyLarge),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, UserRole role) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: role == UserRole.admin
            ? ElevatedButton.icon(
                icon: Icon(Icons.delete_forever),
                label: Text('Delete Task'),
                onPressed: () { Navigator.pop(context); },
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
              )
            : ElevatedButton.icon(
                icon: Icon(Icons.check),
                label: Text('Mark as Completed'),
                onPressed: () { Navigator.pop(context); },
                // Let this button use the theme's default black color
              ),
      ),
    );
  }
}
