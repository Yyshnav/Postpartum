import 'package:flutter/material.dart';

class AddTaskScreen extends StatefulWidget {
  @override
  _AddTaskScreenState createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  String? _selectedCategory = 'Baby Care';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Add a New Task'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text('Task Details', style: theme.textTheme.headlineSmall),
            SizedBox(height: 30),
            TextField(
              decoration: InputDecoration(labelText: 'Task Title', prefixIcon: Icon(Icons.title)),
            ),
            SizedBox(height: 20),
            TextField(
              maxLines: 3,
              decoration: InputDecoration(labelText: 'Description', prefixIcon: Icon(Icons.description)),
            ),
            SizedBox(height: 20),
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              decoration: InputDecoration(labelText: 'Category', prefixIcon: Icon(Icons.category)),
              items: ['Baby Care', 'Mother Care', 'House Support']
                  .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                  .toList(),
              onChanged: (value) => setState(() => _selectedCategory = value),
            ),
            SizedBox(height: 20),
            TextField(
              readOnly: true,
              decoration: InputDecoration(labelText: 'Due Date', prefixIcon: Icon(Icons.calendar_today)),
              onTap: () => _selectDate(context),
            ),
            SizedBox(height: 20),
            // In a real app, this would be a dropdown of family members
            DropdownButtonFormField<String>(
              decoration: InputDecoration(labelText: 'Assign To', prefixIcon: Icon(Icons.person_outline)),
              items: ['Anyone', 'Jane', 'John'] // Placeholder data
                  .map((member) => DropdownMenuItem(value: member, child: Text(member)))
                  .toList(),
              onChanged: (value) {},
            ),
            SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {
                // Logic to save the task
                Navigator.pop(context); // Go back to dashboard
              },
              child: Text('Create Task'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(Duration(days: 365)),
    );
  }
}
