class HealthLog {
  final String id;
  final String mood;
  final String energy;
  final String pain;
  final String sleep;
  final String date;
  final String? notes;

  // New comprehensive fields
  final String? bodyComfort;
  final String? waterIntake;
  final String? sleepDuration;
  final List<String>? symptoms;
  final String? bleedingStatus;
  final String? incisionStatus;
  final String? medicationStatus;
  final String? restStatus;
  final String? physicalNotes;

  // Mental health fields
  final String? emotionalState;
  final String? emotionalEnergy;
  final String? motivation;
  final String? negativeThoughts;
  final String? anxietyLevel;
  final String? supportPerception;
  final String? mentalNotes;

  HealthLog({
    required this.id,
    required this.mood,
    required this.energy,
    required this.pain,
    required this.sleep,
    required this.date,
    this.notes,
    this.bodyComfort,
    this.waterIntake,
    this.sleepDuration,
    this.symptoms,
    this.bleedingStatus,
    this.incisionStatus,
    this.medicationStatus,
    this.restStatus,
    this.physicalNotes,
    this.emotionalState,
    this.emotionalEnergy,
    this.motivation,
    this.negativeThoughts,
    this.anxietyLevel,
    this.supportPerception,
    this.mentalNotes,
  });

  factory HealthLog.fromJson(Map<String, dynamic> json) {
    return HealthLog(
      id: json['_id']?.toString() ?? '',
      // Legacy fields with fallbacks to new comprehensive fields
      mood: json['mood']?.toString() ??
          json['emotionalState']?.toString() ??
          'Neutral',
      energy: json['energy']?.toString() ??
          json['emotionalEnergy']?.toString() ??
          'Medium',
      pain: json['pain']?.toString() ?? 'None',
      sleep: json['sleep']?.toString() ??
          json['sleepDuration']?.toString() ??
          '0 hrs',
      date: json['date']?.toString() ?? '',
      notes: json['notes']?.toString(),

      // New comprehensive fields
      bodyComfort: json['bodyComfort']?.toString(),
      waterIntake: json['waterIntake']?.toString(),
      sleepDuration: json['sleepDuration']?.toString(),
      symptoms:
          json['symptoms'] != null ? List<String>.from(json['symptoms']) : null,
      bleedingStatus: json['bleedingStatus']?.toString(),
      incisionStatus: json['incisionStatus']?.toString(),
      medicationStatus: json['medicationStatus']?.toString(),
      restStatus: json['restStatus']?.toString(),
      physicalNotes: json['physicalNotes']?.toString(),

      // Mental health fields
      emotionalState: json['emotionalState']?.toString(),
      emotionalEnergy: json['emotionalEnergy']?.toString(),
      motivation: json['motivation']?.toString(),
      negativeThoughts: json['negativeThoughts']?.toString(),
      anxietyLevel: json['anxietyLevel']?.toString(),
      supportPerception: json['supportPerception']?.toString(),
      mentalNotes: json['mentalNotes']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'mood': mood,
      'energy': energy,
      'pain': pain,
      'sleep': sleep,
      'date': date,
      if (notes != null) 'notes': notes,
      if (bodyComfort != null) 'bodyComfort': bodyComfort,
      if (waterIntake != null) 'waterIntake': waterIntake,
      if (sleepDuration != null) 'sleepDuration': sleepDuration,
      if (symptoms != null) 'symptoms': symptoms,
      if (bleedingStatus != null) 'bleedingStatus': bleedingStatus,
      if (incisionStatus != null) 'incisionStatus': incisionStatus,
      if (medicationStatus != null) 'medicationStatus': medicationStatus,
      if (restStatus != null) 'restStatus': restStatus,
      if (physicalNotes != null) 'physicalNotes': physicalNotes,
      if (emotionalState != null) 'emotionalState': emotionalState,
      if (emotionalEnergy != null) 'emotionalEnergy': emotionalEnergy,
      if (motivation != null) 'motivation': motivation,
      if (negativeThoughts != null) 'negativeThoughts': negativeThoughts,
      if (anxietyLevel != null) 'anxietyLevel': anxietyLevel,
      if (supportPerception != null) 'supportPerception': supportPerception,
      if (mentalNotes != null) 'mentalNotes': mentalNotes,
    };
  }
}
