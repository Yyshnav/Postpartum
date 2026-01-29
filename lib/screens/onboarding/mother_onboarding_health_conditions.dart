import 'package:flutter/material.dart';
import 'mother_onboarding_medications.dart';
import '../../models/mother_onboarding_data.dart';

class MotherOnboardingHealthConditions extends StatefulWidget {
  final MotherOnboardingData onboardingData;

  const MotherOnboardingHealthConditions({
    super.key,
    required this.onboardingData,
  });

  @override
  State<MotherOnboardingHealthConditions> createState() => _MotherOnboardingHealthConditionsState();
}

class _MotherOnboardingHealthConditionsState extends State<MotherOnboardingHealthConditions> {
  final List<String> _selectedConditions = [];
  final TextEditingController _allergiesController = TextEditingController();
  final List<String> _selectedPainAreas = [];
  bool _troubleSleeping = false;
  bool _babyWakesFrequently = false;
  String _physicalActivityClearance = '';

  final List<String> _conditions = [
    'None',
    'Diabetes',
    'High blood pressure',
    'Thyroid issues',
    'Asthma',
    'Heart condition',
  ];
  
  final List<String> _painAreas = [
    'Back',
    'Abdomen',
    'Stitches',
    'Breasts',
    'Headache',
  ];

  @override
  void initState() {
    super.initState();
    _selectedConditions.addAll(widget.onboardingData.healthConditions);
    _allergiesController.text = widget.onboardingData.allergies;
    _selectedPainAreas.addAll(widget.onboardingData.painAreas);
    _troubleSleeping = widget.onboardingData.troubleSleeping;
    _babyWakesFrequently = widget.onboardingData.babyWakesFrequently;
    _physicalActivityClearance = widget.onboardingData.physicalActivityClearance;
  }

  @override
  void dispose() {
    _allergiesController.dispose();
    super.dispose();
  }

  void _toggleCondition(String condition) {
    setState(() {
      if (condition == 'None') {
        if (_selectedConditions.contains('None')) {
          _selectedConditions.remove('None');
        } else {
          _selectedConditions.clear();
          _selectedConditions.add('None');
        }
      } else {
        _selectedConditions.remove('None');
        if (_selectedConditions.contains(condition)) {
          _selectedConditions.remove(condition);
        } else {
          _selectedConditions.add(condition);
        }
      }
    });
  }

  void _continue() {
    widget.onboardingData.healthConditions = List.from(_selectedConditions);
    widget.onboardingData.allergies = _allergiesController.text.trim();
    widget.onboardingData.painAreas = List.from(_selectedPainAreas);
    widget.onboardingData.troubleSleeping = _troubleSleeping;
    widget.onboardingData.babyWakesFrequently = _babyWakesFrequently;
    widget.onboardingData.physicalActivityClearance = _physicalActivityClearance;
    widget.onboardingData.currentStep = 7;
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MotherOnboardingMedications(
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
                  value: 7 / 12,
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
                    
                    // Question
                    const Text(
                      'Do you have any health conditions or allergies?',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1F2937),
                        letterSpacing: -0.5,
                      ),
                    ),
                    
                    const SizedBox(height: 40),
                    
                    // Health Conditions
                    const Text(
                      'Health Conditions',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF6B7280),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: _conditions.map((condition) {
                        final isSelected = _selectedConditions.contains(condition);
                        return InkWell(
                          onTap: () => _toggleCondition(condition),
                          borderRadius: BorderRadius.circular(24),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFFC2185B).withOpacity(0.1)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFFC2185B)
                                    : const Color(0xFFE0E0E0),
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Text(
                              condition,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                color: isSelected
                                    ? const Color(0xFFC2185B)
                                    : const Color(0xFF1F2937),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Allergies
                    const Text(
                      'Allergies',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF6B7280),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _allergiesController,
                      maxLines: 3,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFF1F2937),
                      ),
                      decoration: const InputDecoration(
                        hintText: 'List any allergies (food, medication, etc.)',
                        hintStyle: TextStyle(
                          color: Color(0xFFBDBDBD),
                          fontSize: 16,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Color(0xFFE0E0E0),
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Color(0xFFC2185B),
                            width: 2,
                          ),
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                        ),
                        contentPadding: EdgeInsets.all(16),
                      ),
                    ),
                    
                    const SizedBox(height: 40),
                    
                    // Pain Areas to Monitor
                    const Text(
                      'Pain Areas to Monitor',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF6B7280),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: _painAreas.map((area) {
                        final isSelected = _selectedPainAreas.contains(area);
                        return InkWell(
                          onTap: () {
                            setState(() {
                              if (isSelected) {
                                _selectedPainAreas.remove(area);
                              } else {
                                _selectedPainAreas.add(area);
                              }
                            });
                          },
                          borderRadius: BorderRadius.circular(24),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFFC2185B).withOpacity(0.1)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFFC2185B)
                                    : const Color(0xFFE0E0E0),
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Text(
                              area,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                color: isSelected
                                    ? const Color(0xFFC2185B)
                                    : const Color(0xFF1F2937),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Sleep Challenges
                    const Text(
                      'Sleep Challenges',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF6B7280),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    CheckboxListTile(
                      value: _troubleSleeping,
                      onChanged: (value) {
                        setState(() {
                          _troubleSleeping = value ?? false;
                        });
                      },
                      title: const Text('I have trouble sleeping'),
                      activeColor: const Color(0xFFC2185B),
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                    
                    CheckboxListTile(
                      value: _babyWakesFrequently,
                      onChanged: (value) {
                        setState(() {
                          _babyWakesFrequently = value ?? false;
                        });
                      },
                      title: const Text('Baby wakes frequently'),
                      activeColor: const Color(0xFFC2185B),
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Physical Activity Clearance
                    const Text(
                      'Physical Activity Clearance',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF6B7280),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: ['Yes', 'No', 'Upcoming'].map((status) {
                        final isSelected = _physicalActivityClearance == status;
                        return InkWell(
                          onTap: () {
                            setState(() {
                              _physicalActivityClearance = status;
                            });
                          },
                          borderRadius: BorderRadius.circular(24),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFFC2185B).withOpacity(0.1)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFFC2185B)
                                    : const Color(0xFFE0E0E0),
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Text(
                              status,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                color: isSelected
                                    ? const Color(0xFFC2185B)
                                    : const Color(0xFF1F2937),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    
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
