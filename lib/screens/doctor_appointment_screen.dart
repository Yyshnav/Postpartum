import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../services/appointment_service.dart';
import '../models/appointment.dart';

class DoctorAppointmentScreen extends StatefulWidget {
  const DoctorAppointmentScreen({super.key});

  @override
  State<DoctorAppointmentScreen> createState() =>
      _DoctorAppointmentScreenState();
}

class _DoctorAppointmentScreenState extends State<DoctorAppointmentScreen> {
  final AppointmentService _appointmentService = AppointmentService();
  List<Appointment> _appointments = [];
  bool _isLoading = true;

  // FORM FIELDS
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _doctorCtrl = TextEditingController();
  final TextEditingController _dateCtrl = TextEditingController();
  final TextEditingController _timeCtrl = TextEditingController();
  final TextEditingController _locationCtrl = TextEditingController();
  final TextEditingController _notesCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadAppointments();
  }

  Future<void> _loadAppointments() async {
    setState(() => _isLoading = true);
    try {
      final result = await _appointmentService.getAppointments();
      if (mounted) {
        setState(() {
          if (result['success'] == true && result['appointments'] != null) {
            _appointments = result['appointments'] as List<Appointment>;
          }
        });
      }
    } catch (e) {
      debugPrint("Error loading appointments: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error loading data: $e")),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: DateTime(now.year + 5),
      initialDate: now,
    );
    if (picked != null) {
      setState(() =>
          _dateCtrl.text = "${picked.day}/${picked.month}/${picked.year}");
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() => _timeCtrl.text = picked.format(context));
    }
  }

  Future<void> _addAppointment() async {
    if (_titleCtrl.text.isEmpty ||
        _doctorCtrl.text.isEmpty ||
        _dateCtrl.text.isEmpty ||
        _timeCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill all fields."),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    print("--- Saving Appointment ---");
    print("Title: ${_titleCtrl.text}");
    print("Doctor: ${_doctorCtrl.text}");
    print("Date: ${_dateCtrl.text}");
    print("Time: ${_timeCtrl.text}");
    print("Location: ${_locationCtrl.text}");
    print("Notes: ${_notesCtrl.text}");
    print("-------------------------");

    final result = await _appointmentService.createAppointment(
      title: _titleCtrl.text,
      doctor: _doctorCtrl.text,
      date: _dateCtrl.text,
      time: _timeCtrl.text,
      location: _locationCtrl.text,
      notes: _notesCtrl.text,
    );

    if (result['success'] == true) {
      Navigator.pop(context);
      _titleCtrl.clear();
      _doctorCtrl.clear();
      _dateCtrl.clear();
      _timeCtrl.clear();
      _locationCtrl.clear();
      _notesCtrl.clear();
      _loadAppointments();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Appointment Added Successfully!"),
          backgroundColor: AppColors.primary,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? "Failed to add appointment"),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _toggleCompletion(Appointment appt) async {
    final result = await _appointmentService.toggleAppointment(appt.id);
    if (result['success'] == true) {
      _loadAppointments();
    }
  }

  // BOTTOM SHEET FORM
  void _openAddAppointmentForm() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            left: 16,
            right: 16,
            top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Schedule Appointment",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 20),
              _inputField("Appointment Title", _titleCtrl),
              const SizedBox(height: 12),
              _inputField("Doctor / Hospital Name", _doctorCtrl),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: _pickDate,
                      child: _pickerField("Select Date", _dateCtrl),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: _pickTime,
                      child: _pickerField("Select Time", _timeCtrl),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _inputField("Location (Optional)", _locationCtrl),
              const SizedBox(height: 12),
              _inputField("Notes / Instructions (Optional)", _notesCtrl),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _addAppointment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.buttonBlack,
                  padding:
                      const EdgeInsets.symmetric(vertical: 14, horizontal: 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text("Save Appointment",
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 30),
            ],
          ),
        );
      },
    );
  }

  // Input field reusable
  Widget _inputField(String label, TextEditingController ctrl) {
    return TextField(
      controller: ctrl,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none),
      ),
    );
  }

  // Date/time picker field reusable
  Widget _pickerField(String label, TextEditingController ctrl) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(ctrl.text.isEmpty ? label : ctrl.text,
                style: TextStyle(
                  color: ctrl.text.isEmpty
                      ? AppColors.textSecondary
                      : AppColors.textPrimary,
                )),
          ),
          const Icon(Icons.arrow_drop_down, color: AppColors.textSecondary),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: const Text("Doctor Appointments",
            style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.buttonBlack,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: _openAddAppointmentForm,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _appointments.isEmpty
              ? const Center(child: Text("No appointments scheduled"))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    const Text(
                      "Upcoming Appointments",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ..._appointments.map((a) => _appointmentCard(a)).toList(),
                    const SizedBox(height: 20),
                  ],
                ),
    );
  }

  // Appointment Card UI
  Widget _appointmentCard(Appointment a) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 5,
            offset: Offset(0, 3),
          )
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.teal.withOpacity(.18),
            child: const Icon(Icons.medical_services,
                size: 28, color: Colors.teal),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(a.title,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(a.doctor,
                    style: const TextStyle(color: AppColors.textSecondary)),
                const SizedBox(height: 2),
                Text("${a.date} • ${a.time}",
                    style: const TextStyle(color: AppColors.textSecondary)),
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              a.completed ? Icons.check_circle : Icons.check_circle_outline,
              color: a.completed ? Colors.green : AppColors.textSecondary,
            ),
            onPressed: () => _toggleCompletion(a),
          )
        ],
      ),
    );
  }
}
