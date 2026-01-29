import 'package:flutter/material.dart';
import 'mother_onboarding_preferences.dart';
import '../../models/mother_onboarding_data.dart';

class MotherOnboardingMentalHealth extends StatefulWidget {
  final MotherOnboardingData onboardingData;

  const MotherOnboardingMentalHealth({
    super.key,
    required this.onboardingData,
  });

  @override
  State<MotherOnboardingMentalHealth> createState() => _MotherOnboardingMentalHealthState();
}

class _MotherOnboardingMentalHealthState extends State<MotherOnboardingMentalHealth> {
  String? _selectedStatus;

  final List<Map<String, String>> _options = [
    {'value': 'yes_helped', 'label': 'YES, and I\'ve sought help'},
    {'value': 'yes_not_helped', 'label': 'YES, but I haven\'t sought help'},
    {'value': 'maybe', 'label': 'MAYBE, I\'m not sure'},
    {'value': 'no', 'label': 'NO, I haven\'t experienced these symptoms'},
  ];

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.onboardingData.mentalHealthStatus.isNotEmpty
        ? widget.onboardingData.mentalHealthStatus
        : null;
  }

  void _continue() {
    if (_selectedStatus == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an option'),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
      return;
    }
    
    widget.onboardingData.mentalHealthStatus = _selectedStatus!;
    widget.onboardingData.currentStep = 9;
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MotherOnboardingPreferences(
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
                  value: 9 / 12,
                  backgroundColor: const Color(0xFFE0E0E0),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFFC2185B),
                  ),
                ),
              ),
            ),
            
            Expanded(
              child: Padding(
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
                    
                    // Question
                    const Text(
                      'Have you experienced any symptoms of postpartum depression (PPD) or anxiety?',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1F2937),
                        letterSpacing: -0.5,
                        height: 1.2,
                      ),
                    ),
                    
                    const SizedBox(height: 40),
                    
                    // Options
                    Expanded(
                      child: ListView.builder(
                        itemCount: _options.length,
                        itemBuilder: (context, index) {
                          final option = _options[index];
                          final isSelected = _selectedStatus == option['value'];
                          
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: InkWell(
                              onTap: () {
                                setState(() {
                                  _selectedStatus = option['value'];
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.all(20),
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
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: isSelected
                                              ? const Color(0xFFC2185B)
                                              : const Color(0xFFE0E0E0),
                                          width: 2,
                                        ),
                                        color: isSelected
                                            ? const Color(0xFFC2185B)
                                            : Colors.transparent,
                                      ),
                                      child: isSelected
                                          ? const Icon(
                                              Icons.circle,
                                              size: 12,
                                              color: Colors.white,
                                            )
                                          : null,
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Text(
                                        option['label']!,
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
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    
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
