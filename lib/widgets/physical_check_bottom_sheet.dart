import 'package:flutter/material.dart';
import '../utils/mother_theme.dart';
import '../services/health_service.dart';
import 'package:intl/intl.dart';

class PhysicalCheckBottomSheet extends StatefulWidget {
  final VoidCallback? onComplete;
  const PhysicalCheckBottomSheet({super.key, this.onComplete});

  @override
  State<PhysicalCheckBottomSheet> createState() =>
      _PhysicalCheckBottomSheetState();
}

class _PhysicalCheckBottomSheetState extends State<PhysicalCheckBottomSheet> {
  // Section 1: Body Comfort
  String? _bodyComfort;

  // Section 2: Pain
  String? _pain;

  // Section 3: Water Intake
  String? _waterIntake;

  // Section 4: Sleep
  String? _sleepDuration;

  // Section 5: Symptoms (Categorized)
  final Set<String> _selectedSymptoms = {};
  final List<String> _customSymptoms = [];
  final TextEditingController _customSymptomController =
      TextEditingController();

  // Section 6: Bleeding / Discharge
  String? _bleedingStatus;

  // Section 7: Incision / Stitches
  bool _hasIncisionOrStitches = true; // For demo, we show this
  String? _incisionStatus;

  // Section 8: Medication
  String? _medicationStatus;

  // Section 9: Rest
  String? _restStatus;

  // Section 10: Note
  final TextEditingController _noteController = TextEditingController();

  final Map<String, List<String>> _symptomsCategories = {
    "General": [
      "Body aches",
      "Headache",
      "Dizziness",
      "Feverish feeling",
      "Extreme tiredness"
    ],
    "Postpartum-Specific": [
      "Lower abdominal cramps",
      "Back pain",
      "Pelvic discomfort",
      "Heavy bleeding",
      "Blood clots"
    ],
    "Breast / Feeding": [
      "Breast tenderness",
      "Breast engorgement",
      "Nipple pain",
      "Breast redness or warmth"
    ],
    "Digestive / Urinary": [
      "Constipation",
      "Pain while urinating",
      "Burning sensation",
      "Difficulty passing urine"
    ],
  };

  @override
  void dispose() {
    _noteController.dispose();
    _customSymptomController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        children: [
          _buildHandle(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 32),

                  // Section 1: Overall Body Comfort
                  _buildSectionTitle("How was your body comfort today?"),
                  _buildChipSelection(
                    [
                      "Comfortable",
                      "Some discomfort",
                      "Significant discomfort"
                    ],
                    _bodyComfort,
                    (val) => setState(() => _bodyComfort = val),
                  ),

                  _buildDivider(),

                  // Section 2: Pain
                  _buildSectionTitle("Did you experience pain today?"),
                  _buildIconSelection(
                    [
                      {"label": "No", "icon": Icons.sentiment_satisfied_alt},
                      {"label": "Mild", "icon": Icons.sentiment_neutral},
                      {
                        "label": "Moderate",
                        "icon": Icons.sentiment_dissatisfied
                      },
                      {
                        "label": "Severe",
                        "icon": Icons.sentiment_very_dissatisfied
                      },
                    ],
                    _pain,
                    (val) => setState(() => _pain = val),
                  ),

                  _buildDivider(),

                  // Section 3: Water Intake
                  _buildSectionTitle("Approximate water intake today"),
                  _buildChipSelection(
                    [
                      "Less than 1 litre",
                      "1–2 litres",
                      "2–3 litres",
                      "More than 3 litres"
                    ],
                    _waterIntake,
                    (val) => setState(() => _waterIntake = val),
                  ),

                  _buildDivider(),

                  // Section 4: Sleep
                  _buildSectionTitle("Approximate sleep duration (last 24h)"),
                  _buildChipSelection(
                    [
                      "Less than 4 hours",
                      "4–6 hours",
                      "6–8 hours",
                      "More than 8 hours"
                    ],
                    _sleepDuration,
                    (val) => setState(() => _sleepDuration = val),
                  ),

                  _buildDivider(),

                  // Section 5: Physical Symptoms
                  _buildSectionTitle(
                      "Did you notice any of the following today?"),
                  _buildCategorizedSymptoms(),

                  _buildDivider(),

                  // Section 6: Bleeding / Discharge
                  _buildSectionTitle("Bleeding or discharge today"),
                  _buildChipSelection(
                    ["Light", "Moderate", "Heavy", "Unusual / concerning"],
                    _bleedingStatus,
                    (val) => setState(() => _bleedingStatus = val),
                  ),

                  if (_hasIncisionOrStitches) ...[
                    _buildDivider(),
                    // Section 7: Incision / Stitches
                    _buildSectionTitle("Incision or stitches status"),
                    _buildChipSelection(
                      [
                        "Healing well",
                        "Sore but okay",
                        "Red or painful",
                        "Discharge noticed"
                      ],
                      _incisionStatus,
                      (val) => setState(() => _incisionStatus = val),
                    ),
                  ],

                  _buildDivider(),

                  // Section 8: Medication
                  _buildSectionTitle(
                      "Were prescribed medications taken today?"),
                  _buildStatusCards(
                    [
                      {
                        "label": "Yes, all taken",
                        "icon": Icons.check_circle_outline,
                        "color": Colors.green
                      },
                      {
                        "label": "Missed a few doses",
                        "icon": Icons.error_outline,
                        "color": Colors.orange
                      },
                      {
                        "label": "Not taken",
                        "icon": Icons.highlight_off,
                        "color": Colors.red
                      },
                    ],
                    _medicationStatus,
                    (val) => setState(() => _medicationStatus = val),
                  ),

                  _buildDivider(),

                  // Section 9: Rest
                  _buildSectionTitle("Did you get enough rest today?"),
                  _buildChipSelection(
                    ["Yes", "Not really"],
                    _restStatus,
                    (val) => setState(() => _restStatus = val),
                  ),

                  _buildDivider(),

                  // Section 10: Optional Note
                  _buildSectionTitle("Optional Note"),
                  TextField(
                    controller: _noteController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: "Optional — only if you want to share",
                      filled: true,
                      fillColor: MotherTheme.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Footer Action
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _handleSave,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: MotherTheme.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        "Save & Rest",
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHandle() {
    return Center(
      child: Container(
        margin: const EdgeInsets.only(top: 12),
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Physical Recovery",
          style: MotherTheme.titleStyle,
        ),
        Text(
          "Daily Update",
          style: MotherTheme.bodyStyle.copyWith(
              color: MotherTheme.primary, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Color(0xFF374151),
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Divider(color: Colors.grey[100], thickness: 1),
    );
  }

  Widget _buildChipSelection(List<String> options, String? selectedValue,
      Function(String) onSelected) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((opt) {
        final isSelected = selectedValue == opt;
        return ChoiceChip(
          label: Text(opt),
          selected: isSelected,
          onSelected: (_) => onSelected(opt),
          selectedColor: MotherTheme.primary.withOpacity(0.1),
          labelStyle: TextStyle(
            color: isSelected ? MotherTheme.primary : Colors.grey[700],
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
          backgroundColor: Colors.grey[100],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
                color: isSelected ? MotherTheme.primary : Colors.transparent),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildIconSelection(List<Map<String, dynamic>> options,
      String? selectedValue, Function(String) onSelected) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: options.map((opt) {
        final isSelected = selectedValue == opt['label'];
        return GestureDetector(
          onTap: () => onSelected(opt['label']),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isSelected
                      ? MotherTheme.primary.withOpacity(0.1)
                      : Colors.grey[100],
                  shape: BoxShape.circle,
                  border: Border.all(
                      color:
                          isSelected ? MotherTheme.primary : Colors.transparent,
                      width: 2),
                ),
                child: Icon(
                  opt['icon'],
                  color: isSelected ? MotherTheme.primary : Colors.grey[600],
                  size: 28,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                opt['label'],
                style: TextStyle(
                  fontSize: 12,
                  color: isSelected ? MotherTheme.primary : Colors.grey[600],
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCategorizedSymptoms() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ..._symptomsCategories.entries.map((entry) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 8),
                child: Text(
                  entry.key,
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[500]),
                ),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ...entry.value.map((symptom) {
                    final isSelected = _selectedSymptoms.contains(symptom);
                    return FilterChip(
                      label: Text(symptom),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedSymptoms.add(symptom);
                            _selectedSymptoms.remove("None of the above");
                          } else {
                            _selectedSymptoms.remove(symptom);
                          }
                        });
                      },
                      selectedColor: MotherTheme.primary.withOpacity(0.1),
                      checkmarkColor: MotherTheme.primary,
                      backgroundColor: Colors.grey[100],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                            color: isSelected
                                ? MotherTheme.primary
                                : Colors.transparent),
                      ),
                    );
                  }),
                ],
              ),
            ],
          );
        }),

        // Custom Symptoms Section
        if (_customSymptoms.isNotEmpty) ...[
          const Padding(
            padding: EdgeInsets.only(top: 16, bottom: 8),
            child: Text(
              "Your Symptoms",
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFE91E63)),
            ),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _customSymptoms.map((symptom) {
              return FilterChip(
                label: Text(symptom),
                selected: true,
                onSelected: (_) {
                  setState(() {
                    _customSymptoms.remove(symptom);
                    _selectedSymptoms.remove(symptom);
                  });
                },
                selectedColor: Colors.pink.withOpacity(0.1),
                checkmarkColor: Colors.pink,
                backgroundColor: Colors.grey[100],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: Colors.pink),
                ),
              );
            }).toList(),
          ),
        ],

        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _customSymptomController,
                decoration: InputDecoration(
                  hintText: "Add other symptom...",
                  hintStyle: TextStyle(fontSize: 14, color: Colors.grey[400]),
                  filled: true,
                  fillColor: Colors.grey[50],
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey[200]!),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey[200]!),
                  ),
                ),
                onSubmitted: (_) => _addCustomSymptom(),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: _addCustomSymptom,
              icon: const Icon(Icons.add_circle,
                  color: MotherTheme.primary, size: 32),
            ),
          ],
        ),

        const SizedBox(height: 12),
        FilterChip(
          label: const Text("None of the above"),
          selected: _selectedSymptoms.contains("None of the above"),
          onSelected: (selected) {
            setState(() {
              if (selected) {
                _selectedSymptoms.clear();
                _customSymptoms.clear();
                _selectedSymptoms.add("None of the above");
              } else {
                _selectedSymptoms.remove("None of the above");
              }
            });
          },
          selectedColor: Colors.green.withOpacity(0.1),
          checkmarkColor: Colors.green,
          backgroundColor: Colors.grey[100],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
                color: _selectedSymptoms.contains("None of the above")
                    ? Colors.green
                    : Colors.transparent),
          ),
        ),
      ],
    );
  }

  void _addCustomSymptom() {
    final text = _customSymptomController.text.trim();
    if (text.isNotEmpty) {
      setState(() {
        if (!_customSymptoms.contains(text)) {
          _customSymptoms.add(text);
          _selectedSymptoms.add(text);
          _selectedSymptoms.remove("None of the above");
        }
        _customSymptomController.clear();
      });
    }
  }

  Widget _buildStatusCards(List<Map<String, dynamic>> options,
      String? selectedValue, Function(String) onSelected) {
    return Column(
      children: options.map((opt) {
        final isSelected = selectedValue == opt['label'];
        final color = opt['color'] as Color;
        return GestureDetector(
          onTap: () => onSelected(opt['label']),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isSelected ? color.withOpacity(0.05) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isSelected ? color : Colors.grey[200]!),
            ),
            child: Row(
              children: [
                Icon(opt['icon'], color: isSelected ? color : Colors.grey[400]),
                const SizedBox(width: 16),
                Text(
                  opt['label'],
                  style: TextStyle(
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? color : Colors.grey[700],
                  ),
                ),
                const Spacer(),
                if (isSelected)
                  Icon(Icons.check_circle, color: color, size: 20),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Future<void> _handleSave() async {
    print('🏥 [PhysicalCheck] Saving physical check data...');

    // Validate required fields
    if (_bodyComfort == null ||
        _pain == null ||
        _waterIntake == null ||
        _sleepDuration == null ||
        _bleedingStatus == null ||
        _medicationStatus == null ||
        _restStatus == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Please complete all required fields"),
          backgroundColor: Colors.orange[600],
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: MotherTheme.primary),
      ),
    );

    try {
      final healthService = HealthService();
      final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

      // Combine all symptoms
      final allSymptoms = [..._selectedSymptoms, ..._customSymptoms];

      final result = await healthService.logPhysicalCheck(
        date: today,
        bodyComfort: _bodyComfort!,
        pain: _pain!,
        waterIntake: _waterIntake!,
        sleepDuration: _sleepDuration!,
        symptoms: allSymptoms,
        bleedingStatus: _bleedingStatus!,
        incisionStatus: _incisionStatus,
        medicationStatus: _medicationStatus!,
        restStatus: _restStatus!,
        notes: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
      );

      // Hide loading
      if (mounted) Navigator.pop(context);

      if (result['success'] == true) {
        print('🏥 [PhysicalCheck] Data saved successfully');

        if (widget.onComplete != null) {
          widget.onComplete!();
        }

        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text("Daily update saved. Rest well!"),
              backgroundColor: Colors.green[600],
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          );
        }
      } else {
        print('🏥 [PhysicalCheck] Failed to save: ${result['message']}');

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? "Failed to save data"),
              backgroundColor: Colors.red[600],
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          );
        }
      }
    } catch (e) {
      print('🏥 [PhysicalCheck] Error: $e');

      // Hide loading
      if (mounted) Navigator.pop(context);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error: $e"),
            backgroundColor: Colors.red[600],
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }
}
