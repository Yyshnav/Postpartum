class ApiConfig {
  // SET YOUR BASE URL HERE
  // - For Android Emulator: "http://10.0.2.2:3000/api"
  // - For Web (Chrome): "http://localhost:3000/api"
  // - For Physical Device: "http://192.168.x.x:3000/api"
  static const String baseUrl = "http://192.168.1.106:3000/api";

  // Auth endpoints
  static const String signup = "/auth/signup";
  static const String login = "/auth/login";
  static const String profile = "/auth/profile";

  // Group endpoints
  static const String createGroup = "/groups/create";
  static const String joinGroup = "/groups/join";
  static const String myGroup = "/groups/mygroup";
  static const String groups = "/groups";
  static const String completeOnboarding = "/auth/onboarding";

  // Task endpoints
  static const String tasks = "/tasks";
  static const String createTask = "/tasks/create";

  // Appointment endpoints
  static const String appointments = "/appointments";
  static const String createAppointment = "/appointments/create";

  // Alert endpoints
  static const String alerts = "/alerts";
  static const String createAlert = "/alerts/create";

  static const String health = "/health";
  static const String logHealth = "/health/log";

  // Medication endpoints
  static const String medications = "/medications";
  static const String createMedication = "/medications/create";

  // Chat endpoints
  static const String chat = "/chat";
  static const String sendMessage = "/chat/send";
}
