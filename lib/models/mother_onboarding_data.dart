class MotherOnboardingData {
  // Personal Info
  String name = '';
  int age = 0;
  DateTime? deliveryDate;
  
  // Delivery Info
  String deliveryType = '';
  List<String> birthComplications = [];
  
  // Baby Info
  String babyName = '';
  String babyGender = '';
  double babyWeight = 0.0;
  
  // Health
  List<String> healthConditions = [];
  String allergies = '';
  List<Map<String, String>> medications = [];
  
  // Mental Health
  String mentalHealthStatus = '';
  
  // Interests
  List<String> topicsOfInterest = [];
  String otherInterests = '';
  
  // Emergency Contacts
  Map<String, String> partnerContact = {};
  Map<String, String> doctorContact = {};
  Map<String, String> supportContact = {};
  DateTime? nextCheckupDate;
  
  // Baby Care
  String feedingMethod = '';
  String babyCareResponsibility = '';
  
  // Health & Recovery
  List<String> painAreas = [];
  bool troubleSleeping = false;
  bool babyWakesFrequently = false;
  String physicalActivityClearance = '';
  
  // Medications
  bool medicationReminders = false;
  
  // Preferences
  String preferredSupportPerson = '';
  String communicationPreference = '';
  String languagePreference = 'English';
  bool healthInsightsConsent = false;
  
  // Progress tracking
  int currentStep = 0;
  bool isComplete = false;
  
  // Default constructor
  MotherOnboardingData();
  
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'age': age,
      'deliveryDate': deliveryDate?.toIso8601String(),
      'deliveryType': deliveryType,
      'birthComplications': birthComplications,
      'babyName': babyName,
      'babyGender': babyGender,
      'babyWeight': babyWeight,
      'healthConditions': healthConditions,
      'allergies': allergies,
      'medications': medications,
      'mentalHealthStatus': mentalHealthStatus,
      'topicsOfInterest': topicsOfInterest,
      'otherInterests': otherInterests,
      'partnerContact': partnerContact,
      'doctorContact': doctorContact,
      'supportContact': supportContact,
      'nextCheckupDate': nextCheckupDate?.toIso8601String(),
      'feedingMethod': feedingMethod,
      'babyCareResponsibility': babyCareResponsibility,
      'painAreas': painAreas,
      'troubleSleeping': troubleSleeping,
      'babyWakesFrequently': babyWakesFrequently,
      'physicalActivityClearance': physicalActivityClearance,
      'medicationReminders': medicationReminders,
      'preferredSupportPerson': preferredSupportPerson,
      'communicationPreference': communicationPreference,
      'languagePreference': languagePreference,
      'healthInsightsConsent': healthInsightsConsent,
      'currentStep': currentStep,
      'isComplete': isComplete,
    };
  }
  
  factory MotherOnboardingData.fromJson(Map<String, dynamic> json) {
    final data = MotherOnboardingData();
    data.name = json['name'] ?? '';
    data.age = json['age'] ?? 0;
    data.deliveryDate = json['deliveryDate'] != null 
        ? DateTime.parse(json['deliveryDate']) 
        : null;
    data.deliveryType = json['deliveryType'] ?? '';
    data.birthComplications = List<String>.from(json['birthComplications'] ?? []);
    data.babyName = json['babyName'] ?? '';
    data.babyGender = json['babyGender'] ?? '';
    data.babyWeight = json['babyWeight'] ?? 0.0;
    data.healthConditions = List<String>.from(json['healthConditions'] ?? []);
    data.allergies = json['allergies'] ?? '';
    data.medications = List<Map<String, String>>.from(
      (json['medications'] ?? []).map((m) => Map<String, String>.from(m))
    );
    data.mentalHealthStatus = json['mentalHealthStatus'] ?? '';
    data.topicsOfInterest = List<String>.from(json['topicsOfInterest'] ?? []);
    data.otherInterests = json['otherInterests'] ?? '';
    data.partnerContact = Map<String, String>.from(json['partnerContact'] ?? {});
    data.doctorContact = Map<String, String>.from(json['doctorContact'] ?? {});
    data.supportContact = Map<String, String>.from(json['supportContact'] ?? {});
    data.nextCheckupDate = json['nextCheckupDate'] != null
        ? DateTime.parse(json['nextCheckupDate'])
        : null;
    data.feedingMethod = json['feedingMethod'] ?? '';
    data.babyCareResponsibility = json['babyCareResponsibility'] ?? '';
    data.painAreas = List<String>.from(json['painAreas'] ?? []);
    data.troubleSleeping = json['troubleSleeping'] ?? false;
    data.babyWakesFrequently = json['babyWakesFrequently'] ?? false;
    data.physicalActivityClearance = json['physicalActivityClearance'] ?? '';
    data.medicationReminders = json['medicationReminders'] ?? false;
    data.preferredSupportPerson = json['preferredSupportPerson'] ?? '';
    data.communicationPreference = json['communicationPreference'] ?? '';
    data.languagePreference = json['languagePreference'] ?? 'English';
    data.healthInsightsConsent = json['healthInsightsConsent'] ?? false;
    data.currentStep = json['currentStep'] ?? 0;
    data.isComplete = json['isComplete'] ?? false;
    return data;
  }
}
