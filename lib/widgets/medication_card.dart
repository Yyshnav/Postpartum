import 'package:flutter/material.dart';
import 'dart:async';
import '../services/medication_service.dart';
import '../models/medication.dart';

class MedicationCard extends StatefulWidget {
  const MedicationCard({super.key});

  @override
  State<MedicationCard> createState() => _MedicationCardState();
}

class _MedicationCardState extends State<MedicationCard>
    with TickerProviderStateMixin {
  final MedicationService _medicationService = MedicationService();
  Timer? _timer;
  String _timeUntilNext = "";
  int _adherenceStreak = 14;

  List<Medication> _medications = [];
  bool _isLoading = true;

  late AnimationController _pillAnimationController;
  late Animation<double> _pillAnimation;

  @override
  void initState() {
    super.initState();
    print('💊 [MedicationCard] Initializing...');
    _loadMedications();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateCountdown();
    });

    _pillAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _pillAnimation = Tween<double>(begin: -5, end: 5).animate(
      CurvedAnimation(
          parent: _pillAnimationController, curve: Curves.easeInOut),
    );
  }

  Future<void> _loadMedications() async {
    print('💊 [MedicationCard] Loading medications...');
    setState(() => _isLoading = true);

    final result = await _medicationService.getMedications();

    if (mounted && result['success'] == true) {
      setState(() {
        _medications = result['medications'] as List<Medication>;
        print('💊 [MedicationCard] Medications loaded: ${_medications.length}');
        _isLoading = false;
      });
      _updateCountdown();
    } else {
      print(
          '💊 [MedicationCard] Failed to load medications: ${result['message']}');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pillAnimationController.dispose();
    super.dispose();
  }

  void _updateCountdown() {
    if (_medications.isEmpty) return;

    final nextMed = _medications.firstWhere(
      (med) => !med.isTaken,
      orElse: () => _medications.first,
    );

    final now = DateTime.now();
    final duration = nextMed.nextDose.difference(now);

    if (mounted) {
      setState(() {
        if (duration.inHours > 0) {
          _timeUntilNext = "${duration.inHours}h ${duration.inMinutes % 60}m";
        } else {
          _timeUntilNext = "${duration.inMinutes}m ${duration.inSeconds % 60}s";
        }
      });
    }
  }

  int get _takenToday => _medications.where((m) => m.isTaken).length;
  double get _adherencePercentage =>
      _medications.isEmpty ? 0.0 : _takenToday / _medications.length;

  Color _getColorForMedication(int index) {
    final colors = [
      const Color(0xFFEC4899),
      const Color(0xFFF59E0B),
      const Color(0xFF3B82F6),
      const Color(0xFF10B981),
      const Color(0xFF8B5CF6),
    ];
    return colors[index % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SizedBox(
        height: 200,
        child:
            Center(child: CircularProgressIndicator(color: Color(0xFF8B5CF6))),
      );
    }

    if (_medications.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF8B5CF6),
              Color(0xFFA78BFA),
              Color(0xFFC4B5FD),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF8B5CF6).withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: const Center(
          child: Text(
            'No medications scheduled',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF8B5CF6),
            Color(0xFFA78BFA),
            Color(0xFFC4B5FD),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF8B5CF6).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
            spreadRadius: 0,
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Decorative pill icons
          Positioned(
            top: 10,
            right: 10,
            child: AnimatedBuilder(
              animation: _pillAnimation,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, _pillAnimation.value),
                  child: Opacity(
                    opacity: 0.15,
                    child: Icon(
                      Icons.medication,
                      size: 80,
                      color: Colors.white.withOpacity(0.3),
                    ),
                  ),
                );
              },
            ),
          ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.medication_liquid,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Medications",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                "Stay on track",
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Streak counter
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.3),
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.local_fire_department,
                                color: Colors.white,
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                "$_adherenceStreak day streak",
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Progress section
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Today: $_takenToday of ${_medications.length} taken",
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Colors.white70,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: TweenAnimationBuilder<double>(
                                  duration: const Duration(milliseconds: 800),
                                  curve: Curves.easeInOut,
                                  tween: Tween<double>(
                                      begin: 0, end: _adherencePercentage),
                                  builder: (context, value, _) =>
                                      LinearProgressIndicator(
                                    value: value,
                                    backgroundColor:
                                        Colors.white.withOpacity(0.2),
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                    minHeight: 6,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Medications list
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(20),
                    bottomRight: Radius.circular(20),
                  ),
                ),
                child: Column(
                  children: [
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _medications.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final medication = _medications[index];
                        final isNext = !medication.isTaken &&
                            _medications.indexOf(_medications.firstWhere(
                                  (m) => !m.isTaken,
                                  orElse: () => medication,
                                )) ==
                                index;
                        return _buildMedicationItem(medication, isNext, index);
                      },
                    ),

                    // Next dose reminder
                    if (_medications.any((m) => !m.isTaken)) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFF10B981).withOpacity(0.1),
                              const Color(0xFF34D399).withOpacity(0.05),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF10B981).withOpacity(0.3),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.alarm,
                              color: Color(0xFF10B981),
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                "Next medication in $_timeUntilNext",
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF10B981),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMedicationItem(Medication medication, bool isNext, int index) {
    final color = _getColorForMedication(index);

    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 300 + (index * 100)),
      curve: Curves.easeOut,
      tween: Tween<double>(begin: 0, end: 1),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        );
      },
      child: InkWell(
        onTap: () async {
          if (!medication.isTaken) {
            final result = await _medicationService.markAsTaken(
              medicationId: medication.id,
            );
            if (result['success'] == true) {
              _loadMedications();
            }
          }
        },
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: medication.isTaken ? const Color(0xFFF9FAFB) : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isNext
                  ? color.withOpacity(0.4)
                  : medication.isTaken
                      ? const Color(0xFFE5E7EB)
                      : color.withOpacity(0.2),
              width: isNext ? 2 : 1,
            ),
            boxShadow: isNext
                ? [
                    BoxShadow(
                      color: color.withOpacity(0.15),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [],
          ),
          child: Row(
            children: [
              // Pill icon
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: medication.isTaken
                      ? const LinearGradient(
                          colors: [
                            Color(0xFFE5E7EB),
                            Color(0xFFF3F4F6),
                          ],
                        )
                      : LinearGradient(
                          colors: [
                            color,
                            color.withOpacity(0.7),
                          ],
                        ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: !medication.isTaken
                      ? [
                          BoxShadow(
                            color: color.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : [],
                ),
                child: Icon(
                  Icons.medication,
                  color: medication.isTaken
                      ? const Color(0xFF9CA3AF)
                      : Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),

              // Medication details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      medication.name,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: medication.isTaken
                            ? const Color(0xFF9CA3AF)
                            : const Color(0xFF1F2937),
                        decoration: medication.isTaken
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "${medication.dosage} • ${medication.schedule}",
                      style: TextStyle(
                        fontSize: 12,
                        color: medication.isTaken
                            ? const Color(0xFFD1D5DB)
                            : const Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),

              // Status indicator
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  gradient: medication.isTaken
                      ? const LinearGradient(
                          colors: [Color(0xFF10B981), Color(0xFF34D399)],
                        )
                      : null,
                  color: medication.isTaken ? null : Colors.white,
                  border: medication.isTaken
                      ? null
                      : Border.all(color: const Color(0xFFD1D5DB), width: 2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: medication.isTaken
                    ? const Icon(Icons.check, size: 18, color: Colors.white)
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
