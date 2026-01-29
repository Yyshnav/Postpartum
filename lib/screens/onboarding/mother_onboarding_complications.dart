import 'package:flutter/material.dart';
import 'mother_onboarding_baby_info.dart';
import '../../models/mother_onboarding_data.dart';

class MotherOnboardingComplications extends StatefulWidget {
  final MotherOnboardingData onboardingData;

  const MotherOnboardingComplications({
    super.key,
    required this.onboardingData,
  });

  @override
  State<MotherOnboardingComplications> createState() => _MotherOnboardingComplicationsState();
}

class _MotherOnboardingComplicationsState extends State<MotherOnboardingComplications> {
  final List<String> _selectedComplications = [];
  final TextEditingController _otherController = TextEditingController();

  final List<String> _complications = [
    'None',
    'Postpartum hemorrhage',
    'Infection',
    'Perineal tear (3rd/4th degree)',
    'High blood pressure',
    'Emergency C-section',
  ];

  @override
  void initState() {
    super.initState();
    _selectedComplications.addAll(widget.onboardingData.birthComplications);
  }

  @override
  void dispose() {
    _otherController.dispose();
    super.dispose();
  }

  void _toggleComplication(String complication) {
    setState(() {
      if (complication == 'None') {
        if (_selectedComplications.contains('None')) {
          _selectedComplications.remove('None');
        } else {
          _selectedComplications.clear();
          _selectedComplications.add('None');
        }
      } else {
        _selectedComplications.remove('None');
        if (_selectedComplications.contains(complication)) {
          _selectedComplications.remove(complication);
        } else {
          _selectedComplications.add(complication);
        }
      }
    });
  }

  void _continue() {
    widget.onboardingData.birthComplications = List.from(_selectedComplications);
    if (_otherController.text.trim().isNotEmpty) {
      widget.onboardingData.birthComplications.add('Other: ${_otherController.text.trim()}');
    }
    widget.onboardingData.currentStep = 4;
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MotherOnboardingBabyInfo(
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
                  value: 4 / 12,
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
                      'Did you experience any birth complications?',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1F2937),
                        letterSpacing: -0.5,
                      ),
                    ),
                    
                    const SizedBox(height: 8),
                    
                    const Text(
                      '(You can select multiple)',
                      style: TextStyle(
                        fontSize: 15,
                        fontStyle: FontStyle.italic,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Complications chips
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: _complications.map((complication) {
                        final isSelected = _selectedComplications.contains(complication);
                        return InkWell(
                          onTap: () => _toggleComplication(complication),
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
                              complication,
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
                    
                    // Other input
                    TextField(
                      controller: _otherController,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFF1F2937),
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Other...',
                        hintStyle: TextStyle(
                          color: Color(0xFFBDBDBD),
                          fontSize: 16,
                        ),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(
                            color: Color(0xFFE0E0E0),
                            width: 1.5,
                          ),
                        ),
                        focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(
                            color: Color(0xFFC2185B),
                            width: 2,
                          ),
                        ),
                        contentPadding: EdgeInsets.symmetric(vertical: 12),
                      ),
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
