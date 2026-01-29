import 'package:flutter/material.dart';

class JoinGroupScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Join a Family Group'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SizedBox(height: 20),
            Text('Enter your group code', style: theme.textTheme.headlineSmall),
            SizedBox(height: 10),
            Text(
              'Ask your group admin for the unique 6-digit code to join their family group.',
              style: theme.textTheme.bodyMedium,
            ),
            SizedBox(height: 40),
            TextField(
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
              decoration: InputDecoration(
                labelText: 'Group Code',
              ),
            ),
            SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {
                // TODO: Navigate to Member Dashboard on success
              },
              child: Text('Join Group'),
            ),
          ],
        ),
      ),
    );
  }
}
