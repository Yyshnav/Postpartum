import 'package:flutter/material.dart';
import '../utils/mother_theme.dart';
import '../services/health_service.dart';
import 'package:intl/intl.dart';

class MentalCheckBottomSheet extends StatefulWidget {
  final VoidCallback? onComplete;
  const MentalCheckBottomSheet({super.key, this.onComplete});

  @override
  State<MentalCheckBottomSheet> createState() => _MentalCheckBottomSheetState();
}

class _MentalCheckBottomSheetState extends State<MentalCheckBottomSheet> {
  // Section 1: Overall Emotional State
  String? _emotionalState;

  // Section 2: Emotional Energy / Exhaustion
  String? _emotionalEnergy;

  // Section 3: Interest & Motivation
  String? _motivation;

  // Section 4: Negative Thought Patterns
  String? _negativeThoughts;

  // Section 5: Anxiety / Restlessness
  String? _anxietyLevel;

  // Section 6: Connection & Support Perception
  String? _supportPerception;

  // Section 7: Optional Reflection
  final TextEditingController _reflectionController = TextEditingController();

  @override
  void dispose() {
    _reflectionController.dispose();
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

                  // Section 1: Overall Emotional State
                  _buildSectionTitle(
                      "Overall, how did you feel emotionally today?"),
                  _buildChipSelection(
                    ["Stable / Okay", "Low", "Very low / Overwhelmed"],
                    _emotionalState,
                    (val) => setState(() => _emotionalState = val),
                  ),

                  _buildDivider(),

                  // Section 2: Emotional Energy / Exhaustion
                  _buildSectionTitle(
                      "How emotionally drained did you feel today?"),
                  _buildIconSelection(
                    [
                      {
                        "label": "Not drained",
                        "icon": Icons.battery_full,
                        "color": Colors.green
                      },
                      {
                        "label": "Slightly drained",
                        "icon": Icons.battery_3_bar,
                        "color": Colors.orange
                      },
                      {
                        "label": "Very drained",
                        "icon": Icons.battery_alert,
                        "color": Colors.red
                      },
                    ],
                    _emotionalEnergy,
                    (val) => setState(() => _emotionalEnergy = val),
                  ),

                  _buildDivider(),

                  // Section 3: Interest & Motivation
                  _buildSectionTitle(
                      "Did you feel interest or motivation for daily activities today?"),
                  _buildChipSelection(
                    ["Yes, mostly", "Somewhat", "Very little / None"],
                    _motivation,
                    (val) => setState(() => _motivation = val),
                  ),

                  _buildDivider(),

                  // Section 4: Negative Thought Patterns
                  _buildSectionTitle(
                      "Did negative or heavy thoughts affect you today?"),
                  Text(
                    "Self-blame, feeling inadequate, or feeling hopeless",
                    style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[500],
                        fontStyle: FontStyle.italic),
                  ),
                  const SizedBox(height: 12),
                  _buildChipSelection(
                    ["No", "Occasionally", "Frequently"],
                    _negativeThoughts,
                    (val) => setState(() => _negativeThoughts = val),
                  ),

                  _buildDivider(),

                  // Section 5: Anxiety / Restlessness
                  _buildSectionTitle(
                      "How was your anxiety or inner restlessness today?"),
                  _buildChipSelection(
                    ["Calm", "Mild", "High"],
                    _anxietyLevel,
                    (val) => setState(() => _anxietyLevel = val),
                  ),

                  _buildDivider(),

                  // Section 6: Connection & Support Perception
                  _buildSectionTitle(
                      "Did you feel emotionally supported today?"),
                  _buildStatusCards(
                    [
                      {
                        "label": "Yes",
                        "icon": Icons.favorite_border,
                        "color": Colors.pink
                      },
                      {
                        "label": "Somewhat",
                        "icon": Icons.sentiment_neutral,
                        "color": Colors.orange
                      },
                      {
                        "label": "No",
                        "icon": Icons.sentiment_very_dissatisfied,
                        "color": Colors.grey
                      },
                    ],
                    _supportPerception,
                    (val) => setState(() => _supportPerception = val),
                  ),

                  _buildDivider(),

                  // Section 7: Optional Reflection
                  _buildSectionTitle("Optional Reflection"),
                  TextField(
                    controller: _reflectionController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: "Optional — only if you want to note something",
                      hintStyle:
                          TextStyle(fontSize: 14, color: Colors.grey[400]),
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
          "Emotional Well-Being",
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
      padding: const EdgeInsets.only(bottom: 12),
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
        final color = opt['color'] as Color;
        return GestureDetector(
          onTap: () => onSelected(opt['label']),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isSelected ? color.withOpacity(0.1) : Colors.grey[100],
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: isSelected ? color : Colors.transparent, width: 2),
                ),
                child: Icon(
                  opt['icon'],
                  color: isSelected ? color : Colors.grey[600],
                  size: 28,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                opt['label'],
                style: TextStyle(
                  fontSize: 12,
                  color: isSelected ? color : Colors.grey[600],
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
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
    print('🧠 [MentalCheck] Saving mental check data...');

    // Validate required fields
    if (_emotionalState == null ||
        _emotionalEnergy == null ||
        _motivation == null ||
        _negativeThoughts == null ||
        _anxietyLevel == null ||
        _supportPerception == null) {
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

      final result = await healthService.logMentalCheck(
        date: today,
        emotionalState: _emotionalState!,
        emotionalEnergy: _emotionalEnergy!,
        motivation: _motivation!,
        negativeThoughts: _negativeThoughts!,
        anxietyLevel: _anxietyLevel!,
        supportPerception: _supportPerception!,
        notes: _reflectionController.text.trim().isEmpty
            ? null
            : _reflectionController.text.trim(),
      );

      // Hide loading
      if (mounted) Navigator.pop(context);

      if (result['success'] == true) {
        print('🧠 [MentalCheck] Data saved successfully');

        if (widget.onComplete != null) {
          widget.onComplete!();
        }

        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                  "Emotional well-being updated. You're doing great!"),
              backgroundColor: MotherTheme.primary,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          );
        }
      } else {
        print('🧠 [MentalCheck] Failed to save: ${result['message']}');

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
      print('🧠 [MentalCheck] Error: $e');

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
