import 'package:flutter/material.dart';
import 'mother_onboarding_health_conditions.dart';
import '../../models/mother_onboarding_data.dart';

class MotherOnboardingBabyCare extends StatefulWidget {
  final MotherOnboardingData onboardingData;

  const MotherOnboardingBabyCare({
    super.key,
    required this.onboardingData,
  });

  @override
  State<MotherOnboardingBabyCare> createState() => _MotherOnboardingBabyCareState();
}

class _MotherOnboardingBabyCareState extends State<MotherOnboardingBabyCare> {
  String _selectedFeedingMethod = '';
  String _selectedCareResponsibility = '';

  final List<Map<String, dynamic>> _feedingMethods = [
    {'value': 'breastfeeding', 'label': 'Breastfeeding', 'icon': Icons.child_care},
    {'value': 'bottle', 'label': 'Bottle', 'icon': Icons.baby_changing_station},
    {'value': 'mixed', 'label': 'Mixed (Breast + Bottle)', 'icon': Icons.blender},
    {'value': 'formula', 'label': 'Formula', 'icon': Icons.local_drink},
  ];

  final List<Map<String, dynamic>> _careResponsibilities = [
    {'value': 'mother', 'label': 'Mainly Mother', 'icon': Icons.person},
    {'value': 'partner', 'label': 'Mainly Partner', 'icon': Icons.supervisor_account},
    {'value': 'shared', 'label': 'Shared Equally', 'icon': Icons.people},
    {'value': 'family', 'label': 'Family Helps', 'icon': Icons.family_restroom},
  ];

  @override
  void initState() {
    super.initState();
    _selectedFeedingMethod = widget.onboardingData.feedingMethod;
    _selectedCareResponsibility = widget.onboardingData.babyCareResponsibility;
  }

  void _continue() {
    if (_selectedFeedingMethod.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a feeding method'),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
      return;
    }

    if (_selectedCareResponsibility.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select care responsibility'),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
      return;
    }

    widget.onboardingData.feedingMethod = _selectedFeedingMethod;
    widget.onboardingData.babyCareResponsibility = _selectedCareResponsibility;
    widget.onboardingData.currentStep = 6;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MotherOnboardingHealthConditions(
          onboardingData: widget.onboardingData,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F7),
      body: SafeArea(
        child: Column(
          children: [
            // Progress Bar
            Container(
              height: 4,
              margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: 6 / 12,
                  backgroundColor: const Color(0xFFE0E0E0),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFFC2185B),
                  ),
                ),
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // App Icon
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFFC2185B),
                            Color(0xFFE91E63),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.favorite,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),

                    const SizedBox(height: 40),

                    // Question 1
                    const Text(
                      'How are you feeding your baby?',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1F2937),
                        letterSpacing: -0.5,
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Feeding Method Options
                    ...List.generate(_feedingMethods.length, (index) {
                      final method = _feedingMethods[index];
                      final isSelected = _selectedFeedingMethod == method['value'];

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              _selectedFeedingMethod = method['value'];
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFFC2185B)
                                    : const Color(0xFFE0E0E0),
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? const Color(0xFFC2185B).withOpacity(0.1)
                                        : const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    method['icon'],
                                    color: isSelected
                                        ? const Color(0xFFC2185B)
                                        : const Color(0xFF6B7280),
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    method['label'],
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: isSelected
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                      color: isSelected
                                          ? const Color(0xFFC2185B)
                                          : const Color(0xFF1F2937),
                                    ),
                                  ),
                                ),
                                if (isSelected)
                                  const Icon(
                                    Icons.check_circle,
                                    color: Color(0xFFC2185B),
                                    size: 24,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),

                    const SizedBox(height: 48),

                    // Question 2
                    const Text(
                      'Who takes care of the baby?',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1F2937),
                        letterSpacing: -0.5,
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Care Responsibility Options
                    ...List.generate(_careResponsibilities.length, (index) {
                      final responsibility = _careResponsibilities[index];
                      final isSelected = _selectedCareResponsibility == responsibility['value'];

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              _selectedCareResponsibility = responsibility['value'];
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFFC2185B)
                                    : const Color(0xFFE0E0E0),
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? const Color(0xFFC2185B).withOpacity(0.1)
                                        : const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    responsibility['icon'],
                                    color: isSelected
                                        ? const Color(0xFFC2185B)
                                        : const Color(0xFF6B7280),
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    responsibility['label'],
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: isSelected
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                      color: isSelected
                                          ? const Color(0xFFC2185B)
                                          : const Color(0xFF1F2937),
                                    ),
                                  ),
                                ),
                                if (isSelected)
                                  const Icon(
                                    Icons.check_circle,
                                    color: Color(0xFFC2185B),
                                    size: 24,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),

                    const SizedBox(height: 40),

                    // Continue Button
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _continue,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6B7280),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Continue',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
