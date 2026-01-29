import 'package:flutter/material.dart';
import '../utils/mother_theme.dart';

class MotherProfileScreen extends StatefulWidget {
  const MotherProfileScreen({super.key});

  @override
  State<MotherProfileScreen> createState() => _MotherProfileScreenState();
}

class _MotherProfileScreenState extends State<MotherProfileScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MotherTheme.surface,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Minimal Header with Avatar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: MotherTheme.primaryLight,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 4),
                        boxShadow: MotherTheme.softShadow,
                      ),
                      child: const Center(
                        child: Text(
                          "SJ",
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: MotherTheme.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text("Sarah Johnson", style: MotherTheme.titleStyle.copyWith(fontSize: 24)),
                    const SizedBox(height: 4),
                    Text("24 Weeks Pregnant • 2nd Trimester", style: MotherTheme.bodyStyle),
                  ],
                ),
              ),
            ),

            // Emergency Contact Card (Highlighted)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2), // Very soft red
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.red.withOpacity(0.1)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.emergency_outlined, color: Colors.red, size: 24),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Emergency Contact", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                            Text("John (Partner) • +1 (555) 000-0000", style: TextStyle(fontSize: 13, color: Colors.redAccent)),
                          ],
                        ),
                      ),
                      const Icon(Icons.phone_in_talk, color: Colors.red),
                    ],
                  ),
                ),
              ),
            ),

            // Profile Sections
            SliverPadding(
              padding: const EdgeInsets.all(24),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  const Text("Personal Info", style: MotherTheme.subtitleStyle),
                  const SizedBox(height: 16),
                  _buildProfileItem("Email", "sarah.johnson@email.com", Icons.email_outlined),
                  _buildProfileItem("Phone", "+1 (555) 123-4567", Icons.phone_outlined),
                  _buildProfileItem("Due Date", "March 15, 2025", Icons.calendar_today_outlined),
                  
                  const SizedBox(height: 32),
                  
                  const Text("Health Profile", style: MotherTheme.subtitleStyle),
                  const SizedBox(height: 16),
                  _buildProfileItem("Blood Type", "O+", Icons.bloodtype_outlined),
                  _buildProfileItem("Delivery Type", "C-Section (Planned)", Icons.medical_services_outlined),
                  _buildProfileItem("History", "First Pregnancy", Icons.history_edu_outlined),

                  const SizedBox(height: 32),
                  
                  const Text("Settings", style: MotherTheme.subtitleStyle),
                  const SizedBox(height: 16),
                  _buildProfileItem("Notifications", "Enabled", Icons.notifications_active_outlined),
                  _buildProfileItem("Privacy Policy", "View Document", Icons.privacy_tip_outlined),
                  
                  const SizedBox(height: 20),
                  
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () {},
                      child: const Text("Logout", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 40),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileItem(String label, String value, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: MotherTheme.cardDecoration,
      child: Row(
        children: [
          Icon(icon, color: MotherTheme.textSecondary, size: 22),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: MotherTheme.labelStyle),
                Text(value, style: MotherTheme.subtitleStyle.copyWith(fontSize: 15)),
              ],
            ),
          ),
          const Icon(Icons.edit_outlined, size: 18, color: MotherTheme.textSecondary),
        ],
      ),
    );
  }
}
