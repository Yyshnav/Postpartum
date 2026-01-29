import 'package:flutter/material.dart';
import 'mother_onboarding_completion.dart';
import '../../models/mother_onboarding_data.dart';

class MotherOnboardingEmergencyContacts extends StatefulWidget {
  final MotherOnboardingData onboardingData;

  const MotherOnboardingEmergencyContacts({
    super.key,
    required this.onboardingData,
  });

  @override
  State<MotherOnboardingEmergencyContacts> createState() => _MotherOnboardingEmergencyContactsState();
}

class _MotherOnboardingEmergencyContactsState extends State<MotherOnboardingEmergencyContacts> {
  final TextEditingController _partnerNameController = TextEditingController();
  final TextEditingController _partnerPhoneController = TextEditingController();
  final TextEditingController _doctorNameController = TextEditingController();
  final TextEditingController _doctorPhoneController = TextEditingController();
  final TextEditingController _supportNameController = TextEditingController();
  final TextEditingController _supportPhoneController = TextEditingController();
  DateTime? _nextCheckupDate;

  @override
  void initState() {
    super.initState();
    _partnerNameController.text = widget.onboardingData.partnerContact['name'] ?? '';
    _partnerPhoneController.text = widget.onboardingData.partnerContact['phone'] ?? '';
    _doctorNameController.text = widget.onboardingData.doctorContact['name'] ?? '';
    _doctorPhoneController.text = widget.onboardingData.doctorContact['phone'] ?? '';
    _supportNameController.text = widget.onboardingData.supportContact['name'] ?? '';
    _supportPhoneController.text = widget.onboardingData.supportContact['phone'] ?? '';
    _nextCheckupDate = widget.onboardingData.nextCheckupDate;
  }

  @override
  void dispose() {
    _partnerNameController.dispose();
    _partnerPhoneController.dispose();
    _doctorNameController.dispose();
    _doctorPhoneController.dispose();
    _supportNameController.dispose();
    _supportPhoneController.dispose();
    super.dispose();
  }

  void _continue() {
    widget.onboardingData.partnerContact = {
      'name': _partnerNameController.text.trim(),
      'phone': _partnerPhoneController.text.trim(),
    };
    widget.onboardingData.doctorContact = {
      'name': _doctorNameController.text.trim(),
      'phone': _doctorPhoneController.text.trim(),
    };
    widget.onboardingData.supportContact = {
      'name': _supportNameController.text.trim(),
      'phone': _supportPhoneController.text.trim(),
    };
    widget.onboardingData.nextCheckupDate = _nextCheckupDate;
    widget.onboardingData.currentStep = 11;
    widget.onboardingData.isComplete = true;
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MotherOnboardingCompletion(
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
                  value: 11 / 12,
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
                      'Add your emergency contacts',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1F2937),
                        letterSpacing: -0.5,
                      ),
                    ),
                    
                    const SizedBox(height: 8),
                    
                    const Text(
                      '(Optional)',
                      style: TextStyle(
                        fontSize: 15,
                        fontStyle: FontStyle.italic,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                    
                    const SizedBox(height: 40),
                    
                    // Partner Contact
                    _buildContactSection(
                      'Partner / Spouse',
                      Icons.favorite,
                      const Color(0xFFFF6B6B),
                      _partnerNameController,
                      _partnerPhoneController,
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Doctor Contact
                    _buildDoctorContactSection(),
                    
                    const SizedBox(height: 32),
                    
                    // Support Person Contact
                    _buildContactSection(
                      'Support Person',
                      Icons.support_agent,
                      const Color(0xFF8B5CF6),
                      _supportNameController,
                      _supportPhoneController,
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

  Widget _buildContactSection(
    String title,
    IconData icon,
    Color color,
    TextEditingController nameController,
    TextEditingController phoneController,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE0E0E0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          TextField(
            controller: nameController,
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFF1F2937),
            ),
            decoration: const InputDecoration(
              hintText: 'Name',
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
              contentPadding: EdgeInsets.symmetric(vertical: 8),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: phoneController,
            keyboardType: TextInputType.phone,
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFF1F2937),
            ),
            decoration: const InputDecoration(
              hintText: 'Phone Number',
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
              contentPadding: EdgeInsets.symmetric(vertical: 8),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildDoctorContactSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE0E0E0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.local_hospital, color: Color(0xFF3B82F6), size: 20),
              ),
              const SizedBox(width: 12),
              const Text(
                'Doctor',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _doctorNameController,
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFF1F2937),
            ),
            decoration: const InputDecoration(
              hintText: 'Name',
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
              contentPadding: EdgeInsets.symmetric(vertical: 8),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _doctorPhoneController,
            keyboardType: TextInputType.phone,
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFF1F2937),
            ),
            decoration: const InputDecoration(
              hintText: 'Phone Number',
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
              contentPadding: EdgeInsets.symmetric(vertical: 8),
            ),
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: () async {
              final DateTime? picked = await showDatePicker(
                context: context,
                initialDate: _nextCheckupDate ?? DateTime.now().add(const Duration(days: 7)),
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 365)),
                builder: (context, child) {
                  return Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: const ColorScheme.light(
                        primary: Color(0xFFC2185B),
                      ),
                    ),
                    child: child!,
                  );
                },
              );
              if (picked != null) {
                setState(() {
                  _nextCheckupDate = picked;
                });
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: Color(0xFFE0E0E0),
                    width: 1.5,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _nextCheckupDate == null
                          ? 'Next Checkup Date'
                          : '${_nextCheckupDate!.day}/${_nextCheckupDate!.month}/${_nextCheckupDate!.year}',
                      style: TextStyle(
                        fontSize: 16,
                        color: _nextCheckupDate == null
                            ? const Color(0xFFBDBDBD)
                            : const Color(0xFF1F2937),
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.calendar_today,
                    size: 20,
                    color: Color(0xFF6B7280),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
