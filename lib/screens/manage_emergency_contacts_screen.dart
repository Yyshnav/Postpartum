import 'package:flutter/material.dart';
import '../models/family_group.dart';
import '../services/group_service.dart';
import '../utils/app_colors.dart';

class ManageEmergencyContactsScreen extends StatefulWidget {
  final FamilyGroup group;

  const ManageEmergencyContactsScreen({super.key, required this.group});

  @override
  State<ManageEmergencyContactsScreen> createState() =>
      _ManageEmergencyContactsScreenState();
}

class _ManageEmergencyContactsScreenState
    extends State<ManageEmergencyContactsScreen> {
  final GroupService _groupService = GroupService();
  bool _isSaving = false;

  late TextEditingController _partnerNameController;
  late TextEditingController _partnerPhoneController;
  late TextEditingController _doctorNameController;
  late TextEditingController _doctorPhoneController;
  late TextEditingController _emergencyNameController;
  late TextEditingController _emergencyPhoneController;

  @override
  void initState() {
    super.initState();
    final contacts = widget.group.emergencyContacts;
    _partnerNameController =
        TextEditingController(text: contacts?.partner.name ?? '');
    _partnerPhoneController =
        TextEditingController(text: contacts?.partner.phone ?? '');
    _doctorNameController =
        TextEditingController(text: contacts?.doctor.name ?? '');
    _doctorPhoneController =
        TextEditingController(text: contacts?.doctor.phone ?? '');
    _emergencyNameController =
        TextEditingController(text: contacts?.emergency.name ?? '');
    _emergencyPhoneController =
        TextEditingController(text: contacts?.emergency.phone ?? '');
  }

  @override
  void dispose() {
    _partnerNameController.dispose();
    _partnerPhoneController.dispose();
    _doctorNameController.dispose();
    _doctorPhoneController.dispose();
    _emergencyNameController.dispose();
    _emergencyPhoneController.dispose();
    super.dispose();
  }

  Future<void> _saveContacts() async {
    setState(() => _isSaving = true);

    final contactsJson = {
      'partner': {
        'name': _partnerNameController.text.trim(),
        'phone': _partnerPhoneController.text.trim(),
      },
      'doctor': {
        'name': _doctorNameController.text.trim(),
        'phone': _doctorPhoneController.text.trim(),
      },
      'emergency': {
        'name': _emergencyNameController.text.trim(),
        'phone': _emergencyPhoneController.text.trim(),
      },
    };

    final result = await _groupService.updateGroup(
      groupId: widget.group.id,
      emergencyContacts: contactsJson,
    );

    if (mounted) {
      setState(() => _isSaving = false);
      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Contacts updated successfully!')),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(result['message'] ?? 'Failed to update contacts')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency Contacts'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Manage SOS Contacts',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E3A8A),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'These contacts will be available for the mother in case of emergency.',
              style: TextStyle(color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 32),
            _buildContactSection(
              title: 'Partner / Spouse',
              icon: Icons.favorite,
              color: Colors.red[400]!,
              nameController: _partnerNameController,
              phoneController: _partnerPhoneController,
            ),
            const SizedBox(height: 24),
            _buildContactSection(
              title: 'Doctor / Clinic',
              icon: Icons.local_hospital,
              color: Colors.blue[400]!,
              nameController: _doctorNameController,
              phoneController: _doctorPhoneController,
            ),
            const SizedBox(height: 24),
            _buildContactSection(
              title: 'Other Emergency Contact',
              icon: Icons.phone_android,
              color: Colors.orange[400]!,
              nameController: _emergencyNameController,
              phoneController: _emergencyPhoneController,
            ),
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveContacts,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: _isSaving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Save Contacts',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactSection({
    required String title,
    required IconData icon,
    required Color color,
    required TextEditingController nameController,
    required TextEditingController phoneController,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E3A8A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          TextField(
            controller: nameController,
            decoration: InputDecoration(
              labelText: 'Name',
              hintText: 'Enter name',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              prefixIcon: const Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: phoneController,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: 'Phone Number',
              hintText: 'e.g. +1234567890',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              prefixIcon: const Icon(Icons.phone_outlined),
            ),
          ),
        ],
      ),
    );
  }
}
