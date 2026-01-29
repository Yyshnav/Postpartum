import 'package:flutter/material.dart';
import 'mother_onboarding_emergency_contacts.dart';
import '../../models/mother_onboarding_data.dart';

class MotherOnboardingPreferences extends StatefulWidget {
  final MotherOnboardingData onboardingData;

  const MotherOnboardingPreferences({
    super.key,
    required this.onboardingData,
  });

  @override
  State<MotherOnboardingPreferences> createState() => _MotherOnboardingPreferencesState();
}

class _MotherOnboardingPreferencesState extends State<MotherOnboardingPreferences> {
  String _selectedSupportPerson = '';
  String _selectedCommunication = '';
  String _selectedLanguage = 'English';
  bool _healthInsights = false;

  final List<Map<String, dynamic>> _supportPersons = [
    {'value': 'partner', 'label': 'Partner', 'icon': Icons.favorite},
    {'value': 'mother', 'label': 'Mother', 'icon': Icons.person},
    {'value': 'family', 'label': 'Family Member', 'icon': Icons.family_restroom},
    {'value': 'friend', 'label': 'Friend', 'icon': Icons.people},
  ];

  final List<Map<String, dynamic>> _communicationOptions = [
    {'value': 'notification', 'label': 'App Notification', 'icon': Icons.notifications},
    {'value': 'sms', 'label': 'SMS', 'icon': Icons.sms},
    {'value': 'call', 'label': 'Call', 'icon': Icons.phone},
  ];

  final List<String> _languages = ['English', 'Spanish', 'French'];

  @override
  void initState() {
    super.initState();
    _selectedSupportPerson = widget.onboardingData.preferredSupportPerson;
    _selectedCommunication = widget.onboardingData.communicationPreference;
    _selectedLanguage = widget.onboardingData.languagePreference;
    _healthInsights = widget.onboardingData.healthInsightsConsent;
  }

  void _continue() {
    widget.onboardingData.preferredSupportPerson = _selectedSupportPerson;
    widget.onboardingData.communicationPreference = _selectedCommunication;
    widget.onboardingData.languagePreference = _selectedLanguage;
    widget.onboardingData.healthInsightsConsent = _healthInsights;
    widget.onboardingData.currentStep = 10;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MotherOnboardingEmergencyContacts(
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
                  value: 10 / 12,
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
                      'Who is your preferred support person?',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1F2937),
                        letterSpacing: -0.5,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Support Person chips
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: _supportPersons.map((person) {
                        final isSelected = _selectedSupportPerson == person['value'];
                        return InkWell(
                          onTap: () {
                            setState(() {
                              _selectedSupportPerson = person['value'];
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
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  person['icon'],
                                  size: 18,
                                  color: isSelected
                                      ? const Color(0xFFC2185B)
                                      : const Color(0xFF6B7280),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  person['label'],
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                    color: isSelected
                                        ? const Color(0xFFC2185B)
                                        : const Color(0xFF1F2937),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 40),

                    // Question 2
                    const Text(
                      'How should we contact you?',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1F2937),
                        letterSpacing: -0.5,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Communication chips
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: _communicationOptions.map((option) {
                        final isSelected = _selectedCommunication == option['value'];
                        return InkWell(
                          onTap: () {
                            setState(() {
                              _selectedCommunication = option['value'];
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
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  option['icon'],
                                  size: 18,
                                  color: isSelected
                                      ? const Color(0xFFC2185B)
                                      : const Color(0xFF6B7280),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  option['label'],
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                    color: isSelected
                                        ? const Color(0xFFC2185B)
                                        : const Color(0xFF1F2937),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 40),

                    // Question 3
                    const Text(
                      'Language Preference',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF6B7280),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFE0E0E0),
                        ),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedLanguage,
                          isExpanded: true,
                          onChanged: (String? newValue) {
                            if (newValue != null) {
                              setState(() {
                                _selectedLanguage = newValue;
                              });
                            }
                          },
                          items: _languages.map<DropdownMenuItem<String>>((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),

                    // Health Insights Consent
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFE0E0E0),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.psychology,
                                color: const Color(0xFFC2185B),
                                size: 24,
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Text(
                                  'Health Insights',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1F2937),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Allow the app to analyze your symptoms and provide personalized recommendations',
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFF6B7280),
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _healthInsights ? 'Enabled' : 'Disabled',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: _healthInsights
                                        ? const Color(0xFF10B981)
                                        : const Color(0xFF6B7280),
                                  ),
                                ),
                              ),
                              Switch(
                                value: _healthInsights,
                                onChanged: (value) {
                                  setState(() {
                                    _healthInsights = value;
                                  });
                                },
                                activeColor: const Color(0xFFC2185B),
                              ),
                            ],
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
