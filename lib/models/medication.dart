class Medication {
  final String id;
  final String name;
  final String dosage;
  final String schedule;
  final DateTime nextDose;
  final bool isTaken;
  final String? notes;

  Medication({
    required this.id,
    required this.name,
    required this.dosage,
    required this.schedule,
    required this.nextDose,
    this.isTaken = false,
    this.notes,
  });

  factory Medication.fromJson(Map<String, dynamic> json) {
    return Medication(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      dosage: json['dosage'] ?? '',
      schedule: json['schedule'] ?? '',
      nextDose: json['nextDose'] != null
          ? DateTime.parse(json['nextDose'])
          : DateTime.now(),
      isTaken: json['isTaken'] ?? false,
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'dosage': dosage,
      'schedule': schedule,
      'nextDose': nextDose.toIso8601String(),
      'isTaken': isTaken,
      if (notes != null) 'notes': notes,
    };
  }
}
