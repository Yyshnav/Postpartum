import 'package:flutter/material.dart';
import '../services/group_service.dart';
import '../models/family_group.dart';
import '../routes/app_routes.dart';

class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({Key? key}) : super(key: key);

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _groupNameController = TextEditingController();
  final _motherNameController = TextEditingController();
  final _groupService = GroupService();
  
  DateTime? _selectedDate;
  bool _isLoading = false;
  String? _errorMessage;
  String? _generatedCode;

  @override
  void dispose() {
    _groupNameController.dispose();
    _motherNameController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> _handleCreateGroup() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedDate == null) {
      setState(() {
        _errorMessage = "Please select baby's birth date";
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await _groupService.createGroup(
      groupName: _groupNameController.text.trim(),
      motherName: _motherNameController.text.trim(),
      birthDate: _selectedDate!,
    );

    setState(() {
      _isLoading = false;
    });

    if (result['success'] == true && mounted) {
      final FamilyGroup group = result['group'];
      setState(() {
        _generatedCode = group.groupCode;
      });
      
      // Show success dialog with group code
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text('Group Created Successfully!'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Your family group has been created.'),
              const SizedBox(height: 16),
              const Text('Share this code with family members:'),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  group.groupCode,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.pushReplacementNamed(context, AppRoutes.adminDashboard);
              },
              child: const Text('Go to Dashboard'),
            ),
          ],
        ),
      );
    } else {
      setState(() {
        _errorMessage = result['message'];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Set Up Your Family Group'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text('Group Details', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 30),
              
              // Error message
              if (_errorMessage != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.red.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: TextStyle(color: Colors.red.shade900),
                    textAlign: TextAlign.center,
                  ),
                ),

              TextFormField(
                controller: _groupNameController,
                decoration: const InputDecoration(
                  labelText: 'Family/Group Name',
                  prefixIcon: Icon(Icons.group),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a group name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              
              TextFormField(
                controller: _motherNameController,
                decoration: const InputDecoration(
                  labelText: "Mother's Name",
                  prefixIcon: Icon(Icons.person_pin),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Please enter mother's name";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              
              TextFormField(
                readOnly: true,
                decoration: InputDecoration(
                  labelText: "Baby's Birth Date",
                  prefixIcon: const Icon(Icons.calendar_today),
                  hintText: _selectedDate == null ? 'Tap to select date' : _formatDate(_selectedDate),
                ),
                onTap: () => _selectDate(context),
                controller: TextEditingController(
                  text: _formatDate(_selectedDate),
                ),
              ),
              const SizedBox(height: 40),
              
              if (_generatedCode != null)
                Card(
                  color: theme.primaryColor.withOpacity(0.1),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Text('Your Unique Group Code', style: theme.textTheme.titleLarge),
                        const SizedBox(height: 10),
                        Text(
                          _generatedCode!,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              
              const SizedBox(height: 40),
              
              ElevatedButton(
                onPressed: _isLoading ? null : _handleCreateGroup,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text('Create Group & Go to Dashboard'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
