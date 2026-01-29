import 'package:flutter/material.dart';
import 'mother_onboarding_mental_health.dart';
import '../../models/mother_onboarding_data.dart';

class MotherOnboardingMedications extends StatefulWidget {
  final MotherOnboardingData onboardingData;

  const MotherOnboardingMedications({
    super.key,
    required this.onboardingData,
  });

  @override
  State<MotherOnboardingMedications> createState() => _MotherOnboardingMedicationsState();
}

class _MotherOnboardingMedicationsState extends State<MotherOnboardingMedications> {
  bool _noMedications = false;
  final List<Map<String, String>> _medications = [];
  bool _medicationReminders = false;

  @override
  void initState() {
    super.initState();
    if (widget.onboardingData.medications.isNotEmpty) {
      _medications.addAll(widget.onboardingData.medications);
    }
    _medicationReminders = widget.onboardingData.medicationReminders;
  }

  void _addMedication() {
    showDialog(
      context: context,
      builder: (context) {
        final nameController = TextEditingController();
        final dosageController = TextEditingController();
        
        return AlertDialog(
          title: const Text('Add Medication'),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Medication Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: dosageController,
                decoration: const InputDecoration(
                  labelText: 'Dosage & Frequency',
                  hintText: 'e.g., 500mg twice daily',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.trim().isNotEmpty) {
                  setState(() {
                    _medications.add({
                      'name': nameController.text.trim(),
                      'dosage': dosageController.text.trim(),
                    });
                  });
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC2185B),
              ),
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _removeMedication(int index) {
    setState(() {
      _medications.removeAt(index);
    });
  }

  void _continue() {
    if (!_noMedications) {
      widget.onboardingData.medications = List.from(_medications);
    } else {
      widget.onboardingData.medications = [];
    }
    widget.onboardingData.medicationReminders = _medicationReminders;
    widget.onboardingData.currentStep = 8;
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MotherOnboardingMentalHealth(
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
                  value: 8 / 12,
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
                      'Are you currently taking any medications?',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1F2937),
                        letterSpacing: -0.5,
                      ),
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // No Medications Checkbox
                    CheckboxListTile(
                      value: _noMedications,
                      onChanged: (value) {
                        setState(() {
                          _noMedications = value ?? false;
                          if (_noMedications) {
                            _medications.clear();
                          }
                        });
                      },
                      title: const Text(
                        'No medications',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      activeColor: const Color(0xFFC2185B),
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Medications List
                    if (!_noMedications) ...[
                      if (_medications.isEmpty)
                        Center(
                          child: Column(
                            children: [
                              Icon(
                                Icons.medication_outlined,
                                size: 60,
                                color: const Color(0xFFBDBDBD),
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'No medications added yet',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Color(0xFF6B7280),
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        ...List.generate(_medications.length, (index) {
                          final med = _medications[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFFE0E0E0),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.medication,
                                  color: Color(0xFFC2185B),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        med['name'] ?? '',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      if (med['dosage']?.isNotEmpty ?? false) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          med['dosage'] ?? '',
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: Color(0xFF6B7280),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.close),
                                  color: const Color(0xFFEF4444),
                                  onPressed: () => _removeMedication(index),
                                ),
                              ],
                            ),
                          );
                        }),
                      
                      const SizedBox(height: 16),
                      
                      // Add Medication Button
                      OutlinedButton.icon(
                        onPressed: _addMedication,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Medication'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFC2185B),
                          side: const BorderSide(color: Color(0xFFC2185B)),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          minimumSize: const Size(double.infinity, 50),
                        ),
                      ),
                    ],
                    
                    const SizedBox(height: 32),
                    
                    // Medication Reminders
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFE0E0E0),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Enable medication reminders',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Switch(
                            value: _medicationReminders,
                            onChanged: (value) {
                              setState(() {
                                _medicationReminders = value;
                              });
                            },
                            activeColor: const Color(0xFFC2185B),
                          ),
                        ],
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
