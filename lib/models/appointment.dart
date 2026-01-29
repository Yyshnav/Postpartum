class Appointment {
  final String id;
  final String title;
  final String doctor;
  final String date;
  final String time;
  final bool completed;
  final DateTime? appointmentDateTime;

  Appointment({
    required this.id,
    required this.title,
    required this.doctor,
    required this.date,
    required this.time,
    this.completed = false,
    this.appointmentDateTime,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    // Backend seems to use 'id' or '_id'
    final String id = (json['id'] ?? json['_id'] ?? '').toString();

    // Backend uses 'appointmentDate' which might contain both date and time
    final String fullDate =
        (json['appointmentDate'] ?? json['date'] ?? '').toString();
    String datePart = fullDate;
    String timePart = (json['time'] ?? '').toString();

    final DateTime? dt = DateTime.tryParse(fullDate);
    if (dt != null) {
      datePart = "${dt.day}/${dt.month}/${dt.year}";
      timePart = "${dt.hour}:${dt.minute.toString().padLeft(2, '0')}";
    }

    return Appointment(
      id: id,
      title: (json['title'] ?? '').toString(),
      doctor: (json['doctor'] ?? '').toString(),
      date: datePart,
      time: timePart,
      completed: json['isCompleted'] == true || json['completed'] == true,
      appointmentDateTime: dt,
    );
  }
}
